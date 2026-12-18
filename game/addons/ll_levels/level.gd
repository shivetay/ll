@tool
extends RefCounted

const Importer = preload("res://sim/input/scenario_import.gd")
const Schema = preload("res://sim/input/scenario_schema.gd")
const Reader = preload("res://sim/input/scenario_json.gd")
const Castle = preload("res://sim/map/castle.gd")
const Session = preload("res://sim/visit/heist_session.gd")
const Design = preload("res://sim/input/level_design.gd")
const Recon = preload("res://sim/recon/recon.gd")
const Schedule = preload("res://sim/ai/guard_schedule.gd")
const Senses = preload("res://sim/ai/guard_senses.gd")
const SOURCE := "res://data/castles/m1.json"
const OBS := "res://data/castles/observations.json"


static func template() -> Dictionary:
	var data: Dictionary = Reader.new().read(FileAccess.get_file_as_string(SOURCE))
	data.location.patrol_version = 1
	var sites := []
	var routes := []
	for id: String in Design.SITES:
		sites.append({"id": id, "minutes": 60, "cost": 0})
	for route: Array in Schedule.Patrol.ROUTES:
		var stops := []
		for i in 5:
			stops.append({"point": route[[0, 1, 2, 1, 0][i]], "duration_s": [80, 10, 10, 10, 50][i],
				"face": ["S", "S", "E", "W", "S"][i]})
		routes.append(stops)
	data["design"] = {"version": 1, "routes": routes, "sites": sites,
		"event": Reader.new().read(FileAccess.get_file_as_string(OBS)).event,
		"zones": [{"id": "hall", "cells": [[0,1],[1,1],[2,1],[3,1],[4,1],[5,1],[6,1]]},
			{"id": "watch", "cells": [[2,0],[5,0]]}, {"id": "south", "cells": [[1,2],[4,2]]}]}
	return data


static func config(data: Dictionary) -> Dictionary:
	var value: Dictionary = Reader.new().read(FileAccess.get_file_as_string(OBS))
	value.event = data.design.event.duplicate()
	for i in Design.SITES.size():
		value.sites[Design.SITES[i]].cell = data.location.points[Design.TARGETS[i]].duplicate()
	return value


## Szkic może zawierać błędy merytoryczne, ale musi nadawać się do bezpiecznej edycji.
static func shape(data: Variant, check_plan := true) -> Array:
	var report := Schema.new()
	report.check(data)
	var errors := []
	for item: Dictionary in report.errors:
		if item.code not in ["EMPTY_WINDOW", "RANGE_positive", "RANGE_q"]:
			errors.append(item)
	if not errors.is_empty():
		return errors
	if check_plan and data.plan.steps.size() != 6:
		return [{"path": "/plan/steps", "code": "M1_PLAN"}]
	if not data.has("design") or data.design.routes.size() != 2 or data.location.guards.size() != 2 \
			or data.design.sites.size() != 3 or data.location.grid.size() != 3 or data.knowledge.visible_rows.size() != 3:
		return [{"path": "/", "code": "M1_LAYOUT"}]
	for row: String in data.location.grid + data.knowledge.visible_rows:
		if row.length() != 7:
			return [{"path": "/location/grid", "code": "M1_SIZE"}]
	return []


