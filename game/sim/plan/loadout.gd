extends RefCounted

const Actions = preload("actions.gd")
const View = preload("res://sim/recon/knowledge_view.gd")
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


static func _mass(bag: Dictionary) -> int:
	var total := 0
	for id: String in Items.STOCK:
		var count: int = bag.get(id, 0)
		total += Items.MASS[id] * (int(count > 0) if id == "tool" else count)
	return total


## Wyceniaj przed rezerwacją. Dostępność zapasu sprawdzamy dopiero po zebraniu
## wymagań, aby pusta sakiewka nie przesłoniła końca warty.
static func _state(view: View, plan: Dictionary, cost: Dictionary, elapsed: Dictionary) -> Actions:
	var state := Actions.new(view, plan.entry, plan.start_min)
	state.tick = elapsed.get("tick", 0)
	state.position = elapsed.get("position", plan.entry)
	state.effects = elapsed.get("effects", {}).duplicate(true)
	state.kit.gold = 2147483647
	state.kit.mass = _mass(plan.get("bag", {}))
	for id: String in Items.CONSUMED:
		state.kit.mass -= cost[id] * Items.MASS[id]
	state.kit.mass = maxi(0, state.kit.mass) + (Items.LEDGER if cost.has("ledger") else 0)
	return state


## Wycena przejścia dotyczy jednej drogi. Zachowaj koszt przerwanej karty,
## ale po granicy odwrotu nie przenoś efektu ani kolejnych wymagań.
static func _advance(path: Dictionary, action: Array, view: View, plan: Dictionary, failed := false) -> Dictionary:
	var cost: Dictionary = path.cost.duplicate()
	var next := {"cost": cost, "outcome": "", "chance": -1}
	if view == null:
		_use(cost, action)
	else:
		var state := _state(view, plan, cost, path)
		var q := state.quote(action)
		if q.error != "":
			## Pokaż przekroczenie udźwigu również wtedy, gdy sama karta
			## odrzuciła podniesienie księgi przed wykonaniem.
			if q.error == "HEAVY" and action[0] == "A13":
				_use(cost, action)
			next.outcome = q.error
			return next
		var cutoff: int = view.window[1] - Backup.RETURN_MARGIN
		next.chance = q.chance
		if not q.skip and (action[0] != "A13" or q.end_s <= cutoff):
			_use(cost, action)
		if q.end_s >= cutoff:
			next.outcome = "B_FORCED"
			return next
		state.begin(q)
		if failed:
			q.roll = q.chance
		var outcome := state.finish(q)
		next.outcome = "" if failed else outcome
		next.merge({"tick": state.tick, "position": state.position, "effects": state.effects})
	if failed and action[0] == "A11":
		cost.erase("safe")
	return next


## Maksima po drogach. Reguły tego samego kroku są alternatywami.
## Bez migawki można policzyć statyczny koszt samych kart.
static func requirements(plan: Dictionary, view: View = null) -> Dictionary:
	var need := EMPTY.duplicate()
	var paths := [{"cost": EMPTY.duplicate()}]
	var pickups := []
	var rules: Array = plan.get("backup", Backup.DEFAULT).rules
	for i in plan.steps.size():
		var action: Array = plan.steps[i]
		var following := []
		for before: Dictionary in paths:
			var after := _advance(before, action, view, plan)
			var options := [after]
			var triggers := {}
			for rule: Dictionary in rules:
				var reason: String = rule["when"]
				if rule.step != i or reason in triggers:
					continue
				triggers[reason] = true
				if rule.action == Backup.EXIT or not _possible(action, reason, before.cost):
					continue
				if after.outcome != "" and reason != after.outcome:
					continue
				if view != null and reason in ["SHIFT_END", "TIMEOUT"] and reason != after.outcome:
					continue
				if reason == "CARD_FAILED" and after.chance == 0:
					continue
				var blocked := reason in ["RESOURCE", "KEY", "GATE_CLOSED", "NO_ROUTE", "SHIFT_END"]
				var branch: Dictionary = before if blocked else after
				if reason == "CARD_FAILED":
					branch = _advance(before, action, view, plan, true)
				if rule.action[0] == "retry":
					for attempt in range(1, rule.action[1]):
						if branch.outcome != "":
							break
						branch = _advance(branch, action, view, plan, attempt < rule.action[1] - 1)
				else:
					branch = _advance(branch, rule.action, view, plan)
				options.append(branch)
			for option: Dictionary in options:
				if not before.cost.has("ledger") and option.cost.has("ledger"):
					pickups.append(option.cost)
				for id: String in need:
					need[id] = maxi(need[id], option.cost[id])
				if option.outcome == "":
					following.append(option)
		paths = following
		if paths.is_empty():
			break
	return {"need": need, "pickups": pickups}


static func suggest(plan: Dictionary, wallet: int, view: View = null) -> Dictionary:
	var minimal := plan.duplicate()
	minimal.erase("bag")
	var bag: Dictionary = requirements(minimal, view).need
	## Kolejne konieczne stosy mogą uruchomić test obciążenia A09 lub A14.
	if view != null:
		for i in plan.get("backup", Backup.DEFAULT).rules.size() + 1:
			minimal.bag = bag
			var updated: Dictionary = requirements(minimal, view).need
			if updated == bag:
				break
			bag = updated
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


static func assess(plan: Dictionary, wallet: int, view: View = null) -> Dictionary:
	var req := requirements(plan, view)
	var bag: Dictionary = plan.bag
	var mass := _mass(bag)
	var slots := 0
	var absent := missing(bag, req.need)
	var error := "" if absent == "" else "BAG_NEED_" + absent.to_upper()
	for id: String in Items.STOCK:
		if bag[id] > 0:
			slots += 1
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


static func equip(view: View, plan: Dictionary) -> bool:
	var rules := view.rules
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
	var state := assess(plan, wallet, view)
	if state.error != "":
		return false
	var result: Dictionary = plan.bag.duplicate()
	result.merge({"mass": state.mass, "peak": state.mass, "slot": Items.SLOTS - state.slots,
		"capacity": Items.CAPACITY, "purse": plan.bag.gold, "outside": wallet - plan.bag.gold})
	rules["packed"] = result
	return true


static func settle(result: Dictionary) -> void:
	if not result.get("kit", {}).has("purse"):
		return
	var bag: Dictionary = result.kit
	bag.refund = bag.gold
	bag.spent = bag.purse - bag.gold
	bag.gold += bag.outside
	bag.erase("outside")
