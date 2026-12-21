@tool
extends RefCounted

const Items = preload("res://data/loadout.gd")
const Catalog = preload("res://data/actions.gd")
const View = preload("res://sim/recon/knowledge_view.gd")
const Graph = preload("res://sim/map/route_graph.gd")
const Solo = preload("res://sim/time/solo_time.gd")
const RNG = preload("res://sim/event_rng.gd")
var stage := ""
var hero: Dictionary
var kit: Dictionary
var effects := {}
var position: String
var tick := 0
var active := 0
var wire := false
var fatigue: int
var graph: Graph
var attempts := {}
var attempts_by_target := false
var start_min: int
var objects: Dictionary
## Planer zna publiczną zmianę warty, wykonawca podmienia ją na rzeczywisty harmonogram.
var handover := 60
var shifts := {"first": [0, 60], "second": [60, 1800]}


func _init(view: View, entry: String, start: int) -> void:
	stage = view.rules.get("k4","")
	if stage == "copy":
		effects["stamp"] = true
		for flag: String in view.rules.get("carried",[]):
			effects[flag] = true
	hero = view.rules.get("hero", {})
	start_min = start
	if view.rules.has("patrol"):
		handover = view.rules.get("handover", preload("res://data/patrol_clock.gd").boundary(start))
		shifts = {"first": [0, handover], "second": [handover, 1800]}
	position = entry
	graph = view.graph()
	objects = view.objects.duplicate()
	kit = Catalog.KIT.duplicate()
	kit.gold = view.rules.gold
	if view.rules.has("packed"):
		kit.merge(view.rules.packed, true)
	elif view.rules.has("inventory"):
		kit.merge(Items.STOCK, true)
	fatigue = view.rules.fatigue
	for fact: Dictionary in view.notes.entries(start):
		if fact.get("topic") == "wire" and fact.status == "confirmed" and fact.value == "SOUTH":
			wire = true


func variants(id: String) -> Array:
	if id in ["A03", "move", "run"]:
		return graph.points.keys()
	if id == "use":
		return ["desk"]
	if id == "wait":
		return [10, 30, 60, 120]
	return Catalog.ROWS[id][0]


func visible(id: String) -> bool:
	if (stage == "signature" and id == "A13") or (stage == "copy" and id == "use"):
		return false
	return id != "A11" or wire


func _block(id: String, option: Variant, point: String) -> String:
	if not visible(id):
		return "TARGET_UNAVAILABLE"
	if stage == "signature" and id == "use" and effects.has("signature"):
		return "ALREADY_TAKEN"
	if id in ["use", "A13"]:
		point = objects.get(option, "")
		if not graph.points.has(point):
			return "TARGET_UNAVAILABLE"
	if id in ["A02", "A08", "A10"]:
		var kind: String = {"A02": "cover", "A08": "lock", "A10": "light"}[id]
		if not objects.has(kind):
			return "TARGET_UNAVAILABLE"
		point = objects[kind]
	if id in ["move", "run", "A03"] and option == "passage" and not effects.has("door"):
		return "LOCKED"
	if point != "" and position != point:
		return "AT_" + point
	if id in ["A06", "A07"] and neutralized(tick):
		return "NO_GUARD"
	match id:
		"A05":
			if tick + 30 > handover:
				return "LATE_SLEEP"
		"A08":
			if effects.has("door"):
				return "DOOR_OPEN"
			if option == "key" and kit.key != kit.lock:
				return "KEY"
		"A09", "A14":
			if id == "A09" and not graph.can_climb(position, "seal"):
				return "NO_ROUTE"
			if kit.mass > kit.capacity:
				return "HEAVY"
			if id == "A14" and not effects.has("stamp" if stage == "signature" else "ledger"):
				return "NEED_LOOT"
		"A13":
			if effects.has("ledger"):
				return "ALREADY_TAKEN"
			if kit.mass + Items.LEDGER > kit.capacity:
				return "HEAVY"
	return ""


func _watch(at: int) -> Dictionary:
	for guard: String in shifts:
		var interval: Array = shifts[guard]
		if interval[0] <= at and at < interval[1]:
			return {"guard": guard, "until": interval[1]}
	return {}


func neutralized(at: int) -> bool:
	var offer: Dictionary = effects.get("offer", {})
	return effects.get("stun", 0) > at or asleep(at) or (not offer.is_empty() and offer == _watch(at))


