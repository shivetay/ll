@tool
extends RefCounted

const Rng = preload("res://sim/event_rng.gd")
const Grid = preload("res://sim/map/grid_path.gd")
const World = preload("res://sim/time/world_time.gd")

const Patrol = preload("res://data/patrol_clock.gd")
var watches := {}
var custom: Array = []
var points := {}
var choice: Dictionary = {}
var shifts: Dictionary = {}
var routes: Dictionary = {}
var arrivals: Dictionary = {}
var seconds: int
var start_min: int


## Jedna instancja na wizytę M0.1. Trasy mają postać {ID strażnika: [ID punktów]}.
func prepare(data: Dictionary, jitter := false, patrols: Dictionary = {}) -> Error:
	if not shifts.is_empty():
		return ERR_ALREADY_IN_USE
	var loc: Dictionary = data.location
	var guards: Array = loc.guards.duplicate(true)
	if guards.size() != 2:
		return ERR_INVALID_DATA
	guards.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.shift[0] < b.shift[0])
	if loc.has("patrol_version"):
		if jitter or not patrols.is_empty():
			return ERR_INVALID_DATA
		points = loc.points.duplicate(true)
		watches = {guards[0].id: 0, guards[1].id: 1}
		if data.has("design"):
			custom = data.design.routes
		else:
			if Patrol.watch_index(data.plan.start_min, 0) == 1:
				guards.reverse()
			var change := Patrol.boundary(data.plan.start_min)
			guards[0].shift = [0, change]
			guards[1].shift = [change, 1800]
	var first: Dictionary = guards[0]
	var second: Dictionary = guards[1]
	var boundary: int = second.shift[0]
	if first.shift[1] != boundary:
		return ERR_INVALID_DATA
	var key := [data.sim, "schedule", first.id, "handover." + second.id, 0]
	var offset := 0
	var sample := -1
	if jitter:
		var rng := Rng.open(data.seed, key)
		if rng == null:
			return ERR_INVALID_DATA
		sample = rng.next_u32()
		while sample == 0xffffffff:
			sample = rng.next_u32()
		offset = sample % 3 - 1
	boundary += offset
	if boundary <= first.shift[0] or boundary > second.shift[1] or (boundary == second.shift[1] and watches.is_empty()):
		return ERR_INVALID_DATA
	first.shift[1] = boundary
	second.shift[0] = boundary
	for id in patrols:
		if id not in [first.id, second.id] or not patrols[id] is Array:
			return ERR_INVALID_DATA
	var paths := {}
	var times := {}
	var costs: int = data.rules.move
	for guard: Dictionary in guards:
		var start: Array = loc.points[guard.point]
		var path: Array[Vector2i] = [Vector2i(start[0], start[1])]
		times[guard.id] = []
		for point in patrols.get(guard.id, []):
			if not loc.points.has(point):
				return ERR_INVALID_DATA
			var goal: Array = loc.points[point]
			## Stanowiska T i L są niedostępne dla gracza, ale należą do grafu straży.
			var leg := Grid.find(loc.grid, path[-1], Vector2i(goal[0], goal[1]), costs)
			if leg.is_empty():
				return ERR_CANT_RESOLVE
			path.append_array(leg.slice(1))
			var arrival: int = guard.shift[0] + (path.size() - 1) * costs
			## Ruch poprzedza zmianę warty, ale tik zamknięcia wizyty już nie zachodzi.
			if arrival > guard.shift[1] or arrival >= data.contract.window_s[1]:
				return ERR_TIMEOUT
			times[guard.id].append(arrival)
		paths[guard.id] = path
	seconds = costs
	start_min = data.plan.start_min
	routes = paths
	arrivals = times
	shifts = {first.id: first.shift, second.id: second.shift}
	choice = {"key": key, "jitter": jitter, "sample": sample, "offset": offset, "boundary": boundary}
	return OK


func planned_cell(id: String, tick: int) -> Vector2i:
	var point := Patrol.point(start_min, tick, watches[id]) if custom.is_empty() else str(Patrol.stop(custom[watches[id]], tick).point)
	var cell: Array = points.get(point, [-1, -1])
	return Vector2i(cell[0], cell[1])


## Na posterunku strażnik obserwuje korytarz. W marszu patrzy wzdłuż ostatniego odcinka.
func planned_facing(id: String, tick: int) -> Vector2i:
	if not custom.is_empty():
		var stop := Patrol.stop(custom[watches[id]], tick)
		return preload("res://sim/input/level_design.gd").DIRECTIONS[stop.face]
	var cell := planned_cell(id, tick)
	if cell == routes[id][0]:
		return Vector2i.DOWN
	var previous := planned_cell(id, tick - seconds)
	return Vector2i.DOWN if previous.x < 0 else cell - previous


func active(tick: int) -> Array[String]:
	var ids: Array[String] = []
	for id: String in shifts:
		if shifts[id][0] <= tick and tick < shifts[id][1]:
			ids.append(id)
	return ids


func local_time(tick: int) -> Dictionary:
	@warning_ignore("integer_division")
	var date := World.at(start_min + tick / 60)
	if not date.is_empty():
		date["second"] = tick % 60
	return date
