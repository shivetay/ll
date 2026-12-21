extends RefCounted

const Study = preload("study.gd")
const Data = preload("res://data/workshop.gd")
const COMMANDS := ["equip","sell","repair","supply","craft","train","sell_material"]
static var starts := {}


static func _tool(kind: String, cost := 0) -> Dictionary:
	return {"kind":kind, "hp":100, "cost":cost}


## Stare pakiety konwertujemy bez dopisywania nowej wyprawki.
static func stock(s: Dictionary) -> Dictionary:
	if s.has("goods"):
		return s.goods
	var tools := {}
	var count: int = s.hero.kit.get("picks", 0)
	for i in mini(count, Data.MAX_STOCK):
		tools[str(i+1)] = _tool("pick")
	return {"tools":tools, "serial":count, "selected":"", "materials":{"copper":[],"steel":[]},
		"settled":{}, "sessions":0, "credit":false, "form":{}, "session":{}}


static func valid(s: Dictionary) -> bool:
	if not s.has("goods"):
		return true
	var g: Variant = s.goods
	if not s.get("hero") is Dictionary or not s.hero.get("kit") is Dictionary or not g is Dictionary:
		return false
	for key: String in ["tools","materials","settled","form","session"]:
		if not g.get(key) is Dictionary:
			return false
	if not g.get("serial") is int or g.serial < 0 or not g.get("selected") is String \
			or (g.selected != "" and not g.tools.has(g.selected)) or not g.get("credit") is bool \
			or not g.get("sessions") is int or g.sessions not in range(Data.LIMIT + 1) \
			or g.tools.size() != s.hero.kit.get("picks",0) or g.tools.size() > Data.MAX_STOCK:
		return false
	for key: Variant in g.tools:
		var t: Variant = g.tools[key]
		if not key is String or str(key.to_int()) != key or key.to_int() < 1 or key.to_int() > g.serial \
				or not t is Dictionary or not t.get("kind") in Data.RECIPES or not t.get("hp") is int \
				or t.hp < 0 or t.hp > 100 or not t.get("cost") is int or t.cost < 0 or t.cost > 1000:
			return false
	if g.selected != "" and g.tools[g.selected].hp < 10:
		return false
	for key: String in Data.MATERIALS:
		var batches: Variant = g.materials.get(key)
		if not batches is Array or batches.size() > Data.MAX_STOCK:
			return false
		for price: Variant in batches:
			if not price is int or price < 1 or price > (Data.MATERIALS[key] * 156 + 99) / 100:
				return false
	for id: Variant in g.settled:
		if not id is String or g.settled[id] != true:
			return false
	for x: Dictionary in [g.form,g.session]:
		if not x.is_empty() and (not x.get("id") is String or x.id.is_empty() or x.get("card") not in Data.DRILLS):
			return false
	var a: Dictionary = g.session
	if a.is_empty():
		return true
	if not a.get("ms") is int or a.ms <= 0 or a.ms > Data.SESSION_MS or not a.get("xp") is int:
		return false
	if a.xp > 0 and g.settled.is_empty():
		return false
	## Starszy szkic LL-035 przechowuje tylko kwotę. Poziom nigdy nie maleje.
	if not a.has("start_level") and not a.has("reserved"):
		return a.xp >= 0 and a.xp <= 5 * s.profile.level and a.xp % 5 == 0
	if not a.get("masters",false) is bool or (a.get("masters",false) and not Study.has(s,6)):
		return false
	return a.get("start_level") is int and a.start_level >= 1 and a.start_level <= s.profile.level \
		and a.get("reserved") is bool and a.xp == (5 * a.start_level * (110 if a.get("masters",false) else 100) / 100 if a.reserved else 0)


static func left(session: Dictionary) -> int:
	if session.is_empty():
		return 0
	var now := Time.get_ticks_msec()
	if not starts.has(session.id):
		starts[session.id] = now
	return maxi(0, session.ms - maxi(0, now - starts[session.id]))


static func shop_discount(ranks: Array) -> int:
	return clampi(3 * ranks[1] + (10 if ranks[6] >= 1 else 0), 0, 20)


static func last_usable(g: Dictionary, id: String) -> bool:
	for other: String in g.tools:
		if other != id and g.tools[other].hp >= 10:
			return false
	return true


