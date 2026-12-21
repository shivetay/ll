extends RefCounted

const Data = preload("res://data/study_catalogue.gd")


static func stock(s: Dictionary) -> Dictionary:
	return s.get("study",{"version":Data.VERSION,"level":0,"remaining":0,
		"books":{},"notes":[],"research":[],"scripts":[],"recipes":[]})


static func access(s: Dictionary) -> int:
	var level := 1
	for i in range(2,6):
		var gate: Array = Data.THRESHOLDS[i]
		if s.profile.level >= gate[0] and s.profile.reputation >= gate[1]:
			level = i
	return level


static func has(s: Dictionary, id: int) -> bool:
	return id in stock(s).research


static func discount(s: Dictionary, maps: bool) -> int:
	var level: int = stock(s).level
	return (10 if level >= 4 else (5 if level >= 2 else 0)) + (10 if maps and has(s,3) else 0)


static func training(s: Dictionary, reserved: bool) -> int:
	return s.profile.level * 5 * (110 if has(s,6) else 100) / 100 if reserved else 0


static func loot(s: Dictionary, appraisal: int, rate_q: int) -> int:
	return appraisal * mini(80000,rate_q * (102 if has(s,0) else 100)) / 100000


static func persuade(s: Dictionary, chance: int) -> int:
	return clampi(chance + (2 if has(s,4) else 0),5,95)


## Ogród przekaże liczbę własnych odbiorów gatunku od badania.
static func harvest_bonus(s: Dictionary, count: int) -> int:
	return 1 if has(s,1) and count > 0 and count % 3 == 0 else 0


static func archive_types(s: Dictionary) -> Array:
	return ["archive.deposit"] if has(s,7) else []


static func valid(s: Dictionary) -> bool:
	if not s.has("study"):
		return true
	var x: Variant = s.study
	if not s.has("hero") or not x is Dictionary or not is_same(x.get("version"),Data.VERSION) \
			or not x.get("level") is int or x.level not in range(6) or not x.get("books") is Dictionary \
			or not x.get("remaining") is int or x.remaining < 0 or x.remaining > (Data.STEPS[x.level+1] if x.level < 5 else 0):
		return false
	for key: Variant in x.books:
		if not key is String or key not in ["0","1","2","3","4","5","6","7"] or not x.books[key] is int \
				or x.books[key] < 0 or x.books[key] > s.minute:
			return false
	for group in ["notes","research","scripts","recipes"]:
		if not x.get(group) is Array:
			return false
		for id: Variant in x[group]:
			if x[group].count(id) != 1:
				return false
			if group == "recipes":
				if id not in Data.RECIPES or 5 not in x.research or Data.RECIPES.find(id) not in x.scripts:
					return false
			elif not id is int or id not in range(8):
				return false
			elif group == "scripts":
				if id >= 4 or x.level < (5 if id == 3 else 1):
					return false
			elif not x.books.has(str(id)):
				return false
			elif group == "research" and (id not in x.notes or x.level < Data.LEVELS[id] or (id >= 4 and id-4 not in x.research)):
				return false
	return true


## Jedna wycena dla ekranu i transakcji. ID w katalogu są indeksowane od zera.
static func cost(s: Dictionary, op: String, id: int, sign := -1) -> int:
	if not is_same(s.get("trained"),true) or not s.has("hero") or id not in range(8) or (op != "solve" and sign != -1):
		return -1
	var x := stock(s)
	match op:
		"buy":
			if not x.books.has(str(id)):
				return Data.BOOKS[id]
		"read":
			if x.books.has(str(id)) and id not in x.notes:
				return 0
		"build":
			if id == x.level+1 and x.remaining == 0 and access(s) >= maxi(2,id):
				return Data.BUILD[id]
		"research":
			if id in x.notes and id not in x.research and x.level >= Data.LEVELS[id] and (id < 4 or id-4 in x.research):
				return Data.RESEARCH[id]
		"solve","translate":
			if id < 4 and x.level >= (5 if id == 3 else 1) and id not in x.scripts:
				if op == "translate":
					return Data.TRANSLATE[id]
				if sign == Data.SIGNS[id]:
					return 0
		"copy":
			if id < 2 and 5 in x.research and id in x.scripts and Data.RECIPES[id] not in x.recipes:
				return 0
	return -1


static func apply(s: Dictionary, op: String, id: int, sign := -1) -> bool:
	var price := cost(s,op,id,sign)
	if price < 0 or s.profile.gold < price:
		return false
	var x := stock(s)
	match op:
		"buy": x.books[str(id)] = s.minute
		"read": x.notes.append(id)
		"research": x.research.append(id)
		"solve","translate": x.scripts.append(id)
		"copy": x.recipes.append(Data.RECIPES[id])
		"build":
			x.remaining = Data.STEPS[id]
			if x.remaining == 0:
				x.level = id
	s.profile.gold -= price
	s.study = x
	return true


## Wywołanie po deduplikacji raportu w rozliczeniu profilu.
static func advance(s: Dictionary, contract: String) -> void:
	if not s.has("study") or s.study.remaining == 0 or contract not in ["DONE","FAILED"]:
		return
	s.study.remaining -= 1
	if s.study.remaining == 0:
		s.study.level += 1
