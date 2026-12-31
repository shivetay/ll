extends RefCounted

const Contract = preload("contract.gd")
const Study = preload("study.gd")
const Library = preload("city_library.gd")
const Echo = preload("echoes.gd")
const Stock = preload("delivery.gd")
const City = preload("city.gd")
const Economy = preload("economy.gd")
const Profile = preload("res://core/profile.gd")
const Backup = preload("res://sim/plan/backup.gd")
const GUILD := [0,100,300,700,1500,3000]
const OFFER := [5,5,10,15,22,30]
const CAPS := {"noise":55, "bag":7, "capacity":10, "discount":20, "potions":2,
	"fatigue":50, "fence":80, "masters":3, "mythic":1}
const COST := [1,1,2,2,3,4]
const TOTAL := [0,1,2,4,6,9,13]
const CONTACT := ["Wiktor","Klucz","Miedzianek","Milena","Borys","Trybik","Tymon","Helena","Milena"]
const GIFT := ["boots","picks","gold","scarf","belt","parts","potions","notebook","gloves"]
const PRIZES := [[800,500,100],[900,550,100],[1200,450,80],[850,600,110],[750,600,100],
	[1000,700,120],[1100,500,150],[950,650,120],[850,600,110]]


static func threshold(level: int) -> int:
	var total := 0
	for k in range(1, level):
		var factor := 3 if k <= 5 else (4 if k <= 15 else 5)
		total += 100 if k == 1 else factor * (30 + 12 * k)
	return total


static func progress(s: Dictionary) -> Array:
	var level: int = s.profile.level
	var base := threshold(level)
	return [s.profile.xp + s.hero.offset - base, threshold(level + 1) - base if level < 30 else 0]


static func guild(old: int, reputation: int) -> int:
	while old > 0 and reputation < GUILD[old] * 85 / 100:
		old -= 1
	while old < 5 and reputation >= GUILD[old + 1]:
		old += 1
	return old


static func spent(s: Dictionary) -> int:
	var points := 0
	for grade: int in s.ranks:
		points += TOTAL[grade]
	return points


static func name_ok(value: String) -> bool:
	var rule := RegEx.new()
	rule.compile("^(?=.*\\p{L})[\\p{L} '’\\-]{2,20}$")
	return value == value.strip_edges() and rule.search(value) != null


static func is_legacy(s: Dictionary) -> bool:
	return s.identity != "technical" or s.profile != Profile.initial() or spent(s) > 0


static func create(s: Dictionary, raw: String, origin: int, look: int) -> bool:
	var title := raw.strip_edges()
	if s.has("hero") or not name_ok(title) or origin not in range(9) or look not in range(3):
		return false
	var p: Dictionary = s.profile
	var legacy: bool = is_legacy(s)
	var kit := {}
	var trust := {}
	if not legacy:
		p.gold = 90 if origin == 2 else 55
		kit = {"bag": 4, "worn_boots": 1, "picks": 3, "workshop": 1}
		if origin != 2:
			var gift: String = GIFT[origin]
			kit[gift] = kit.get(gift, 0) + (3 if origin == 1 else (2 if origin == 6 else 1))
		trust[CONTACT[origin]] = 5
	var rank := guild(0, p.reputation)
	var mastered := []
	for grade: int in s.ranks:
		mastered.append(grade == 6)
	## Dawne XP mogą być licznikiem bieżącego poziomu. Nie wypłacaj wstecz.
	var offset := 0
	if p.xp < threshold(p.level):
		offset = threshold(p.level)
		if p.level < 30:
			offset = mini(offset, threshold(p.level + 1) - 1 - p.xp)
	elif p.level < 30 and p.xp >= threshold(p.level + 1):
		offset = threshold(p.level + 1) - 1 - p.xp
	s.hero = {"name": title, "origin": origin, "look": look, "legacy": legacy,
		"guild": rank, "highest": rank, "mastered": mastered, "resets": 0, "offset": offset,
		"earned": p.skill_points + spent(s), "kit": kit, "trust": trust, "awards": {}}
	s.identity = "confirmed"
	return true


