extends RefCounted

const Items = preload("res://data/loadout.gd")
const Cards = preload("res://data/actions.gd")
const Backup = preload("backup.gd")
const EMPTY := {"lure": 0, "sleep": 0, "tool": 0, "rope": 0, "key": 0, "gold": 0}


static func valid(bag: Variant) -> bool:
	if not bag is Dictionary or bag.size() != EMPTY.size():
		return false
	for id: String in EMPTY:
		if not bag.get(id) is int or bag[id] < 0 or bag[id] > Items.STOCK.get(id, 2147483647):
			return false
	return bag.tool in [0, Items.STOCK.tool]


static func load_q(mass: int, capacity: int) -> int:
	@warning_ignore("integer_division")
	return (mass * 1000 + capacity - 1) / capacity


static func burden(mass: int, capacity: int) -> int:
	return 8 if mass > capacity else (4 if mass * 4 > capacity * 3 else 0)


static func _use(cost: Dictionary, action: Array) -> void:
	var id: String = action[0]
	if id == "A08" and action[1] == "key":
		cost.key = 1
	elif id == "A14" and action[1] == "vertical":
		cost.rope += 1
	elif id == "A13":
		cost["ledger"] = true
	elif id == "A11" and cost.get("safe", false):
		return
	elif id in Cards.ROWS:
		var row: Array = Cards.ROWS[id]
		if row[6] in EMPTY:
			cost[row[6]] += row[7]
		if id == "A11":
			cost["safe"] = true


## Odrzuć wyzwalacze niemożliwe dla typu karty. Nie odczytuj stanu NPC.
static func _possible(action: Array, trigger: String, cost: Dictionary) -> bool:
	match trigger:
		"TIMEOUT":
			return action == ["A01", "limit"]
		"SHIFT_END":
			return action[0] == "A06"
		"KEY":
			return action == ["A08", "key"]
		"GATE_CLOSED":
			return action[0] == "A14"
		"CARD_FAILED":
			if action[0] == "A11":
				return not cost.has("safe")
			return action[0] in ["A03", "A06", "A07", "A09"] or action in [["A08", "pick"], ["A14", "vertical"]]
	return true


## Maksima po drogach, w tym koszt pierwszej próby przed reakcją. Reguły
## tego samego kroku są alternatywami. Wyjście kończy tylko własną gałąź.
static func requirements(plan: Dictionary) -> Dictionary:
	var need := EMPTY.duplicate()
	var paths := [EMPTY.duplicate()]
	var pickups := []
	var rules: Array = plan.get("backup", Backup.DEFAULT).rules
	for i in plan.steps.size():
		var action: Array = plan.steps[i]
		var following := []
		for before: Dictionary in paths:
			var begin := following.size()
			var after := before.duplicate()
			_use(after, action)
			following.append(after)
			var triggers := {}
			for rule: Dictionary in rules:
				if rule.step != i or rule["when"] in triggers:
					continue
				triggers[rule["when"]] = true
				if rule.action == Backup.EXIT or not _possible(action, rule["when"], before):
					continue
				var blocked: bool = rule["when"] in ["RESOURCE", "KEY", "GATE_CLOSED", "NO_ROUTE", "SHIFT_END"]
				var branch: Dictionary = (before if blocked else after).duplicate()
				if action[0] == "A11" and rule["when"] == "CARD_FAILED":
					branch.erase("safe")
				if rule.action[0] == "retry":
					for attempt in range(1, rule.action[1]):
						branch.erase("safe")
						_use(branch, action)
				else:
					_use(branch, rule.action)
				following.append(branch)
			if not before.has("ledger"):
				for j in range(begin, following.size()):
					var cost: Dictionary = following[j]
					if cost.has("ledger") and cost not in pickups:
						pickups.append(cost)
		paths = following
		for cost: Dictionary in paths:
			for id: String in need:
				need[id] = maxi(need[id], cost[id])
	return {"need": need, "pickups": pickups}


static func suggest(plan: Dictionary, wallet: int) -> Dictionary:
	var bag: Dictionary = requirements(plan).need
	for id: String in Items.STOCK:
		bag[id] = mini(bag[id], Items.STOCK[id])
	if bag.tool > 0:
		bag.tool = Items.STOCK.tool
	bag.gold = mini(wallet, bag.gold)
	return bag


## Rodzaj wymaganego przedmiotu ustala etap. Nadmiar innego go nie zastępuje.
static func missing(packed: Dictionary, required: Dictionary) -> String:
	for id: String in required:
		if id != "gold" and packed.get(id, 0) < required[id]:
			return id
	return ""


static func assess(plan: Dictionary, wallet: int) -> Dictionary:
	var req := requirements(plan)
	var bag: Dictionary = plan.bag
	var mass := 0
	var slots := 0
	var absent := missing(bag, req.need)
	var error := "" if absent == "" else "BAG_NEED_" + absent.to_upper()
	for id: String in Items.STOCK:
		if bag[id] > 0:
			slots += 1
			mass += Items.MASS[id] * (1 if id == "tool" else bag[id])
	var peak := mass
	var max_slots := slots
	for cost: Dictionary in req.pickups:
		var weight := mass + Items.LEDGER
		var places := slots + 1
		for id: String in Items.CONSUMED:
			weight -= cost[id] * Items.MASS[id]
			if bag[id] > 0 and cost[id] == bag[id]:
				places -= 1
		peak = maxi(peak, weight)
		max_slots = maxi(max_slots, places)
	if error == "":
		if max_slots > Items.SLOTS:
			error = "BAG_SLOTS"
		elif peak > Items.CAPACITY:
			error = "HEAVY"
		elif bag.gold > wallet or bag.gold < req.need.gold:
			error = "BAG_GOLD"
	@warning_ignore("integer_division")
	var suggested: int = (req.need.gold * 6 + 4) / 5
	return {"need": req.need, "error": error, "mass": mass, "peak": peak, "slots": slots,
		"max_slots": max_slots, "extra": burden(peak, Items.CAPACITY), "suggested": suggested}


static func equip(rules: Dictionary, plan: Dictionary) -> bool:
	if not plan.has("bag"):
		return true
	if not rules.has("patrol") or not valid(plan.bag) or not plan.get("steps") is Array \
			or not Backup.valid(plan.get("backup", Backup.DEFAULT), plan.steps):
		return false
	var schema := Backup.Schema.new()
	schema.cards = true
	schema.check_draft(plan.entry, plan.start_min, plan.steps)
	if not schema.errors.is_empty():
		return false
	var wallet: int = rules.gold
	var state := assess(plan, wallet)
	if state.error != "":
		return false
	var result: Dictionary = plan.bag.duplicate()
	result.merge({"mass": state.mass, "peak": state.mass, "slot": Items.SLOTS - state.slots,
		"capacity": Items.CAPACITY, "purse": plan.bag.gold, "outside": wallet - plan.bag.gold})
	rules["packed"] = result
	return true


static func consume(kit_state: Dictionary, resource: String, amount: int) -> void:
	if resource in Items.CONSUMED:
		kit_state.mass -= Items.MASS[resource] * amount
		if kit_state[resource] == 0:
			kit_state.slot += 1


static func settle(result: Dictionary) -> void:
	if not result.get("kit", {}).has("purse"):
		return
	var bag: Dictionary = result.kit
	bag.refund = bag.gold
	bag.spent = bag.purse - bag.gold
	bag.gold += bag.outside
	bag.erase("outside")
