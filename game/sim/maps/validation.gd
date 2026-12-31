@tool
extends RefCounted

const Lots = preload("valuables.gd")
const World = preload("world.gd")
const Route = preload("check_route.gd")
const ACTION := Route.ACTION
const MAX_KEYS := 3


static func _station(w: Dictionary, room: Vector2i) -> Dictionary:
	var ref := "%d/%d/I0" % [room.x,room.y]
	if not w.objects.get(ref) is Dictionary:
		return {}
	var obj: Dictionary = w.objects[ref]
	if not w.map.rooms.has(room) or obj.get("room") != room:
		return {}
	if obj.get("cell") != room*12+w.map.rooms[room].stations[0]:
		return {}
	var card: Dictionary = w.map.rooms[room]
	if obj.get("type") != World.DATA.data.rooms[card.id][card.variant][0]:
		return {}
	return obj


## Do trzech kluczy daje najwyżej sześć kolejności. Cykl nie ma pierwszego pobrania.
static func _orders(keys: Array, locks: Dictionary, held: Dictionary, order: Array, out: Array) -> void:
	if order.size() == keys.size():
		out.append(order.duplicate())
		return
	for key: Dictionary in keys:
		if held.has(key.id) or (locks.has(key.source) and not held.has(locks[key.source])):
			continue
		held[key.id] = true
		order.append(key)
		_orders(keys,locks,held,order,out)
		order.pop_back()
		held.erase(key.id)


static func _prepare(w: Dictionary, keys: Array, orders: Array, known: Dictionary) -> String:
	if keys.size() > MAX_KEYS:
		return "SEARCH_LIMIT"
	var ids := {}
	var locks := {}
	for key: Variant in keys:
		if not key is Dictionary or not key.get("id") is String or key.id.is_empty() or ids.has(key.id):
			return "BAD_KEY"
		if not key.get("source") is Vector2i or not key.get("lock") is Vector2i \
				or not key.get("due_s") is int or key.due_s < 0:
			return "BAD_KEY"
		if key.source in w.map.entries and key.source not in known.entries:
			return "FACT_UNAVAILABLE"
		var obj := _station(w,key.source)
		if obj.is_empty() or not w.map.rooms.has(key.lock) or locks.has(key.lock):
			return "BAD_KEY"
		ids[key.id] = true
		locks[key.lock] = key.id
		key.cell = obj.cell
	keys.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return a.id < b.id)
	_orders(keys,locks,{},[],orders)
	return "DEPENDENCY_CYCLE" if orders.is_empty() else ""


static func _valid_request(request: Dictionary) -> bool:
	var types := {"scout":TYPE_BOOL,"wait_min":TYPE_INT,"deadline_min":TYPE_INT,
		"window_s":TYPE_INT,"capacity":TYPE_INT,"entry":TYPE_VECTOR2I,"contact":TYPE_STRING,"keys":TYPE_ARRAY}
	for field: Variant in request:
		if not types.has(field) or typeof(request[field]) != types[field]:
			return false
	if not Lots.valid_capacity(request.get("capacity",Lots.Kit.CAPACITY)):
		return false
	return request.get("wait_min",0) <= 1440 and request.get("window_s",1800) <= 86400


static func _valid_sources(w: Dictionary) -> bool:
	if not w.get("client") is Dictionary or not w.get("facts") is Array or w.day < 1 or w.day > 9999:
		return false
	var entries: Array = w.map.entries.duplicate()
	entries.erase(w.map.hidden)
	entries.sort()
	if w.client != {"target":w.map.target,"entries":entries,"staff":[]}:
		return false
	var start: int = (w.day-1)*1440
	for fact: Variant in w.facts:
		if not fact is Dictionary or fact.get("topic") not in ["gate","shift"] \
				or fact.get("source") != "scout" or fact.get("owner") != w.map.signature \
				or fact.get("from") != start+720 or fact.get("until") != start+(2160 if fact.topic=="gate" else 1440):
			return false
	return true


## Porównaj z katalogiem i rozkładem z tego samego ziarna przed World.at().
## Przerwa w miejsce pracy oznacza nieobecność, o ile pozycja i czasy się zgadzają.
static func _valid_staff(w: Dictionary) -> bool:
	# Mapa została już sprawdzona z wersją właściwą dla tej wizyty.
	var items := World.objects(w.map)
	var staff := World._staff(w.map,w.day,items)
	if staff.is_empty() or w.staff.size() != staff.size():
		return false
	for i in w.staff.size():
		var actor: Variant = w.staff[i]
		var reference: Dictionary = staff[i]
		if not actor is Dictionary or not actor.get("blocks") is Array \
				or actor.blocks.size() != reference.blocks.size():
			return false
		if w.objects.get(reference.object) != items[reference.object]:
			return false
		for j in [1,3]:
			if actor.blocks[j] is Dictionary and actor.blocks[j].get("kind") == "break":
				reference.blocks[j].kind = "break"
		if actor != reference:
			return false
	return true