func asleep(at: int) -> bool:
	return effects.has("sleep") and at >= handover and at < effects.sleep


## Wycena jest czysta. Zablokowane kroki nie pobierają zasobów i nie losują.
func quote(step: Array) -> Dictionary:
	var id: String = step[0]
	var option: Variant = step[1]
	var row: Array = Catalog.ROWS.get(id, [[], "", 0, 0, false, 0, "", 0])
	if id == "use":
		row = [[], "", 10, 0, false, 0, "", 0]
	if id == "A01" and option is int:
		if option <= start_min or option >= start_min + 30:
			return {"error": "TARGET_UNAVAILABLE"}
	elif id == "wait":
		if not option is int or option < 1 or option > 179:
			return {"error": "TARGET_UNAVAILABLE"}
	elif not option is String or (id == "A01" and option == "clock"):
		return {"error": "TARGET_UNAVAILABLE"}
	elif (not Catalog.ROWS.has(id) and id not in ["move", "use", "run"]) or option not in variants(id):
		return {"error": "TARGET_UNAVAILABLE"}
	var error := _block(id, option, row[1])
	var seconds: int = row[2]
	var noise: int = row[3]
	var physical: bool = row[4]
	var base: int = row[5]
	var resource: String = row[6]
	var amount: int = row[7]
	var cells := []
	var dest := position
	var heavy: bool = kit.mass * 4 > kit.capacity * 3
	var skip := (id == "A10" and effects.has("dark")) or (id == "A11" and effects.has("safe"))
	match id:
		"wait":
			seconds = option
		"A01":
			if option is int:
				seconds = maxi(0, (option - start_min) * 60 - tick)
			else:
				seconds = clampi(handover - tick, 0, 30 if option == "limit" else handover)
		"A02":
			seconds = maxi(0, handover - tick) if option == "shift" else String(option).to_int()
		"move", "run", "A03", "A12":
			dest = "seal" if id == "A12" else option
			var path := graph.route(position, dest)
			if error == "" and (dest == position or path.code != "OK"):
				error = "ALREADY_AT_TARGET" if dest == position else "NO_ROUTE"
			if error == "":
				cells = path.cells
				var distance: int = cells.size() - 1
				physical = true
				if id == "run":
					noise = 450
					seconds = (distance + 2) / 3
				elif id == "A03":
					seconds = (distance * 5 + 2) / 3
					var light: Vector2i = graph.points.get(objects.get("light", ""), Vector2i(-1, -1))
					if [light.x, light.y] not in cells or effects.has("dark") or neutralized(tick):
						base = 0
				else:
					noise = 100
					seconds = (distance * 5 + 5) / 6
		"A08":
			if option != "pick":
				base = 0
				seconds = 30 if option == "key" else 60
				noise = 200 if option == "key" else 700
				if option == "key":
					amount = 0
					resource = ""
		"A09":
			dest = "seal"
			if not heavy:
				base = 0
			if error == "":
				cells = [[graph.points.south.x, graph.points.south.y], [graph.points.seal.x, graph.points.seal.y]]
		"A14":
			if option == "vertical":
				seconds = 120
				resource = "rope"
				amount = 1
			elif option == "canal":
				seconds = 60
			if option != "vertical" or not heavy:
				base = 0
	if id in ["A01", "A02"] and seconds == 0:
		skip = true
	if skip:
		amount = 0
		seconds = 0
		noise = 0
		base = 0
	if error == "" and amount > 0 and kit[resource] < amount:
		error = "NEED_" + resource.to_upper()
	if not hero.is_empty():
		if id in ["move", "run", "A03"]:
			noise = (noise * (100 - hero.noise) + 50) / 100
		if id == "A08" and option == "pick" and hero.precise:
			seconds = (seconds * 70 + 99) / 100
		if id == "A11" and hero.mechanic:
			seconds = (seconds * 80 + 99) / 100
	var mod := [0, 0, seconds]
	if physical:
		mod = Solo.new(0, fatigue).physical(seconds, kit.get("strength", 0) >= 5 or hero.get("strong", false), tick, effects.get("potion", 0))
	var parts := [base, kit.get("bonus", 0), kit.get("gear", 0), 500 if effects.get("lure", 0) > tick else 0,
		-kit.get("difficulty", 0), mod[1] * 10]
	var chance := 0
	if base > 0:
		if not hero.is_empty():
			parts[1] += 100 * int(hero.tests.get(id, 0))
		for part: int in parts:
			chance += part
		chance = clampi(chance, 500, 9500)
	var watch := {}
	## Zbyt krótka warta blokuje ofertę przed pobraniem złota. Starsze
	## zamiary bez sakiewki zachowują poprzedni priorytet błędów.
	if id == "A06" and (error == "" or (kit.has("purse") and error == "NEED_GOLD")):
		watch = _watch(tick)
		if watch.is_empty() or tick + seconds >= watch.until:
			error = "SHIFT_END"
	return {"watch": watch, "action": id, "target": option, "start_s": tick, "end_s": tick + mod[2], "cells": cells,
		"dest": dest, "error": error, "noise": noise, "physical": physical, "chance": chance,
		"parts": parts, "resource": resource, "amount": amount, "skip": skip, "attempt": attempts.get(_attempt_key(id, option), 0) + 1}


