@tool
extends RefCounted

const World = preload("world.gd")
const Route = preload("check_route.gd")

var start_s: int
var window: int
var hidden: Vector2i
var gate_until: int
var staff: Array
var target: Vector2i
var locks := {}
var rooms := {}
var moving := {}
var lead_start: int
var lead_end: int
var result: Dictionary
var held := {}


func _init(w: Dictionary, request: Dictionary, start_min: int) -> void:
	start_s = start_min*60
	window = request.get("window_s",1800)
	hidden = w.map.hidden
	gate_until = -1
	if request.get("scout",false):
		for fact: Dictionary in w.facts:
			if fact.topic == "gate":
				gate_until = fact.until*60-start_s
	target = w.map.target*12+w.map.rooms[w.map.target].stations[0]
	var day := start_min/1440+1
	staff = w.staff if day == w.day else World.populate(w.map,day).staff
	for key: Dictionary in request.get("keys",[]):
		locks[key.lock] = key.id
	if not locks.is_empty():
		for p: Vector2i in w.map.rooms:
			for y in 12:
				for x in 12:
					rooms[p*12+Vector2i(x,y)] = p


## Losujemy odchylenie względem nominalnego początku zmiany, tylko raz na aktora.
## Nie dodajemy do niego ponownie odchylenia z podglądu autora.
func _schedule(seed_key: String) -> void:
	moving.clear()
	for actor: Dictionary in staff:
		var offset := (World.Maps.stream(seed_key,actor.id).next_u32()%5-2)*60
		result.offsets[actor.id] = offset
		var nominal := (start_s/86400)*86400+int(World.DATA.data.shifts[actor.shift])*60
		var shift: int = nominal+offset-actor.blocks[1].start-start_s
		if actor.id == staff[0].id:
			lead_start = actor.blocks[1].start+shift
			lead_end = actor.blocks[1].end+shift
		for block: Dictionary in [actor.blocks.front(),actor.blocks.back()]:
			var first: int = block.start+shift
			var last: int = block.end+shift
			for tick in range(maxi(0,first),mini(window,last)):
				if not moving.has(tick):
					moving[tick] = []
				moving[tick].append(block.path[(tick-first)/World.STEP])


func _advance(seconds: int) -> bool:
	for i in seconds:
		result.tick += 1
		if result.tick >= window:
			return false
	return true


func _move(next: Vector2i) -> String:
	if result.cell.distance_squared_to(next) != 1:
		return "NO_PLAN"
	if not locks.is_empty():
		var room: Vector2i = rooms[next]
		if locks.has(room) and not held.has(locks[room]):
			return "LOCKED"
	if not _advance(World.STEP):
		return "TIME_WINDOW"
	while moving.has(result.tick) and next in moving[result.tick]:
		if not _advance(1):
			return "TIME_WINDOW"
	result.cell = next
	return ""


func _event(event: Dictionary) -> String:
	var data: Dictionary = event.data
	if result.cell != data.cell:
		return "NO_PLAN"
	if event.kind == "contact":
		var begin := maxi(lead_start,data.start-start_s)
		if not _advance(maxi(0,begin-result.tick)):
			return "TIME_WINDOW"
	if not _advance(Route.ACTION):
		return "TIME_WINDOW"
	match event.kind:
		"key","return":
			if data.source == hidden:
				if result.tick >= gate_until:
					return "FACT_UNAVAILABLE"
				result.margin_s = mini(result.margin_s,gate_until-result.tick)
			if event.kind == "key":
				held[data.id] = result.cell
			else:
				if held.get(data.id) != result.cell:
					return "BAD_KEY"
				if result.tick > data.due_s:
					return "KEY_LATE"
				result.margin_s = mini(result.margin_s,data.due_s-result.tick)
				result.returns[data.id] = result.tick
				held.erase(data.id)
		"contact":
			var end := mini(lead_end,data.end-start_s)
			if result.tick > end or data.id != staff[0].id:
				return "NPC_UNAVAILABLE"
			result.contact = data.id
			result.margin_s = mini(result.margin_s,end-result.tick)
		"take":
			if result.cell != target:
				return "MISSING_TARGET"
			result.taken = true
	return ""


func sample(plan: Dictionary, seed_key: String) -> Dictionary:
	held.clear()
	result = {"code":"NO_PLAN","seed":seed_key,"tick":0,"cell":plan.path.front(),
		"offsets":{},"taken":false,"returns":{},"contact":"","margin_s":window}
	_schedule(seed_key)
	var cursor := 0
	for i in plan.path.size():
		if i > 0:
			result.code = _move(plan.path[i])
			if result.code != "":
				return result
		while cursor < plan.events.size() and plan.events[cursor].at == i:
			result.code = _event(plan.events[cursor])
			if result.code != "":
				return result
			cursor += 1
	if plan.entry == hidden and result.tick >= gate_until:
		result.code = "FACT_UNAVAILABLE"
	elif cursor != plan.events.size() or not held.is_empty() or not result.taken or result.cell != plan.path.front():
		result.code = "NO_PLAN"
	else:
		result.code = "SUCCESS"
		result.margin_s = mini(result.margin_s,window-result.tick)
		if plan.entry == hidden:
			result.margin_s = mini(result.margin_s,gate_until-result.tick)
	return result
