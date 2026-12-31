@tool
extends RefCounted

## Odczyt podpisanej umowy nie zależy od aktualnego katalogu map.
const Item = preload("res://sim/maps/contract_item.gd")
const Rates = preload("res://data/offer_rates.gd")
const World = preload("res://sim/maps/world.gd")
const Clock = preload("res://sim/time/world_time.gd")
const FORMAT := 1
const MAX_GENERATION := 9007199254740991


## Zwiad i jedna wizyta muszą zakończyć się przed świtem dnia 10 000.
static func fits_calendar(minute: int) -> bool:
	return minute < 9999*Clock.DAY - (720+Clock.DAY)


static func active(s: Dictionary) -> bool:
	return s.get("board",{}) is Dictionary and s.get("board",{}).has("active")


static func _number(value: Variant) -> bool:
	return value is String and value.is_valid_int() and str(value.to_int()) == value \
		and value.to_int() >= 0 and value.to_int() <= MAX_GENERATION


static func _hash(value: Variant) -> bool:
	return value is String and value.length() == 64 and value.is_valid_hex_number()


static func _card(c: Variant, index: int, generation: int) -> bool:
	if not c is Dictionary or c.get("slot") != index or not _number(c.get("generation")) \
			or c.generation.to_int() > generation or not c.get("family") is String or not c.get("role") is String \
			or c.family.is_empty() or not c.get("variant") is String or not c.get("method") is String \
			or c.get("storm") not in [0,3,4,5] or (c.role == "storm") != (c.storm > 0) \
			or not c.get("k") is int or c.k not in range(1,31) or not c.get("attempt") is int \
			or c.attempt not in range(8) or not _hash(c.get("signature")) or not _hash(c.get("quest_seed")) \
			or not c.get("price") is Dictionary or c.price.get("kind") not in ["theft","recovery","valuables"] or c.price.get("k") != c.k \
			or not c.price.get("reward") is Array or c.price.reward.size() != 3 or not c.price.get("protected") is bool:
		return false
	return c.price.reward.all(func(n: Variant) -> bool: return n is int and n > 0)


## Sprawdzamy skład ostatniej publikacji, niezależnie od późniejszych zmian profilu.
static func valid_roles(b: Dictionary) -> bool:
	var cards: Array = b.cards
	var count := cards.size()
	if count not in range(3,7) or (count == 6 and not b.office) or (count == 4 and b.office):
		return false
	var allowed := [["easy","storm"],["standard","rank_cap"],["alternative"],["challenge"],
		["office_bonus" if count == 5 and b.office else "guild_bonus"],["office_bonus"]]
	var seen := {}
	for i in count:
		if not cards[i] is Dictionary or not is_same(cards[i].get("slot"),i) or cards[i].get("role") not in allowed[i]:
			return false
		seen[cards[i].role] = true
	var hidden: Variant = b.get("hidden",[])
	if not hidden is Array or hidden.size() > 6-count:
		return false
	for card: Variant in hidden:
		if not card is Dictionary or not card.get("slot") is int or seen.has(card.get("role")):
			return false
		match card.get("role"):
			"challenge":
				if card.get("slot") != 3:
					return false
			"guild_bonus":
				if card.get("slot") != 4:
					return false
			"office_bonus":
				if not b.office or card.get("slot") not in [4,5]:
					return false
			_:
				return false
		seen[card.role] = true
	return true


static func player_seed(owner: String) -> int:
	return owner.sha256_text().left(8).hex_to_int()


