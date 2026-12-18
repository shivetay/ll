@tool
extends RefCounted

## Opcjonalne dane autorskie M1. Nie zmieniaj reguł starszych paczek i zapisów.
const FIELDS := {
	"version": "positive",
	"zones": [{"id": "id", "cells": ["point"]}],
	"routes": [[{"point": "id", "duration_s": "positive", "face": "id"}]],
	"sites": [{"id": "id", "cost": "n", "minutes": "positive"}],
	"event": {"site": "id", "start": "n", "end": "n", "period": "positive", "value": "id"}
}
const SITES := ["bell", "book", "south"]
const TARGETS := ["tower", "loft", "plate"]
const DIRECTIONS := {"N": Vector2i.UP, "E": Vector2i.RIGHT, "S": Vector2i.DOWN, "W": Vector2i.LEFT}


static func check(data: Dictionary, report: RefCounted, require_affordable := true) -> void:
	var loc: Dictionary = data.location
	var d: Dictionary = data.design
	if d.version != 1 or loc.get("patrol_version") != 1:
		report.fail("/design/version", "UNSUPPORTED_DESIGN", "M1 v1")
	if data.plan.start_min < data.world.minute or data.plan.start_min + 1440 > data.contract.deadline_min:
		report.fail("/plan/start_min", "VISIT_DEADLINE", "24 h")
	if loc.guards.size() != 2 or d.routes.size() != 2:
		report.fail("/design/routes", "WATCH_COUNT", "2")
	else:
		var split: int = loc.guards[0].shift[1]
		if loc.guards[0].shift[0] != 0 or loc.guards[1].shift != [split, 1800] or split % 10 != 0:
			report.fail("/location/guards/1/shift", "SHIFT_CONFLICT", "[0, t), [t, 1800)")
		for i in 2:
			_route(loc, d.routes[i], i, report)
	var zones := {}
	var occupied := {}
	for i in d.zones.size():
		var zone: Dictionary = d.zones[i]
		var path := "/design/zones/%d" % i
		if zones.has(zone.id):
			report.fail(path + "/id", "DUPLICATE_ID", "zone")
		zones[zone.id] = true
		if zone.cells.is_empty():
			report.fail(path, "EMPTY_ZONE", "floor")
		for pair: Array in zone.cells:
			var cell := Vector2i(pair[0], pair[1])
			if occupied.has(cell) or not preload("res://sim/ai/guard_senses.gd").floor_at(loc.grid, cell):
				report.fail(path + "/cells", "ZONE_COLLISION", str(pair))
			occupied[cell] = true
	if zones.is_empty():
		report.fail("/design/zones", "EMPTY_ZONES", "1+")
	var ids := []
	for site: Dictionary in d.sites:
		ids.append(site.id)
		if site.minutes < 30 or site.minutes > 180 or site.minutes % 15 != 0 or (require_affordable and site.cost > data.profile.gold):
			report.fail("/design/sites", "SOURCE_UNAVAILABLE", site.id)
	if ids != SITES:
		report.fail("/design/sites", "SOURCE_IDS", str(SITES))
	var event: Dictionary = d.event
	if event.site not in SITES or event.value not in ["SOUTH", "NORTH"] or event.end - event.start < 15 \
			or event.end > data.contract.deadline_min or event.end - event.start > event.period:
		report.fail("/design/event", "EVENT_WINDOW", "15 min .. period")
	for i in data.knowledge.facts.size():
		var fact: Dictionary = data.knowledge.facts[i]
		if fact.id.begins_with("recon_"):
			report.fail("/knowledge/facts/%d/id" % i, "RESERVED_ID", "recon_")
		if fact.expires_min <= data.world.minute:
			report.fail("/knowledge/facts/%d/expires_min" % i, "EXPIRED", fact.id)


static func _route(loc: Dictionary, route: Array, index: int, report: RefCounted) -> void:
	var path := "/design/routes/%d" % index
	if route.is_empty() or route.size() > 64 or route[0].point != loc.guards[index].point:
		report.fail(path, "PATROL_START", loc.guards[index].point)
		return
	var last: String = route.back().point
	for j in route.size():
		var stop: Dictionary = route[j]
		var at := path + "/%d" % j
		if stop.face not in DIRECTIONS or stop.duration_s % 10 != 0 or stop.duration_s > 1800:
			report.fail(at, "PATROL_STOP", "N/E/S/W, 10..1800 s")
		if not loc.points.has(stop.point):
			report.fail(at + "/point", "REF_UNKNOWN", stop.point)
		elif loc.points.has(last):
			var a: Array = loc.points[last]
			var b: Array = loc.points[stop.point]
			if absi(a[0] - b[0]) + absi(a[1] - b[1]) > 1:
				report.fail(at, "PATROL_GAP", last + " -> " + stop.point)
		last = stop.point
