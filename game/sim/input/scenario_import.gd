@tool
extends RefCounted

const Reader = preload("scenario_json.gd")
const Schema = preload("scenario_schema.gd")
const Preview = preload("res://sim/plan/plan_preview.gd")
const Castle = preload("res://sim/map/castle.gd")
const View = preload("res://sim/recon/knowledge_view.gd")

var _current: Dictionary = {}
var _knowledge: View
var player_error_key := ""


func import_file(path: String) -> Array[Dictionary]:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return _reject(path, "FILE_READ", "UTF-8")
	if file.get_length() > Reader.MAX_BYTES:
		return _reject(path, "SIZE_LIMIT", "256 KiB")
	var bytes := file.get_buffer(file.get_length())
	var source := bytes.get_string_from_utf8()
	if source.to_utf8_buffer() != bytes:
		return _reject(path, "INVALID_ENCODING", "UTF-8")
	return import_text(source, path)


func _reject(file: String, code: String, expected: String) -> Array[Dictionary]:
	player_error_key = "SCENARIO_INVALID"
	return [{"file": file, "path": "", "code": code, "expected": expected}]


## Diagnozy są dla autora paczki. UI odczytuje tylko player_error_key.
func import_text(source: String, file: String) -> Array[Dictionary]:
	var reader := Reader.new()
	var candidate: Variant = reader.read(source)
	var projected: View
	var report := Schema.new()
	report.errors = reader.errors
	if report.errors.is_empty():
		check_world(candidate, report)
	if report.errors.is_empty():
		var draft: Dictionary = candidate.plan
		projected = Castle.project(candidate)
		if _continues_session(candidate):
			projected.notes.inherit_grants(_knowledge.notes.snapshot())
		var preview := Preview.new(projected)
		var result := preview.evaluate(draft.entry, draft.start_min, draft.steps)
		report.errors.assign(result.errors)
	if report.errors.is_empty():
		_current = candidate
		_knowledge = projected
		player_error_key = ""
	else:
		player_error_key = "SCENARIO_INVALID"
		for error in report.errors:
			error.file = file
		report.errors.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return a.code < b.code if a.path == b.path else a.path < b.path
		)
	return report.errors


func _continues_session(data: Dictionary) -> bool:
	return _knowledge != null and data.world.minute >= _knowledge.minute \
		and data.profile.id == _current.profile.id and data.contract.id == _current.contract.id \
		and data.location.id == _current.location.id


func knowledge_view(library_level := 0) -> View:
	if _current.is_empty():
		return null
	if library_level >= 3:
		_knowledge.notes.extend_library(_knowledge.minute, _knowledge.deadline, library_level)
	var view := View.new()
	view.resume(_knowledge.snapshot())
	return view


## Pełna kopia do wykonania. Zawiera także dane ukryte przed graczem.
func snapshot() -> Dictionary:
	return _current.duplicate(true)


func _index(records: Array, path: String, report: Schema) -> Dictionary:
	var result := {}
	for i in records.size():
		var id: String = records[i].id
		if result.has(id):
			report.fail(path + "/%d/id" % i, "DUPLICATE_ID", "unique ID")
		result[id] = records[i]
	return result


## Solver szuka własnego planu. Sprawdza te same dane przed uruchomieniem symulacji.
func check_world(candidate: Variant, report: Schema, require_affordable := true) -> void:
	report.check(candidate)
	if report.errors.is_empty():
		_links(candidate, report)
		if candidate.has("design"):
			preload("level_design.gd").check(candidate, report, require_affordable)


