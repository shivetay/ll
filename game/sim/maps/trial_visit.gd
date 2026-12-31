@tool
extends RefCounted

const Item = preload("contract_item.gd")
const World = preload("world.gd")
const Market = preload("market.gd")
const Door = preload("door.gd")
const Route = preload("check_route.gd")

var capacity := -1
var prize := {}
var k: int
var start_s: int
var window: int
var hidden: Vector2i
var gate_from: int
var gate_until: int
var staff: Array
var target: Vector2i
var required_contact := {}
var required_keys := {}
var door: Door
var market: Market
var profile_key := ""
var locks := {}
var rooms := {}
var moving := {}
var lead_start: int
var lead_end: int
var result: Dictionary
var held := {}


func _init(w: Dictionary, request: Dictionary, start_min: int) -> void:
	k = w.map.k
	var limit: Variant = request.get("capacity",Item.Lots.Kit.CAPACITY)
	if Item.Lots.valid_capacity(limit):
		capacity = limit
	if w.has("prize"):
		if w.prize is Dictionary:
			prize = w.prize.duplicate()
		if prize.is_empty() or prize != Item.place(w,prize):
			prize = {"invalid":true}
	start_s = start_min*60
	window = request.get("window_s",1800)
	hidden = w.map.hidden
	gate_until = -1
	if request.get("scout",false):
		for fact: Dictionary in w.facts:
			if fact.topic == "gate":
				gate_from = fact.from*60-start_s
				gate_until = fact.until*60-start_s
	target = w.map.target*12+w.map.rooms[w.map.target].stations[0]
	var day := start_min/1440+1
	staff = w.staff if day == w.day else World.populate(w.map,day).staff
	if request.has("contact"):
		var lead: Dictionary = staff.front()
		var block: Dictionary = lead.blocks[1]
		required_contact = {"id":request.contact,"cell":w.objects[lead.object].cell,
			"start":block.start,"end":block.end}
	for key: Dictionary in request.get("keys",[]):
		var expected := key.duplicate(true)
		expected.cell = key.source*12+w.map.rooms[key.source].stations[0]
		required_keys[key.id] = expected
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


func _enter(cell: Vector2i) -> bool:
	while moving.has(result.tick) and cell in moving[result.tick]:
		if not _advance(1):
			return false
	if market != null:
		result.previous = result.cell
	result.cell = cell
	return true


func _move(next: Vector2i) -> String:
	if market != null and not market.grid.floor_cells.has(next):
		return "NO_PLAN"
	if result.cell.distance_squared_to(next) != 1:
		return "NO_PLAN"
	if door != null and (door.blocks(result.cell,next) or (door.contains(next) and not result.opened)):
		return "LOCKED"
	if not locks.is_empty():
		var room: Vector2i = rooms[next]
		if locks.has(room) and not held.has(locks[room]):
			return "LOCKED"
	if not _advance(World.STEP):
		return "TIME_WINDOW"
	return "" if _enter(next) else "TIME_WINDOW"


func _knows_gate() -> bool:
	return gate_from <= result.tick and result.tick < gate_until


