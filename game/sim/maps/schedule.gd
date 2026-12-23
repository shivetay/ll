@tool
extends RefCounted

const Kit = preload("catalog.gd")
const STEP := 2
const DAY := 86400


## Jedno przejście BFS dla całej obsady. Stanowiska są końcami tras, nigdy skrótami.
static func paths(map: Dictionary, reserved: Dictionary = {}) -> Dictionary:
	var start: Vector2i = map.routes[0][0]
	var gate: Vector2i = start*12+Kit.rotate(Vector2i(5,0),map.rooms[start].ports.find("X"))
	var floor_cells := {}
	var posts := reserved.duplicate()
	for p: Vector2i in map.rooms:
		var room: Dictionary = map.rooms[p]
		for y in 12:
			for x in 12:
				if room.rows[y][x] == ".":
					floor_cells[p*12+Vector2i(x,y)] = true
		for point: Vector2i in room.stations:
			posts[p*12+point] = true
	var queue := [gate]
	var parent := {gate:gate}
	var head := 0
	while head < queue.size():
		var p: Vector2i = queue[head]
		head += 1
		for d: Vector2i in Kit.DIR:
			var q := p+d
			if floor_cells.has(q) and not parent.has(q):
				parent[q] = p
				if not posts.has(q):
					queue.append(q)
	return parent


static func path(parent: Dictionary, end: Vector2i) -> Array:
	if not parent.has(end):
		return []
	var result := [end]
	while parent[end] != end:
		end = parent[end]
		result.append(end)
	result.reverse()
	return result


static func _stop(kind: String, start: int, end: int, cell: Vector2i) -> Dictionary:
	return {"kind":kind,"start":start,"end":end,"cell":cell}


static func blocks(day: int, shift: int, approach: Array, short_day: bool, offset: int) -> Array:
	if approach.size() < 2:
		return []
	var start := (day-1)*DAY+(shift+offset)*60
	var walk := (approach.size()-1)*STEP
	var stop := start+(240 if short_day else 480)*60
	var pause := start+(120 if short_day else 165)*60
	var resume := pause+(15 if short_day else 30)*60
	var post: Vector2i = approach.back()
	var back := approach.duplicate()
	back.reverse()
	if start-walk < (day-1)*DAY or stop+walk > day*DAY:
		return []
	return [{"kind":"in","start":start-walk,"end":start,"path":approach},
		_stop("work",start,pause,post),_stop("break",pause,resume,post),
		_stop("work",resume,stop,post),{"kind":"out","start":stop,"end":stop+walk,"path":back}]


static func at(actor: Dictionary, second: int) -> Dictionary:
	for b: Dictionary in actor.blocks:
		if second >= b.start and second < b.end:
			var cell: Vector2i = b.path[(second-b.start)/STEP] if b.has("path") else b.cell
			return {"id":actor.id,"cell":cell,"kind":b.kind,"until":b.end}
	return {}