## Ostatnie osiągnięte pole w danym tiku, również przy przerwaniu ruchu.
@warning_ignore("integer_division")
static func edge_at(q: Dictionary, at: int) -> int:
	var begin: int = q.get("action_start_s", q.start_s)
	if at <= begin:
		return 0
	return (at - begin) * (q.cells.size() - 1) / (q.end_s - begin)


func locate(cell: Vector2i) -> void:
	if graph.points[position] == cell:
		return
	for point: String in graph.points:
		if graph.points[point] == cell:
			position = point
			return
	position = "here"
	graph.points[position] = cell


## Tylko porównanie i próba M1 zmieniają numerację. Zachowaj strumienie zapisanych wizyt.
func _attempt_key(id: String, target: Variant) -> String:
	return id + "." + str(target) if attempts_by_target else id


func begin(q: Dictionary, seed := "", domain := "preview") -> void:
	if q.error != "" or q.skip:
		return
	if q.amount > 0 and not (q.action == "A13" and kit.has("purse")):
		kit[q.resource] -= q.amount
		if kit.has("purse") and q.resource in Items.CONSUMED:
			kit.mass -= Items.MASS[q.resource] * q.amount
			if kit[q.resource] == 0:
				kit.slot += 1
	attempts[_attempt_key(q.action, q.target)] = q.attempt
	if q.action == "A02":
		effects["hidden"] = q.end_s
	if q.chance > 0 and seed != "":
		var rng := RNG.open(seed, [1, domain, "player", q.action + "." + str(q.target), q.attempt])
		var roll := rng.next_u32()
		while roll >= 4294960000:
			roll = rng.next_u32()
		q["roll"] = roll % 10000


func finish(q: Dictionary) -> String:
	tick = q.end_s
	if q.skip:
		return ""
	if q.physical:
		active += q.end_s - q.start_s
	if q.action == "A06" and (q.watch.is_empty() or _watch(tick) != q.watch or neutralized(tick)):
		return "SHIFT_END"
	if q.get("roll", -1) >= q.chance:
		if q.action == "A08":
			q.noise = 300 if kit.tool == 0 else 100
		if q.action != "A03":
			return "CARD_FAILED"
		effects["conflict"] = true
	position = q.dest
	match q.action:
		"use":
			if stage == "signature":
				effects["signature"] = true
			effects["stamp"] = true
		"A01":
			if tick < handover and q.target == "limit":
				return "TIMEOUT"
		"A02": effects.erase("hidden")
		"A04": effects["lure"] = tick + 60
		"A05": effects["sleep"] = 1860
		"A06": effects["offer"] = q.watch.duplicate()
		"A07": effects["stun"] = mini(tick + 120, handover) if tick < handover else tick + 120
		"A08":
			effects["door"] = true
			if q.target == "force":
				effects["trace"] = true
		"A10": effects["dark"] = true
		"A11": effects["safe"] = true
		"A13":
			effects["ledger"] = true
			kit.mass += Items.LEDGER
			if kit.has("peak"):
				kit.slot -= 1
				kit.peak = maxi(kit.peak, kit.mass)
		"A14": return "SUCCESS" if effects.has("stamp") else "MISSING_STAMP"
	return ""