static func valid(s: Dictionary) -> bool:
	if not Contract.valid(s) or not Study.valid(s) or not Economy.valid(s) or not City.valid(s) or not Echo.valid(s) or not Stock.valid(s) or not Library.valid(s):
		return false
	if not s.has("hero"):
		return true
	var h: Variant = s.hero
	var p: Dictionary = s.profile
	if s.identity != "confirmed" or not h is Dictionary or not h.get("name") is String or not name_ok(h.name) \
			or not h.get("legacy") is bool or not h.get("kit") is Dictionary or not h.get("trust") is Dictionary \
			or not h.get("mastered") is Array or h.mastered.size() != 9 or not h.get("awards") is Dictionary:
		return false
	for key: String in ["origin","look","guild","highest","resets","offset","earned"]:
		if not h.get(key) is int:
			return false
	if h.origin not in range(9) or h.look not in range(3) or h.guild not in range(6) \
			or h.highest < h.guild or h.highest > 5 or guild(h.guild, p.reputation) != h.guild \
			or h.resets < 0 or p.level > 30 or h.earned > 40 or p.skill_points + spent(s) != h.earned:
		return false
	for value: Variant in h.kit.values():
		if not value is int or value < 0:
			return false
	for value: Variant in h.trust.values():
		if not value is int or value < -100 or value > 100:
			return false
	for key: Variant in h.awards:
		if not key is String or h.awards[key] != true:
			return false
	var pending: Variant = h.get("pending_ranks", 0)
	if not pending is int or pending < 0 or pending > h.highest or (not h.legacy and pending != 0):
		return false
	if not h.legacy and (h.offset != 0 or h.earned != p.level - 1 + int(p.level / 5) + h.highest):
		return false
	var bar := progress(s)
	if bar[0] < 0 or (bar[1] > 0 and bar[0] >= bar[1]):
		return false
	for i in 9:
		if not h.mastered[i] is bool or (s.ranks[i] == 6 and not h.mastered[i]):
			return false
	return true


static func reward(s: Dictionary, xp: int, reputation: int, gold := 0) -> void:
	var p: Dictionary = s.profile
	var h: Dictionary = s.hero
	p.xp = clampi(p.xp + maxi(0, xp), 0, 2147483647)
	p.gold = clampi(p.gold + gold, 0, 2147483647)
	p.reputation = clampi(p.reputation + reputation, 0, 2147483647)
	h.guild = guild(h.guild, p.reputation)
	var points := maxi(0, h.guild - h.highest)
	h.highest = maxi(h.highest, h.guild)
	## Dawne saldo PU nie dowodzi, za które rangi wypłacono już premię.
	if h.legacy and points > 0:
		h.pending_ranks = h.get("pending_ranks", 0) + points
		points = 0
	while p.level < 30 and p.xp + h.offset >= threshold(p.level + 1):
		p.level += 1
		points += 2 if p.level % 5 == 0 else 1
	points = mini(40 - h.earned, points)
	h.earned += points
	p.skill_points += points


static func buy(s: Dictionary, path: int, grade: int) -> bool:
	if path not in range(9) or grade not in range(1, 7) or s.ranks[path] + 1 != grade \
			or s.profile.skill_points < COST[grade - 1] or (grade == 6 and not s.hero.mastered[path]):
		return false
	s.profile.skill_points -= COST[grade - 1]
	s.ranks[path] = grade
	return true


## Każdy katalog zadań jest zapisany chronologicznie. Widok miesza pozycje kart.
static func correct_order(plan: Array) -> bool:
	return plan == [0,1,2,3]


static func trial(s: Dictionary, path: int, plan: Array) -> bool:
	if path not in range(9) or s.ranks[path] != 5 or s.hero.mastered[path] or not correct_order(plan):
		return false
	s.hero.mastered[path] = true
	var prize: Array = PRIZES[path]
	reward(s, prize[1], prize[2], prize[0])
	return true


static func price(s: Dictionary) -> int:
	return 0 if s.hero.resets == 0 else 50 * s.profile.level


static func reset(s: Dictionary) -> bool:
	if spent(s) == 0 or s.profile.gold < price(s):
		return false
	s.profile.gold -= price(s)
	s.hero.resets += 1
	s.profile.skill_points += spent(s)
	s.ranks.fill(0)
	return true


