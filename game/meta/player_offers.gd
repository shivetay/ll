extends RefCounted

const Item = preload("res://sim/maps/contract_item.gd")
const Rng = preload("res://core/rng.gd")
const Price = preload("offer_pricing.gd")
const Catalog = preload("res://data/player_offers.gd")
const Gear = preload("economy.gd")
const Settlement = Price.Settlement
const DURATION := 2880


static func _roll(seed: int, generation: String, role: String, purpose: String) -> int:
	var digest := JSON.stringify([seed,generation,role,purpose]).sha256_text()
	return Rng.new(digest.left(15).hex_to_int(),digest.substr(15,15).hex_to_int()).next_u32()


static func _level(role: String, level: int, guild: int, cap: int, roll: int) -> int:
	match role:
		"storm": return Settlement.help_level(level,guild)
		"easy": level -= 2
		"challenge": level += 2+roll%2
		"guild_bonus","office_bonus": level += roll%3
	return clampi(level,1,cap)


static func _layout(card: Dictionary) -> Array:
	for row: Array in Catalog.ROWS.get(card.k,{}).get(card.family,[]):
		if row[0] == card.quest_seed and row[1] == card.attempt and row[2] == card.signature and row[5] == card.variant:
			return row
	return []


static func _choose(k: int, used: Dictionary, role: String, seed: int, generation: String, previous: Dictionary, recent: Array) -> Dictionary:
	var pool: Array = Catalog.ROWS[k].keys()
	pool.sort()
	for id: String in used:
		pool.erase(id)
	if pool.is_empty():
		return {}
	if role in ["easy","storm"] and pool.size() > 1:
		pool.erase("market")
	if pool.size() > 1 and role != "alternative":
		pool.erase(previous.get("family",""))
	var family: String = pool[_roll(seed,generation,role,"family")%pool.size()]
	# Na startowej tablicy zachowujemy otwarty targ. Później może go wylosować też wyzwanie.
	if role == "alternative" and k == 1 and "market" in pool:
		family = "market"
	var options: Array = Catalog.ROWS[k][family]
	var index := _roll(seed,generation,role,"layout")%options.size()
	var other := (index+1)%options.size()
	if options[index][2] == previous.get("signature") or (options[index][2] in recent and options[other][2] not in recent):
		index = other
	var row: Array = options[index]
	return {"family":family,"generation":generation,"k":k,"role":role,
		"quest_seed":row[0],"attempt":row[1],"signature":row[2],"variant":row[5]}


## Zachowane karty rezerwują rodziny przed doborem nowych. Numer generacji
## karty wyznacza jej własny K również po odpłatnym odświeżeniu.
static func compose(s: Dictionary, seed: int, generation: String, manual: bool, keep: int, automatic := false) -> Array:
	var b: Dictionary = s.get("board",{})
	var old := {}
	var recent := []
	for publication: Dictionary in b.get("history",[]):
		recent.append_array(publication.layouts)
	recent = recent.slice(maxi(0,recent.size()-10))
	for card: Dictionary in b.get("cards",[]) + b.get("hidden",[]):
		if _layout(card).is_empty():
			return []
		old[card.role] = card
	var level: int = s.profile.level
	var guild: int = s.hero.guild
	var cap: int = Settlement.Player.OFFER[guild]
	var losses: int = s.get("billing",{}).get("losses",0)
	var storm := mini(5,losses) if losses >= 3 else 0
	var roles := Price.roles({"level":level,"guild":guild},cap,storm,s.profile.heat,s.get("office_ii",false))
	var stock := Gear.stock(s)
	var equipped: bool = stock.selected != "" and stock.tools[stock.selected].hp >= 10
	var protected := Settlement.protected_offer(true,s.get("billing",{}).get("accepted_random",0))
	var cards := []
	var used := {}
	for i in roles.size():
		var role: String = roles[i]
		var prior: Dictionary = old.get(role,{})
		var retain := not automatic and not prior.is_empty() and (not manual or role == "storm" or i == keep)
		var origin: String = prior.generation if retain else generation
		var k := _level(role,level,guild,cap,_roll(seed,origin,role,"level"))
		if retain and prior.k == k and not used.has(prior.family):
			used[prior.family] = true
			cards.append(prior.duplicate(true))
		else:
			if i == keep:
				return []
			cards.append({})
	for i in roles.size():
		var role: String = roles[i]
		var card: Dictionary = cards[i]
		if card.is_empty():
			var k := _level(role,level,guild,cap,_roll(seed,generation,role,"level"))
			card = _choose(k,used,role,seed,generation,old.get(role,{}),recent)
			if card.is_empty():
				return []
			cards[i] = card
			used[card.family] = true
		## Zachowana karta, także z poprzedniej wersji, utrzymuje swój cel.
		var kind: String = card.get("price",{}).get("kind",{"alternative":"recovery","challenge":"valuables"}.get(role,"theft"))
		card.slot = i
		card.storm = storm if role == "storm" else 0
		var row := _layout(card)
		card.method = "force" if row[4] and equipped and role in ["alternative","challenge"] else row[3]
		card.price = Price.contract(s,card.k,card.storm,DURATION,protected,kind)
		if card.price.is_empty():
			return []
		card.item = Item.for_card(card,seed)
		if card.item.is_empty():
			return []
	return cards