## Wspólna kontrola świata i wiedzy. Wybór metody i trasy należy do wywołującego.
static func prepare_visit(w: Dictionary, request: Dictionary, context: Dictionary, gate: Dictionary = {},
		map_version := World.Maps.VERSION) -> Dictionary:
	context.clear()
	var report := {"code":"BAD_WORLD","plans":[],"version":"check-1"}
	if not w.get("map") is Dictionary or not w.get("objects") is Dictionary \
			or not w.get("staff") is Array or w.staff.is_empty() or not w.get("day") is int:
		return report
	if not _valid_request(request):
		report.code = "BAD_REQUEST"
		return report
	var map: Dictionary = w.map
	var error := World.Maps.new().check(map,map_version)
	if error != "":
		report.code = error
		return report
	var target := _station(w,map.target)
	report.merge({"seed":map.seed,"attempt":map.attempt,"signature":map.signature,
		"family":map.family,"k":map.k,"object":"%d/%d/I0" % [map.target.x,map.target.y]})
	if target.is_empty() or not Route.Item.valid_target(w):
		report.code = "MISSING_TARGET"
		return report
	if not _valid_sources(w) or not _valid_staff(w):
		return report
	var base: int = (w.day-1)*1440
	var scout: bool = request.get("scout",false)
	var wait_min: int = request.get("wait_min",0)
	var window: int = request.get("window_s",1800)
	var start := base+(720 if scout else 0)+wait_min
	if not gate.is_empty():
		if not scout or not gate.get("from") is int or gate != World.gate_at(w,gate.from):
			report.code = "FACT_UNAVAILABLE"
			return report
		start = gate.from+wait_min
		if start < base or start >= base+2160:
			report.code = "TIME_WINDOW"
			return report
		w = w.duplicate()
		w.facts = [gate.duplicate(true)]
	report.start_min = start
	report.finish_min = start+1440
	if wait_min < 0 or window <= 0 or report.finish_min > request.get("deadline_min",base+2880):
		report.code = "TIME_WINDOW"
		return report
	var evidence := World.scout(w) if scout else []
	# Zwiad pozostaje z dnia pozyskania. Obsada zależy od dnia wejścia.
	var visit_day := start/1440+1
	if visit_day != w.day:
		var visit := World.populate(map,visit_day)
		if visit.is_empty():
			report.code = "TIME_WINDOW"
			return report
		for actor: Dictionary in visit.staff:
			if w.objects.get(actor.object) != visit.objects[actor.object]:
				return report
		w = w.duplicate()
		w.staff = visit.staff
		w.day = visit_day
	var known := World.player(w,start,evidence)
	if (map.k > 3 and map.hidden not in known.entries) or (request.has("entry") and request.entry not in known.entries):
		report.code = "FACT_UNAVAILABLE"
		return report
	report.code = "OK"
	context.merge({"world":w,"known":known,"target":target})
	return report


static func run(w: Dictionary, request: Dictionary = {}) -> Dictionary:
	var context := {}
	var report := prepare_visit(w,request,context)
	if report.code != "OK":
		return report
	w = context.world
	var known: Dictionary = context.known
	var target: Dictionary = context.target
	var start: int = report.start_min
	var window: int = request.get("window_s",1800)
	var contact := {}
	if request.has("contact"):
		var actor: Dictionary = w.staff.front()
		var block: Dictionary = actor.blocks[1]
		var item: Variant = w.objects.get(actor.get("object"))
		if request.contact != actor.id or block.get("kind") != "work" or block.get("cell") != actor.post \
				or not item is Dictionary or not item.get("cell") is Vector2i \
				or actor.post.distance_squared_to(item.cell) != 1:
			report.code = "NPC_UNAVAILABLE"
			return report
		if known.staff.is_empty():
			report.code = "FACT_UNAVAILABLE"
			return report
		contact = known.staff.front().duplicate()
		contact.cell = w.objects[actor.object].cell
	var orders := []
	var keys: Array = request.get("keys",[]).duplicate(true)
	report.code = _prepare(w,keys,orders,known)
	if report.code != "":
		return report
	var grid := Route.new(w,keys)
	var target_id: String = report.object
	report.code = "NO_PLAN"
	for entry: Vector2i in known.entries:
		if request.has("entry") and entry != request.entry:
			continue
		var best := {}
		for order: Array in orders:
			var plan := grid.trace(w,entry,order,target.cell,contact,start*60,window)
			if plan.code != "OK":
				if report.plans.is_empty() and plan.code != "NO_PLAN":
					report.code = plan.code
					report.object = plan.get("object",target_id)
				continue
			if best.is_empty() or plan.elapsed_s < best.elapsed_s:
				best = plan
		if not best.is_empty():
			report.plans.append(best)
			report.code = "OK"
			report.object = target_id
	return report
