extends RefCounted

const Contract = preload("contract.gd")

const Data = preload("res://data/ravengrad.gd")
const World = preload("res://sim/time/world_time.gd")
const Bag = preload("res://sim/plan/loadout.gd")
const Solo = preload("res://sim/time/solo_time.gd")
const Economy = preload("economy.gd")


static func stock(s: Dictionary) -> Dictionary:
	return s.get("city", {"meal":false, "closed":0, "market":0, "history":[], "trade":{}})


static func valid(s: Dictionary) -> bool:
	if not s.has("city"):
		return true
	var c: Variant = s.city
	if not c is Dictionary or not c.get("meal") is bool or not c.get("history") is Array \
			or c.history.size() > 20 or not c.get("trade") is Dictionary or not s.has("hero"):
		return false
	for key: String in ["closed","market"]:
		if not c.get(key) is int or c[key] < 0 or c[key] > World.MAX_MINUTE:
			return false
	for row: Variant in c.history:
		if not row is Array or row.size() != 3 or not row.all(func(n: Variant) -> bool: return n is int and n >= 0):
			return false
	for name: Variant in c.trade:
		var t: Variant = c.trade[name]
		if name not in Data.SHIFTS or not t is Array or t.size() != 2 or not t[0] is int \
				or t[0] < 1 or not t[1] is int or t[1] not in [1,2]:
			return false
	return true


static func market(s: Dictionary) -> bool:
	return stock(s).market == World.at(s.minute).day


static func present(name: String, minute: int) -> bool:
	var hours: Array = Data.SHIFTS[name]
	return World.fits_window(minute, 0, hours[0], hours[1])


static func discount(s: Dictionary, name: String) -> int:
	if not present(name, s.minute):
		return 0
	var trust: int = s.hero.trust.get(name,0)
	if trust < -39:
		return -20
	if trust < 0:
		return -10
	return [0,0,5,8,10,15][trust / 20]


static func price(s: Dictionary, name: String, base: int) -> int:
	var heat := mini(3, s.profile.heat / 25) * 10
	var rebate := mini(20, Economy.shop_discount(s.ranks) + discount(s,name))
	return (base * (100 + heat) * (100 - rebate) + 9999) / 10000


static func allowed(s: Dictionary) -> bool:
	return is_same(s.get("trained"),true) and s.has("hero") and not World.at(s.minute).is_empty()


static func eligible(s: Dictionary, op: String, name: String) -> bool:
	if op in Data.PERSONAL and (name == "" or not present(name,s.minute) or s.hero.trust.get(name,0) <= -70):
		return false
	return op not in ["potion","herbs"] or s.profile.reputation >= 100


static func offer(s: Dictionary, key: String, vendor := "") -> Dictionary:
	if not allowed(s):
		return {}
	var op := key.get_slice(":",0)
	var id := key.get_slice(":",1)
	var name: String = Data.CONTACTS.get(op,"") if vendor.is_empty() else vendor
	op = Data.MARKET.get(op,op)
	var personal := name != "" and present(name,s.minute)
	if not eligible(s,op,name):
		return {}
	var g := Economy.stock(s)
	var c := stock(s)
	var p: Dictionary = s.profile
	var solo := Solo.new(s.minute,s.fatigue,p.gold)
	solo.meal = c.meal
	var delta := 0
	match op:
		"wait":
			if key != "wait:" + str(id.to_int()) or id.to_int() not in Data.HOURS \
					or not solo.wait_until(id.to_int()) or solo.minute == s.minute:
				return {}
		"meal","room":
			if not solo.act(op):
				return {}
			delta = solo.gold - p.gold
		"bribe":
			if p.heat == 0:
				return {}
			delta = -30 * p.level
		"sell","repair":
			var q := Economy.quote(s,[op,id],"",true)
			if q.is_empty():
				return {}
			delta = q.delta if op == "sell" else -price(s,name,-q.delta)
		"pick","fine","potion","herbs","dye","copper","steel":
			if op in ["pick","fine"] and g.tools.size() >= Economy.Data.MAX_STOCK:
				return {}
			if op in ["steel","copper"] and g.materials[op].size() >= Economy.Data.MAX_STOCK:
				return {}
			if op in ["potion","herbs"] and s.hero.kit.get("potions" if op == "potion" else op,0) >= 40:
				return {}
			delta = -price(s,name,Data.PRICES[op])
		_:
			return {}
	if op not in ["wait","sell","repair"] and Data.MARKET.get(key,key) != op:
		return {}
	var after: int = p.gold + delta
	if after < 0 or after > 2147483647:
		return {}
	return {"delta":delta,"after":after,"until":solo.minute,"fatigue":solo.fatigue,
		"meal":solo.meal,"contact":name if personal else ""}


static func apply(s: Dictionary, key: String, vendor := "") -> bool:
	var q := offer(s,key,vendor)
	if q.is_empty():
		return false
	var op := key.get_slice(":",0)
	var id := key.get_slice(":",1)
	op = Data.MARKET.get(op,op)
	var c := stock(s)
	var g := Economy.stock(s)
	match op:
		"pick","fine":
			g.serial += 1
			g.tools[str(g.serial)] = Economy._tool(op,-q.delta)
			s.hero.kit.picks = g.tools.size()
		"copper","steel":
			g.materials[op].append(-q.delta)
		"sell":
			g.tools.erase(id)
			s.hero.kit.picks = g.tools.size()
		"repair":
			g.tools[id].hp = 100
		"dye":
			s.hero.look = (s.hero.look + 1) % 3
		"potion","herbs":
			var item := "potions" if op == "potion" else op
			s.hero.kit[item] = s.hero.kit.get(item,0) + 1
		"bribe":
			c.history.push_front([s.minute,s.profile.heat,-q.delta])
			c.history.resize(mini(20,c.history.size()))
			s.profile.heat = maxi(0,s.profile.heat - 20)
	if q.contact != "" and op != "bribe":
		var day: int = World.at(s.minute).day
		var prev: Array = c.trade.get(q.contact,[day,0])
		var count: int = prev[1] if prev[0] == day else 0
		var trust: int = s.hero.trust.get(q.contact,0)
		if count < 2 and trust < 40:
			s.hero.trust[q.contact] = trust + 1
			c.trade[q.contact] = [day,count + 1]
	s.goods = g
	s.city = c
	c.meal = q.meal
	s.minute = q.until
	Contract.expire(s)
	s.fatigue = q.fatigue
	s.profile.gold = q.after
	return true


## Wywoływane przy pierwszym rozliczeniu raportu w tym samym zapisie co sprzęt.
static func return_home(s: Dictionary, report: Dictionary) -> void:
	if not allowed(s):
		return
	var c := stock(s)
	var solo := Solo.new(s.minute,s.fatigue,s.profile.gold)
	solo.meal = c.meal
	var kit: Dictionary = report.get("kit",{})
	var load_q := Bag.load_q(kit.get("peak",0),maxi(1,kit.get("capacity",10)))
	if not solo.visit(1,report.get("active",0),load_q):
		return
	s.minute = solo.minute
	Contract.expire(s)
	s.fatigue = solo.fatigue
	finish_visit(s,report.get("contract") in ["DONE","FAILED"])


static func finish_visit(s: Dictionary, closed: bool) -> void:
	var c := stock(s)
	c.meal = false
	if closed:
		c.closed += 1
		if c.closed % 5 == 0:
			c.market = World.at(s.minute).day + 1
	s.city = c