static func valid(s: Dictionary, owner: String, legacy := false) -> bool:
	if not s.has("board"):
		return true
	var b: Variant = s.board
	if not b is Dictionary or b.get("format") != FORMAT or b.get("owner") != owner or not s.has("hero") \
			or not b.get("version") is String or b.version.is_empty() or not _hash(b.get("catalog")) or not _number(b.get("generation")) \
			or not b.get("seed") is int or b.seed < 0 or not b.get("office") is bool \
			or not b.get("duration") is int or b.duration <= 0 or not b.get("minute") is int \
			or b.minute < 0 or b.minute >= 9999*1440 or b.minute > s.minute or not b.get("used") is int or b.used not in range(4) \
			or not b.get("accepted") is int or b.accepted < 0 or b.accepted != s.get("billing",{}).get("accepted_random",0) \
			or not b.get("closed") is Dictionary or not b.get("history") is Array or b.history.size() not in range(1,11) \
			or not b.get("cards") is Array or b.cards.size() not in range(3,7):
		return false
	if b.version.begins_with("player-") and b.seed != player_seed(owner):
		return false
	if not valid_roles(b):
		return false
	if b.has("replacements"):
		if not b.replacements is Array or b.replacements.size() != 6:
			return false
		for count: Variant in b.replacements:
			if not count is int or count < 0 or count > 2147483647:
				return false
	if b.has("office_origin") and (not b.office or not b.office_origin is int or b.office_origin not in [4,5]):
		return false
	for key: Variant in b.closed:
		if not key is String or key.is_empty() or not is_same(b.closed[key],true):
			return false
	var generation: int = b.generation.to_int()
	for card: Dictionary in b.get("hidden",[]):
		if not _card(card,card.slot,generation) or card.price.get("minutes") != b.duration \
				or card.price.protected != (b.accepted-int(b.has("active")) < 3):
			return false
		if card.price.kind != "theft" and not (card.price.kind == "valuables" and card.role == "challenge" and b.version.begins_with("player-")):
			return false
	var previous := -1
	for row: Variant in b.history:
		if not row is Dictionary or not _number(row.get("generation")) or not row.get("minute") is int \
				or row.minute < 0 or row.minute > b.minute or not row.get("paid") is int or row.paid < 0 \
				or not row.get("automatic") is bool or not row.get("layouts") is Array or row.layouts.size() not in range(3,7) \
				or (previous >= 0 and row.generation.to_int() != previous+1):
			return false
		for signature: Variant in row.layouts:
			if not _hash(signature):
				return false
		previous = row.generation.to_int()
	var last: Dictionary = b.history.back()
	if previous != generation or last.layouts.size() != b.cards.size() or last.minute != b.minute:
		return false
	var families := {}
	for i in b.cards.size():
		var c: Variant = b.cards[i]
		if not _card(c,i,generation) or last.layouts[i] != c.signature or families.has(c.family):
			return false
		var accepted_before: int = b.accepted-int(b.has("active"))
		if c.price.kind == "valuables" and (i != 3 or not b.version.begins_with("player-")):
			return false
		if c.price.kind == "recovery" and (i != 2 or not b.version.begins_with("player-")):
			return false
		if c.price.protected != (accepted_before < 3) or c.price.get("minutes") != b.duration:
			return false
		families[c.family] = true
	if b.version.begins_with("player-") and not legacy:
		for c: Dictionary in b.cards+b.get("hidden",[]):
			if not Item.KINDS.has(c.family) or c.get("item") != Item.for_card(c,b.seed):
				return false
	if not b.has("active"):
		return true
	var a: Variant = b.active
	if not a is Dictionary or s.get("contract",{}).get("status") == "active" or not is_same(s.get("trained"),true) \
			or not a.get("slot") is int or a.slot not in range(b.cards.size()) or not a.get("id") is String \
			or not a.id.begins_with(owner+"/") or b.closed.has(a.id) or b.accepted < 1 \
			or not a.get("start") is int or a.start < b.minute or a.start > s.minute or a.get("deadline") != a.start+b.duration \
			or not a.get("entry") is int or a.entry < a.start or a.entry > a.deadline \
			or a.get("stage") != b.cards[a.slot].price.kind or a.get("protected") != (b.accepted <= 3) \
			or not a.get("world") is String or a.world.is_empty() or a.get("digest") != a.world.sha256_text():
		return false
	var card: Dictionary = b.cards[a.slot]
	if a.get("offer") != card or card.price.protected != a.protected:
		return false
	if not b.version.begins_with("player-"):
		return true
	if not is_same(card.price.get("skulls"),Rates.risk(card.k)) or not s.get("billing",{}).get("entries") is Dictionary or s.billing.entries.has(a.id) \
			or a.entry != a.start+720 or a.entry+Clock.DAY > a.deadline or not fits_calendar(a.start):
		return false
	var w: Variant = Marshalls.base64_to_variant(a.world,false)
	if not w is Dictionary or not w.get("map") is Dictionary or not w.get("day") is int or w.day != a.entry/Clock.DAY+1:
		return false
	var map: Dictionary = w.map
	if map.get("signature") != card.signature or map.get("family") != card.family \
			or map.get("k") != card.k or map.get("attempt") != card.attempt \
			or not map.get("version") is String or map.get("seed") != World.Maps.seed_for_version(
				card.quest_seed,map.version,card.variant,card.family,card.k,card.attempt):
		return false
	var expected := World.populate(map,w.day)
	if expected.is_empty():
		return false
	expected.facts = [World.gate_at(expected,a.entry)]
	if w != expected:
		return false
	return legacy or (a.get("prize") is Dictionary and not a.prize.is_empty() and a.prize == Item.place(w,card.item))


## Starszy zapis mógł przyjąć nieprawidłową liczbę czaszek w obu kopiach.
## Odtwarzamy tylko pole wyliczalne z K. Rozbieżne kopie odrzuci walidator.
static func repair_risk(s: Dictionary) -> void:
	if not active(s) or not s.board.get("version") is String or not s.board.version.begins_with("player-"):
		return
	var b: Dictionary = s.board
	var a: Variant = b.active
	if not a is Dictionary or not a.get("slot") is int or not b.get("cards") is Array \
			or a.slot not in range(b.cards.size()) or not a.get("offer") is Dictionary or a.offer != b.cards[a.slot] \
			or not a.offer.get("price") is Dictionary or not a.offer.get("k") is int or a.offer.k not in range(1,31):
		return
	var risk := Rates.risk(a.offer.k)
	a.offer.price.skulls = risk
	b.cards[a.slot].price.skulls = risk
