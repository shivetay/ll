extends RefCounted

const City = preload("city.gd")
const RNG = preload("res://sim/event_rng.gd")
const Data = City.Data


static func valid(s: Dictionary) -> bool:
	if not s.has("delivery"):
		return true
	var d: Variant = s.delivery
	if not d is Dictionary or not s.has("hero") or not d.get("cycle") is int or d.cycle < 0 \
			or d.cycle != City.stock(s).closed / 3 or not d.get("items") is Array or d.items.size() > 2 \
			or not d.get("batch") is Array or d.batch.size() != 2 or d.batch[0] == d.batch[1] \
			or not d.get("held") is String or not d.get("until") is int or not d.get("guarantee") is int:
		return false
	for item: Variant in d.batch:
		if item not in Data.POOL:
			return false
	for item: Variant in d.items:
		if item not in d.batch or item == d.held or d.items.count(item) != 1:
			return false
	return d.guarantee >= -3 and d.guarantee <= City.stock(s).closed and ( \
		(d.held == "" and d.until == 0) or (d.held in Data.POOL and d.until > d.cycle and d.until <= d.cycle+2))


## Losowanie wyłącznie przy pierwszej dostawie lub zmianie cyklu.
static func sync(s: Dictionary, owner: String) -> void:
	if not City.allowed(s):
		return
	var cycle: int = City.stock(s).closed / 3
	var d: Dictionary = s.get("delivery",{"batch":[],"held":"","until":0,"guarantee":-3})
	if d.get("cycle",-1) == cycle:
		return
	if cycle >= d.until:
		d.held = ""
		d.until = 0
	var pool := Data.POOL.keys()
	pool.sort()
	var available := pool.filter(func(item: String) -> bool: return item != d.held and Data.POOL[item] <= s.hero.guild)
	var batch := []
	for i in 2:
		var candidates := available.duplicate()
		if i == 0:
			var highest := 0
			for item: String in available:
				highest = maxi(highest,Data.POOL[item])
			candidates = available.filter(func(item: String) -> bool: return Data.POOL[item] == highest)
		var fresh := candidates.filter(func(item: String) -> bool: return item not in d.batch)
		if not fresh.is_empty():
			candidates = fresh
		var rng := RNG.open(owner.sha256_text().left(16),[1,"generator","Szczur","delivery%d" % i,cycle])
		var pick: String = candidates[rng.next_u32() % candidates.size()]
		available.erase(pick)
		batch.append(pick)
	d.cycle = cycle
	d.batch = batch
	d.items = batch.duplicate()
	s.delivery = d


static func quote(s: Dictionary, action: String, item: String) -> Dictionary:
	if not City.allowed(s) or not s.has("delivery") or item not in Data.POOL:
		return {}
	if action != "cancel" and not City.present("Szczur",s.minute):
		return {}
	var d: Dictionary = s.delivery
	if action in ["claim","cancel"]:
		if item != d.held or d.cycle >= d.until:
			return {}
		if action == "cancel":
			return {"delta":0,"after":s.profile.gold}
	elif action not in ["buy","hold"] or item not in d.items:
		return {}
	if s.hero.guild < Data.POOL[item] or not City.eligible(s,item,"Szczur"):
		return {}
	if action != "hold":
		return City.offer(s,item,"Szczur")
	if d.held != "":
		return {}
	var price := City.price(s,"Szczur",Data.PRICES[item])
	var free: bool = s.hero.trust.get("Miedzianek",0) >= 60 and City.present("Miedzianek",s.minute) \
		and City.stock(s).closed - d.guarantee >= 3
	var fee := 0 if free else (price+9)/10
	if fee > s.profile.gold:
		return {}
	return {"delta":-fee,"after":s.profile.gold-fee,"price":price,"until":(d.cycle+2)*3}


static func apply(s: Dictionary, action: String, item: String) -> bool:
	var q := quote(s,action,item)
	if q.is_empty():
		return false
	var d: Dictionary = s.delivery
	if action in ["claim","buy"] and not City.apply(s,item,"Szczur"):
		return false
	if action in ["claim","cancel"]:
		d.held = ""
		d.until = 0
	else:
		d.items.erase(item)
		if action == "hold":
			d.held = item
			d.until = d.cycle+2
			s.profile.gold = q.after
			if q.delta == 0:
				d.guarantee = City.stock(s).closed
	return true