static func limits(ranks: Array) -> Dictionary:
	return Backup.limits(int(ranks[1] >= 3), int(ranks[5] >= 3) + int(ranks[5] >= 6))


static func frozen(s: Dictionary, owner_id: String) -> Dictionary:
	return {"id": owner_id, "level": s.profile.level, "origin": s.hero.origin, "ranks": s.ranks.duplicate()}


static func valid_frozen(value: Variant) -> bool:
	if value is Dictionary and value.has("storm"):
		if not value.storm is int or value.storm not in [3,4,5] or not value.has("billing"):
			return false
		if value.storm >= 4 and (not Economy.valid_gear(value.get("gear")) or value.gear.pick != "" or value.gear.bonus != 0):
			return false
	if value is Dictionary and value.has("billing"):
		var b: Variant = value.billing
		if not b is Dictionary or b.get("version") not in [1,2] or not b.get("level") is int or b.level not in range(1,31) \
				or not b.get("scouted") is bool or not value.has("gear"):
			return false
		if b.version == 2:
			if not b.get("scout_minutes") is int or b.scout_minutes not in [0,720,1440] or b.scouted != (b.scout_minutes > 0):
				return false
		elif b.has("scout_minutes"):
			return false
	return value is Dictionary and (not value.has("gear") or Economy.valid_gear(value.gear)) \
		and value.get("vigilance",0) is int and value.get("vigilance",0) in range(101) \
		and value.get("id") is String and value.id.length() == 32 \
		and value.id.is_valid_hex_number() and value.get("level") is int and value.level in range(1,31) \
		and value.get("origin") is int and value.origin in range(9) \
		and value.get("ranks") is Array and value.ranks.size() == 9 \
		and value.ranks.all(func(i: Variant) -> bool: return i is int and i in range(7))


static func rules(value: Dictionary) -> Dictionary:
	var result := limits(value.ranks)
	result.hero = stats({"hero": value, "profile": {"heat": 0}, "ranks": value.ranks})
	if value.has("storm"):
		result.storm = true
		result.training_kit = value.storm >= 4
	if value.has("gear"):
		var gear: Dictionary = value.gear
		result.hero["gear"] = gear.duplicate(true)
		if not gear.form.is_empty():
			var card: String = gear.form.card
			result.hero.tests[card] = result.hero.tests.get(card, 0) + 3
		for card: String in ["A08","A11"]:
			result.hero.tests[card] += 3 if result.get("training_kit",false) else gear.bonus
		result.hero.lock = result.hero.tests.A08
	return result


static func chance(percent: int) -> int:
	return clampi(percent, 5, 95)


static func capacity_bonus(s: Dictionary) -> int:
	return (5 if s.hero.origin == 4 else 0) + (20 if s.ranks[2] >= 1 else 0)


static func stats(s: Dictionary, extra_noise := 0, gear := {}) -> Dictionary:
	var origin: int = s.hero.origin
	var noise: int = extra_noise + gear.get("noise", 0) + (5 if origin == 0 else 0) + (15 if s.ranks[0] >= 1 else 0)
	var tests := {"A08": (3 if origin == 1 else 0) + (5 if s.ranks[7] >= 1 else 0),
		"A06": 3 if origin == 2 else 0, "A11": 3 if origin == 5 else 0,
		"A09": 3 if origin == 8 else 0, "A14": 3 if origin == 8 else 0}
	var result := {"tests": tests, "precise": s.ranks[7] >= 5, "strong": s.ranks[2] >= 5,
		"mechanic": s.ranks[3] >= 2, "slots": limits(s.ranks).slots, "noise": noise, "excess": maxi(0, noise - CAPS.noise),
		"capacity": 10, "bag": 4, "heat": clampi(s.profile.heat, 0, 100),
		"capacity_bonus": capacity_bonus(s),
		"discount": Economy.shop_discount(s.ranks),
		"potions": 2 if s.ranks[4] >= 5 else 1,
		"potion": (5 if origin == 6 else 0) + (25 if s.ranks[4] >= 2 else 0),
		"lock": tests.A08}
	for key: String in CAPS:
		var addition: int = 0 if key == "noise" else gear.get(key, 0)
		result[key] = clampi(result.get(key, 0) + addition, 0, CAPS[key])
	return result