## Wycena i zapis korzystają z tych samych warunków.
@warning_ignore("integer_division")
static func quote(s: Dictionary, command: Array, locked := "", municipal := false) -> Dictionary:
	if command.size() != 2 or not command[1] is String or not s.has("hero"):
		return {}
	var g := stock(s)
	var id: String = command[1]
	var delta := 0
	var qty := 0
	match command[0]:
		"supply","sell_material":
			if id not in Data.MATERIALS:
				return {}
			qty = 1 if command[0] == "supply" else -1
			if g.materials[id].size() + qty < 0 or g.materials[id].size() + qty > Data.MAX_STOCK:
				return {}
			var price: int = Data.MATERIALS[id]
			delta = -((price * (100 - shop_discount(s.ranks)) + 99) / 100) if qty == 1 else price * 40 / 100
		"craft":
			if id not in Data.RECIPES or g.tools.size() >= Data.MAX_STOCK:
				return {}
			var recipe: Dictionary = Data.RECIPES[id]
			if g.materials[recipe.material].is_empty():
				return {}
			delta = -recipe.fee
		"equip":
			if id == g.selected or (id != "" and (not g.tools.has(id) or g.tools[id].hp < 10 or id == locked)):
				return {}
		"sell","repair":
			if id == locked or not g.tools.has(id):
				return {}
			var t: Dictionary = g.tools[id]
			var price: int = Data.RECIPES[t.kind].price
			if command[0] == "repair":
				if t.hp == 100:
					return {}
				var factor := 95 if not municipal and Study.has(s,2) else 100
				delta = -((price * (100 - t.hp) * factor + 49999) / 50000)
			else:
				if g.selected == id or last_usable(g, id):
					return {}
				delta = price * 30 * t.hp / 10000
				if t.cost > 0:
					delta = mini(delta, t.cost * 40 / 100)
				if delta <= 0:
					return {}
		"train":
			if id not in Data.DRILLS or not g.session.is_empty() or g.sessions >= Data.LIMIT:
				return {}
		_:
			return {}
	var after: int = s.profile.gold + delta
	return {"delta":delta, "after":after, "qty":qty} if after >= 0 and after <= 2147483647 else {}


static func apply(s: Dictionary, command: Array, locked: String, operation: String) -> bool:
	var q := quote(s, command, locked)
	if q.is_empty():
		return false
	var g := stock(s)
	var id: String = command[1]
	match command[0]:
		"supply","sell_material":
			if q.qty > 0:
				g.materials[id].append(-q.delta)
			else:
				g.materials[id].pop_front()
		"craft":
			var material: String = Data.RECIPES[id].material
			var paid: int = g.materials[material].pop_front()
			g.serial += 1
			g.tools[str(g.serial)] = _tool(id, paid - q.delta)
		"sell":
			g.tools.erase(id)
		"repair":
			g.tools[id].hp = 100
		"equip":
			g.selected = id
		"train":
			g.session = {"id":operation, "ms":Data.SESSION_MS, "card":id,
				"start_level":s.profile.level, "reserved":g.credit, "masters":Study.has(s,6),"xp":Study.training(s,g.credit)}
			g.credit = false
			g.sessions += 1
	s.goods = g
	s.hero.kit.picks = g.tools.size()
	s.profile.gold = q.after
	return true


static func freeze(s: Dictionary) -> Dictionary:
	var g := stock(s)
	var pick: String = g.selected
	var bonus := 0
	if pick != "":
		var item: Dictionary = g.tools[pick]
		bonus = Data.RECIPES[item.kind].bonus
		if item.hp <= 25:
			bonus = int(bonus / 2)
	return {"pick":pick, "bonus":bonus, "form":g.form.duplicate()}


static func valid_gear(x: Variant) -> bool:
	if not x is Dictionary or not x.get("pick") is String or not x.get("bonus") is int \
			or x.bonus not in [0,1,3] or not x.get("form") is Dictionary \
			or (x.pick == "" and x.bonus != 0) \
			or (x.pick != "" and (x.pick.to_int() < 1 or str(x.pick.to_int()) != x.pick)):
		return false
	return x.form.is_empty() or (x.form.get("id") is String and x.form.get("card") in Data.DRILLS)


static func settle(s: Dictionary, report: Dictionary, id: String) -> bool:
	var g := stock(s)
	if g.settled.has(id) or not report.player.has("gear"):
		return false
	var gear: Dictionary = report.player.gear
	if gear.pick != "" and g.tools.has(gear.pick):
		var tool: Dictionary = g.tools[gear.pick]
		tool.hp = maxi(0, tool.hp - Data.WEAR * clampi(2 - report.kit.tool, 0, 2))
		if tool.hp < 10 and g.selected == gear.pick:
			g.selected = ""
	if not gear.form.is_empty() and gear.form == g.form:
		g.form = {}
	## Każda wizyta M1 trwa dobę. Prawo do XP odnawia dopiero zamknięta umowa.
	g.sessions = 0
	if report.get("contract") in ["DONE","FAILED"]:
		g.credit = true
	g.settled[id] = true
	s.goods = g
	return true