func _event(event: Dictionary, path: Array) -> String:
	var data: Dictionary = event.data
	if result.cell != data.get("cell"):
		return "NO_PLAN"
	if event.kind == "distract":
		var next: int = event.at+1
		if market == null or result.method != "distract" or result.cell != market.side \
				or result.taken or result.noise != 0 or next >= path.size() or path[next] != target:
			return "NO_PLAN"
		if not _knows_gate():
			return "FACT_UNAVAILABLE"
		result.lures -= Market.A04[7]
		result.noise = Market.A04[3]
		if not _advance(market.seconds):
			return "TIME_WINDOW"
		return market.react(start_s,result)
	if event.kind == "open":
		var next: int = event.at+1
		if door == null or result.opened or not door.crossing.has(result.cell) \
				or next >= path.size() or not data.get("inside") is Vector2i \
				or door.crossing[result.cell] != data.inside or path[next] != data.inside:
			return "NO_PLAN"
		var reason := door.reason()
		if reason != "":
			return reason
		if not _knows_gate():
			return "FACT_UNAVAILABLE"
		if door.method == "key" and not held.has(Door.KEY):
			return "BAD_KEY"
		if door.method == "force":
			result.uses -= 1
		result.noise = Door.NOISE[door.method]
		if not _advance(door.seconds):
			return "TIME_WINDOW"
		if not _knows_gate():
			return "FACT_UNAVAILABLE"
		result.margin_s = mini(result.margin_s,gate_until-result.tick)
		result.opened = true
		result.trace = door.method == "force"
		return ""
	if event.kind == "contact":
		if data != required_contact or result.contact != "" or result.taken:
			return "NPC_UNAVAILABLE"
		var begin := maxi(lead_start,data.start-start_s)
		if not _advance(maxi(0,begin-result.tick)):
			return "TIME_WINDOW"
	var needs_proof: bool = event.kind in ["key","return"] and (door != null or data.get("source") == hidden)
	if needs_proof and not _knows_gate():
		return "FACT_UNAVAILABLE"
	if not _advance(Route.ACTION):
		return "TIME_WINDOW"
	match event.kind:
		"key","return":
			if required_keys.get(data.get("id")) != data or result.returns.has(data.id):
				return "BAD_KEY"
			if needs_proof:
				if not _knows_gate():
					return "FACT_UNAVAILABLE"
				result.margin_s = mini(result.margin_s,gate_until-result.tick)
			if event.kind == "key":
				if held.has(data.id) or result.taken:
					return "BAD_KEY"
				held[data.id] = result.cell
			else:
				if not result.taken or held.get(data.id) != result.cell:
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
			if data.get("prize",{}) != prize or prize.has("invalid") or result.cell != target or result.taken:
				return "MISSING_TARGET"
			if held.size() != required_keys.size() or result.contact != required_contact.get("id",""):
				return "NO_PLAN"
			if market != null:
				if not _knows_gate():
					return "FACT_UNAVAILABLE"
				result.margin_s = mini(result.margin_s,gate_until-result.tick)
				var failure := market.take(start_s,result)
				if failure != "":
					return failure
			result.taken = true
			if not prize.is_empty():
				result.taken_id = prize.id
				result.taken_tick = result.tick
				if prize.has("lot"):
					result.taken_value = data.prize.lot.value
				if prize.has("owner"):
					result.taken_condition = data.prize.condition
		_:
			return "NO_PLAN"
	return ""


func sample(plan: Dictionary, seed_key: String, record := false) -> Dictionary:
	held.clear()
	result = {"code":"NO_PLAN","seed":seed_key,"tick":0,"cell":null,"entry_tick":-1,
		"offsets":{},"taken":false,"returns":{},"contact":"","margin_s":window}
	if record:
		result.journal = []
	if market != null:
		var method: String = plan.get("method","")
		var error := market.reason(method)
		if error != "":
			result.code = error
			return result
		result.merge({"method":method,"entry":plan.get("entry"),"k":market.k,
			"lures":market.lures,"noise":0,"distracted":"","until_s":0})
	elif plan.get("method","") in Market.METHODS:
		return result
	if door != null:
		if plan.get("method") != door.method:
			return result
		result.merge({"opened":false,"trace":false,"noise":0,"uses":door.uses})
	# Każda próba i osobne wykonanie rezerwują masę sprzętu wybranej metody.
	if prize.has("lot") and not Item.Lots.fits(prize.lot,Item.Lots.room(capacity,plan.get("method",""))):
		result.code = "OVER_CAPACITY"
		return result
	if not plan.get("path") is Array or plan.path.is_empty() or not plan.get("events") is Array:
		return result
	if market != null and not market.valid_route(plan):
		return result
	_schedule(seed_key)
	if not _enter(plan.path.front()):
		result.code = "TIME_WINDOW"
		return result
	result.entry_tick = result.tick
	if market != null and plan.entry == hidden and not _knows_gate():
		result.code = "FACT_UNAVAILABLE"
		return result
	var cursor := 0
	for i in plan.path.size():
		if i > 0:
			result.code = _move(plan.path[i])
			if result.code != "":
				return result
		while cursor < plan.events.size() and plan.events[cursor].at == i:
			var started: int = result.tick
			result.code = _event(plan.events[cursor],plan.path)
			if result.code != "":
				if record:
					result.interrupted_at = started
				return result
			if record:
				result.journal.append([plan.events[cursor].kind,started,result.tick])
			cursor += 1
	if door != null and not result.opened:
		result.code = "LOCKED"
	elif plan.entry == hidden and not _knows_gate():
		result.code = "FACT_UNAVAILABLE"
	elif cursor != plan.events.size() or not held.is_empty() or not result.taken or result.cell != plan.path.front() \
			or result.returns.size() != required_keys.size() or result.contact != required_contact.get("id",""):
		result.code = "NO_PLAN"
	else:
		if not prize.is_empty():
			result.extracted_id = result.taken_id
			if prize.has("owner"):
				result.handover = Item.handover(prize,result.extracted_id,result.taken_condition)
				if result.handover.is_empty():
					result.code = "MISSING_TARGET"
					return result
		result.code = "SUCCESS"
		result.margin_s = mini(result.margin_s,window-result.tick)
		if plan.entry == hidden:
			result.margin_s = mini(result.margin_s,gate_until-result.tick)
	return result
