@tool
extends RefCounted

const Neighbors = preload("neighbors.gd")
const Kit = preload("catalog.gd")


static func distances(graph: Dictionary, starts: Array) -> Dictionary:
	var queue := starts.duplicate()
	var seen := {}
	for p: Vector2i in starts:
		seen[p] = 0
	var head := 0
	while head < queue.size():
		var p: Vector2i = queue[head]
		head += 1
		for side in 4:
			if graph[p][side] in ["-","X"]:
				continue
			var q: Vector2i = p + Kit.DIR[side]
			if not seen.has(q):
				seen[q] = seen[p]+1
				queue.append(q)
	return seen


## Wszystkie przejścia i pola obsługi muszą być połączone także przy zajętych stanowiskach.
static func reachable(room: Dictionary) -> bool:
	var start := Vector2i(5,5)
	var queue := [start]
	var seen := {start:true}
	var head := 0
	while head < queue.size():
		var p: Vector2i = queue[head]
		head += 1
		for direction: Vector2i in Kit.DIR:
			var q := p+direction
			if not seen.has(q) and q not in room.stations and Rect2i(0,0,12,12).has_point(q) and room.rows[q.y][q.x] == ".":
				seen[q] = true
				queue.append(q)
	for station: Vector2i in room.stations:
		if room.rows[station.y][station.x] != "." or not Kit.DIR.any(func(d: Vector2i) -> bool: return seen.has(station+d)):
			return false
	for side in 4:
		if room.ports[side] == "-":
			continue
		var margin := 4 if room.ports[side] in ["A","R"] else 5
		for i in range(margin,12-margin):
			if not seen.has(Kit.rotate(Vector2i(i,0),side)):
				return false
	return true


## Najpierw sprawdź wszystkie rekordy. Sąsiad może wystąpić przed własną walidacją.
static func well_formed(w: Dictionary) -> bool:
	for key in ["family","signature","version"]:
		if not w.get(key) is String:
			return false
	for key in ["k","seed","attempt","edges"]:
		if not w.get(key) is int:
			return false
	if not w.get("rooms") is Dictionary or not w.get("entries") is Array or not w.get("routes") is Array \
			or not w.get("target") is Vector2i or not w.get("hidden") is Vector2i:
		return false
	for entry: Variant in w.entries:
		if not entry is Vector2i:
			return false
	for route: Variant in w.routes:
		if not route is Array:
			return false
		for point: Variant in route:
			if not point is Vector2i:
				return false
	for p: Variant in w.rooms:
		var r: Variant = w.rooms[p]
		if not p is Vector2i or not r is Dictionary:
			return false
		if not r.get("id") is String or not r.get("variant") is String or not r.get("turns") is int \
				or not r.get("ports") is String or not r.get("rows") is Array or not r.get("stations") is Array:
			return false
		for row: Variant in r.rows:
			if not row is String:
				return false
		for station: Variant in r.stations:
			if not station is Vector2i:
				return false
	return true


static func check(world: Dictionary, kit: Kit) -> String:
	if not well_formed(world):
		return "BAD_DATA"
	var rooms: Dictionary = world.rooms
	if not rooms.has(world.target) or world.target in world.entries:
		return "MISSING_TARGET"
	var ids := {}
	var graph := {}
	var entries := []
	var edges := 0
	for p: Vector2i in rooms:
		var r: Dictionary = rooms[p]
		if r.id in ["D01","D02"] or not kit.fits(r.id,r.variant,r.turns,r.ports):
			return "BAD_SOCKET"
		ids[p] = r.id
		if r.id == "L06" and ("I" not in r.ports or (r.variant == "B" and "P" not in r.ports)):
			return "BAD_SOCKET"
		graph[p] = r.ports
		var expected := kit.room(r.id,r.variant,r.turns,r.ports)
		if expected.rows != r.rows or expected.stations != r.stations:
			return "BAD_TILE"
		if not reachable(r):
			return "DISCONNECTED"
		for side in 4:
			var code: String = r.ports[side]
			var other: Dictionary = rooms.get(p+Kit.DIR[side],{})
			if code == "X":
				if not other.is_empty():
					return "BAD_SOCKET"
				entries.append(p)
			elif code != "-":
				if other.is_empty() or other.ports.length() != 4 or other.ports[(side+2)%4] != code \
						or (r.id.begins_with("E") and other.id.begins_with("E")):
					return "BAD_SOCKET"
				edges += 1
	entries.sort()
	var supplied: Array = world.entries.duplicate()
	supplied.sort()
	if entries.size() < 2 or entries != supplied or world.hidden not in entries:
		return "BAD_ENTRY"
	if edges != 2*world.edges or world.edges < rooms.size() or distances(graph,[entries[0]]).size() != rooms.size():
		return "DISCONNECTED"
	if not Neighbors.valid(ids,Neighbors.links(graph)):
		return "BAD_NEIGHBOR"
	var start: Vector2i = entries[1] if entries[0] == world.hidden else entries[0]
	var expected_routes := routes(graph,start,world.target)
	if expected_routes.is_empty() or expected_routes != world.get("routes",[]):
		return "NO_ALTERNATIVE"
	return ""


## Druga trasa musi omijać choć jedno połączenie pierwszej. Sień może mieć tylko jedne drzwi.
static func routes(graph: Dictionary, start: Vector2i, goal: Vector2i) -> Array:
	var main := _path(graph,start,goal,[])
	for i in range(1,main.size()):
		var alternative := _path(graph,start,goal,[main[i-1],main[i]])
		if not alternative.is_empty():
			return [main,alternative]
	return []


static func _path(graph: Dictionary, start: Vector2i, goal: Vector2i, blocked: Array) -> Array:
	var queue := [start]
	var previous := {start:start}
	var head := 0
	while head < queue.size():
		var p: Vector2i = queue[head]
		head += 1
		if p == goal:
			var route := [goal]
			while route.front() != start:
				route.push_front(previous[route.front()])
			return route
		for side in 4:
			var q: Vector2i = p+Kit.DIR[side]
			if graph[p][side] in ["-","X"] or previous.has(q) or (p in blocked and q in blocked):
				continue
			previous[q] = p
			queue.append(q)
	return []