static func validate(data: Dictionary, check_plan := true) -> Array:
	var errors := shape(data, check_plan)
	if not errors.is_empty():
		return errors
	var loc: Dictionary = data.location
	var found := {}
	var kinds := {}
	for i in loc.objects.size():
		var obj: Dictionary = loc.objects[i]
		var path := "/location/objects/%d" % i
		if found.has(obj.id):
			errors.append({"path": path + "/id", "code": "DUPLICATE_ID"})
		found[obj.id] = obj.point
		if obj.kind != "trap" and kinds.has(obj.kind):
			errors.append({"path": path + "/kind", "code": "DUPLICATE_KIND"})
		kinds[obj.kind] = true
		if obj.kind == "trap" and obj.id not in ["wire", "tile"]:
			errors.append({"path": path, "code": "M1_TRAP"})
	for id: String in ["ledger", "desk"]:
		if not found.has(id):
			errors.append({"path": "/location/objects/" + id, "code": "MISSING_OBJECT"})
	for id: String in Design.TARGETS:
		if not loc.points.has(id):
			errors.append({"path": "/location/points/" + id, "code": "MISSING_SITE"})
	if loc.entries.is_empty() or loc.exit != "east" or loc.entries.any(func(id: String) -> bool: return id not in ["west", "south"]):
		errors.append({"path": "/location/entries", "code": "M1_ACCESS"})
	if check_plan and not Recon.fits(data.world.minute, data.contract.deadline_min):
		errors.append({"path": "/contract/deadline_min", "code": "SCOUT_DEADLINE"})
	for entry: String in loc.entries:
		if check_plan and entry in loc.blocked:
			errors.append({"path": "/location/entries/" + entry, "code": "BLOCKED_ENTRY"})
	var importer := Importer.new()
	var issues: Array
	if check_plan:
		issues = importer.import_text(JSON.stringify(data), "level.json")
	else:
		var report := Schema.new()
		importer.check_world(data, report, false)
		issues = report.errors
	for issue: Dictionary in issues:
		if not errors.any(func(e: Dictionary) -> bool: return e.path == issue.path and e.code == issue.code):
			errors.append(issue)
	if not errors.is_empty():
		return errors
	var view := Castle.project(data)
	var visible := Castle.visible_objects(loc, view)
	for fact: Dictionary in data.knowledge.facts:
		if not view.points.has(fact.target) and not visible.has(fact.target):
			errors.append({"path": "/knowledge/facts/" + fact.id, "code": "UNKNOWN_TARGET"})
	var graph := Castle.execution(data)
	for entry: String in (loc.entries if check_plan else []):
		var last := entry
		for target: String in [found.desk, found.ledger, loc.exit]:
			if graph.route(last, target).code != "OK":
				errors.append({"path": "/location/entries/" + entry, "code": "NO_ROUTE", "expected": target})
			last = target
	var used := {}
	for id: String in loc.points:
		var cell: Array = loc.points[id]
		if used.has(cell):
			errors.append({"path": "/location/points/" + id, "code": "POINT_COLLISION"})
		used[cell] = id
	if not Recon.valid_config(config(data), data):
		errors.append({"path": "/design/event", "code": "UNAVAILABLE"})
	return errors


static func simulate(data: Dictionary) -> Dictionary:
	var result := {}
	for dry in [true, false]:
		var report := Session.new(data).play(data.plan, dry, 1)
		if report.is_empty():
			return {}
		result["trial" if dry else "execution"] = {"code": report.code, "tick": report.tick,
			"hash": JSON.stringify(report).sha256_text()}
	return result


## Poza trybem autora widok zawiera tylko projekcję, nigdy kopię scenariusza.
static func preview(data: Dictionary, mode: int, tick: int, site := 0) -> Dictionary:
	var loc: Dictionary = data.location
	if mode == 0:
		var full := {"rows": loc.grid.duplicate(), "points": loc.points.duplicate(true),
			"objects": loc.objects.duplicate(true), "zones": data.design.zones.duplicate(true),
			"facts": data.knowledge.facts.duplicate(true), "sight": []}
		if validate(data).is_empty():
			var schedule := Schedule.new()
			if schedule.prepare(data) == OK:
				for id: String in schedule.active(tick):
					var cell := schedule.planned_cell(id, tick)
					var face := schedule.planned_facing(id, tick)
					full["guard"] = {"id": id, "cell": cell, "face": face}
					for y in loc.grid.size():
						for x in loc.grid[y].length():
							var at := Vector2i(x, y)
							if Senses.sight(loc.grid, cell, face, at) != "":
								full.sight.append(at)
		return full
	if not validate(data).is_empty():
		return {}
	var copy := data.duplicate(true)
	var book := Recon.initial(copy.world.minute, copy.contract.deadline_min)
	if mode == 2:
		var source: Dictionary = copy.design.sites[site]
		copy.profile.gold -= source.cost
		Recon.scout(copy, book, config(copy), Recon.itinerary([source.id], 0, source.minutes))
	var view := Castle.project(copy)
	view.notes.add_reports(book.notes)
	var objects := []
	var visible := Castle.visible_objects(copy.location, view)
	for id: String in visible:
		objects.append({"id": id, "point": visible[id]})
	return {"rows": view.rows, "points": view.points, "objects": objects, "zones": [],
		"facts": view.notes.entries(view.minute), "gold": copy.profile.gold, "minute": view.minute}
