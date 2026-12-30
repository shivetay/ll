@tool
extends RefCounted

const Item = preload("contract_item.gd")
const World = preload("world.gd")
const Kit = preload("catalog.gd")
const Schedule = preload("schedule.gd")
const Door = preload("door.gd")
const Timing = preload("res://sim/time/zone_timing.gd")
const ACTION := Timing.ACTION
var floor_cells := {}
var stations := {}
var locks := {}
var door: Door
var approach := {}
var via: Variant = null


func _init(w: Dictionary, keys: Array) -> void:
	for key: Dictionary in keys:
		locks[key.lock] = key.id
	for p: Vector2i in w.map.rooms:
		var room: Dictionary = w.map.rooms[p]
		for y in Kit.SIZE:
			for x in Kit.SIZE:
				if room.rows[y][x] == ".":
					floor_cells[p*Kit.SIZE+Vector2i(x,y)] = p
		for point: Vector2i in room.stations:
			stations[p*Kit.SIZE+point] = true
	for actor: Dictionary in w.staff:
		floor_cells.erase(actor.post)


## Nie dzielimy współrzędnych przez 12. Zachodnie wejścia mają ujemne współrzędne.
func _path(starts: Array, goal: Vector2i, held: Dictionary) -> Array:
	if not floor_cells.has(goal):
		return []
	var parent := {}
	var queue := []
	for start: Vector2i in starts:
		if floor_cells.has(start):
			parent[start] = start
			queue.append(start)
	var head := 0
	while head < queue.size():
		var p: Vector2i = queue[head]
		head += 1
		if p == goal:
			return Schedule.path(parent,goal)
		for direction: Vector2i in Kit.DIR:
			var q := p+direction
			if parent.has(q) or not floor_cells.has(q) or (stations.has(q) and q != goal):
				continue
			if approach.has(q) and p != approach[q]:
				continue
			var room: Vector2i = floor_cells[q]
			if door != null and floor_cells[p] != floor_cells[q] and door.blocks(p,q):
				continue
			if locks.has(room) and not held.has(locks[room]):
				continue
			parent[q] = p
			queue.append(q)
	return []


## Każdy odcinek pokonujemy również wstecz, z tym samym zestawem kluczy.
func trace(w: Dictionary, entry: Vector2i, order: Array, target: Vector2i,
		contact: Dictionary, start_s: int, window: int) -> Dictionary:
	if not Item.valid_target(w):
		return {"code":"MISSING_TARGET"}
	if locks.has(entry):
		return {"code":"NO_PLAN"}
	# Oba pola gniazda X rozpoczynają ten sam BFS. Remis wygrywa pole 5.
	var starts := []
	for x in [5,6]:
		starts.append(entry*Kit.SIZE+Kit.rotate(Vector2i(x,0),w.map.rooms[entry].ports.find("X")))
	var path := []
	var held := {}
	var tick := 0
	var events := []
	## Punkt pośredni to próg znanej bramy. Wracamy tym samym śladem,
	## więc zdarzenia klucza zachowują indeksy i rzeczywisty czas dojścia.
	if via != null:
		var room: Vector2i = via
		var side: int = w.map.rooms[room].ports.find("X")
		var waypoint := room*Kit.SIZE+Kit.rotate(Vector2i(5,0),side)
		path = _path(starts,waypoint,held)
		if path.is_empty():
			return {"code":"NO_PLAN"}
		tick = (path.size()-1)*Schedule.STEP
		starts = [waypoint]
	var stages := order.duplicate()
	if not contact.is_empty():
		stages.append(contact)
	var goal := {"cell":target}
	if w.has("prize"):
		goal.prize = w.prize.duplicate()
	stages.append(goal)
	for stage: Dictionary in stages:
		var leg := _path(starts,stage.cell,held)
		if leg.is_empty():
			return {"code":"NO_PLAN"}
		path.append_array(leg if path.is_empty() else leg.slice(1))
		starts = [stage.cell]
		tick += (leg.size()-1)*Schedule.STEP
		if door != null and stage.cell == target:
			var index := path.size()-2
			while index >= 0 and door.contains(path[index]):
				index -= 1
			if index < 0 or door.crossing.get(path[index]) != path[index+1]:
				return {"code":"NO_PLAN"}
			events.append({"at":index,"kind":"open","data":{"cell":path[index],"inside":path[index+1]}})
			tick += door.seconds
		if stage.has("lock"):
			held[stage.id] = path.size()-1
			events.append({"at":path.size()-1,"kind":"key","data":stage})
		elif stage.has("start"):
			events.append({"at":path.size()-1,"kind":"contact","data":stage})
			tick = maxi(tick,stage.start-start_s)
			var state := World.at(w.staff.front(),start_s+tick)
			if state.get("kind") != "work" or state.cell != w.staff.front().post \
					or start_s+tick+ACTION > mini(state.until,stage.end):
				return {"code":"NPC_UNAVAILABLE"}
		else:
			events.append({"at":path.size()-1,"kind":"take","data":stage})
		tick += ACTION
	var returns := {}
	var at := path.size()-1
	for i in range(order.size()-1,-1,-1):
		var key: Dictionary = order[i]
		var index: int = held[key.id]
		tick += (at-index)*Schedule.STEP+ACTION
		if tick > key.due_s:
			return {"code":"KEY_LATE","object":key.id}
		events.append({"at":2*(path.size()-1)-index,"kind":"return","data":key})
		returns[key.id] = tick
		at = index
	tick += at*Schedule.STEP
	if tick >= window:
		return {"code":"TIME_WINDOW"}
	var back := path.duplicate()
	back.reverse()
	path.append_array(back.slice(1))
	var plan := {"code":"OK","entry":entry,"path":path,"elapsed_s":tick,
		"margin_s":window-tick,"returns":returns,"events":events}
	if via != null:
		plan.via = via
	return plan