func _links(data: Dictionary, report: Schema) -> void:
	var loc: Dictionary = data.location
	if loc.has("patrol_version"):
		if data.rules.move != 10 or loc.guards.size() != 2:
			report.fail("/location/patrol_version", "INVALID_PATROL", "two guards, 10 s")
		for route: Array in preload("res://data/patrol_clock.gd").ROUTES:
			for id: String in route:
				if not loc.points.has(id):
					report.fail("/location/points", "REF_UNKNOWN", id)
	if loc.has("courtyard"):
		for point: String in ["east", "west", "seal", "south", "bell"]:
			if not loc.points.has(point):
				report.fail("/location/points", "REF_UNKNOWN", point)
	var objects := _index(loc.objects, "/location/objects", report)
	_index(loc.guards, "/location/guards", report)
	_index(data.knowledge.facts, "/knowledge/facts", report)
	if not report.errors.is_empty():
		return
	if data.contract.location != loc.id:
		report.fail("/contract/location", "REF_UNKNOWN", "Location")
	if data.plan.profile != data.profile.id:
		report.fail("/plan/profile", "REF_UNKNOWN", "Profile")
	if data.plan.contract != data.contract.id:
		report.fail("/plan/contract", "REF_UNKNOWN", "Contract")
	if not objects.has(data.contract.goal):
		report.fail("/contract/goal", "REF_UNKNOWN", "WorldObject")
	elif data.contract.goal != "ledger":
		report.fail("/contract/goal", "INVALID_GOAL", "ledger")
	var kinds := {"desk": "stamp", "ledger": "goal", "tile": "trap", "wire": "trap",
		"torch": "light", "hide": "cover", "lock_1": "lock"}
	for i in loc.objects.size():
		var item: Dictionary = loc.objects[i]
		if kinds.has(item.id) and item.kind != kinds[item.id]:
			report.fail("/location/objects/%d/kind" % i, "INVALID_KIND", kinds[item.id])
	if not loc.points.has(loc.exit):
		report.fail("/location/exit", "REF_UNKNOWN", "Point")
	for group: String in ["entries", "blocked"]:
		var seen := {}
		for i in loc[group].size():
			var id: String = loc[group][i]
			var path := "/location/%s/%d" % [group, i]
			if not loc.points.has(id):
				report.fail(path, "REF_UNKNOWN", "Point")
			elif seen.has(id):
				report.fail(path, "DUPLICATE_ID", "unique Point")
			seen[id] = true
	for group: String in ["guards", "objects"]:
		for i in loc[group].size():
			if not loc.points.has(loc[group][i].point):
				report.fail("/location/%s/%d/point" % [group, i], "REF_UNKNOWN", "Point")
	for i in data.knowledge.facts.size():
		var target: String = data.knowledge.facts[i].target
		if not objects.has(target) and not loc.points.has(target):
			report.fail("/knowledge/facts/%d/target" % i, "REF_UNKNOWN", "WorldObject | Point")
	_geometry(loc, data.knowledge.visible_rows, report)


func _geometry(loc: Dictionary, rows: Array, report: Schema) -> void:
	var grid: Array = loc.grid
	if grid.is_empty() or grid[0].is_empty():
		report.fail("/location/grid", "EMPTY_GRID", "grid")
		return
	var width: int = grid[0].length()
	if rows.size() != grid.size():
		report.fail("/knowledge/visible_rows", "GRID_SIZE", "grid height")
		return
	for y in grid.size():
		if grid[y].length() != width:
			report.fail("/location/grid/%d" % y, "GRID_SIZE", "grid width")
			continue
		if rows[y].length() != width:
			report.fail("/knowledge/visible_rows/%d" % y, "GRID_SIZE", "grid width")
			continue
		for x in width:
			if grid[y][x] not in ".#":
				report.fail("/location/grid/%d" % y, "GRID_CELL", ".#")
				break
			if rows[y][x] not in ["?", grid[y][x]]:
				report.fail("/knowledge/visible_rows/%d" % y, "GRID_CELL", "visible cell or ?")
				break
	for key: String in loc.points:
		var point: Array = loc.points[key]
		var path := "/location/points/" + key
		if point[1] >= grid.size() or point[0] >= grid[point[1]].length():
			report.fail(path, "POINT_OUTSIDE", "grid")
		elif grid[point[1]][point[0]] == "#":
			report.fail(path, "POINT_ON_WALL", ".")
