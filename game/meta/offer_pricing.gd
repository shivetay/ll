@tool
extends RefCounted

const Settlement = preload("res://meta/settlement.gd")
const Catalog = preload("res://data/offer_rates.gd")


## Dwie sakiewki, przed premiami za przebieg wizyty. Dobór terminu należy do generatora.
static func quote(kind: String, k: int, level: int, guild: int, modifier := "normal") -> Dictionary:
	if not Catalog.RATES.has(kind) or not Catalog.GOLD.has(modifier) or level < 1 or level > 30:
		return {}
	var rates: Array = Catalog.RATES[kind]
	if guild < rates[0] or guild >= Settlement.Player.OFFER.size():
		return {}
	var cap: int = Settlement.Player.OFFER[guild]
	if k < 1 or k > cap or (kind == "grand_heist" and k < 16):
		return {}
	if modifier in ["urgent","rush"] and k < 6:
		return {}
	if modifier == "urgent" and (guild < 3 or kind in ["event","grand_heist"]):
		return {}
	if modifier == "storm" and (k != Settlement.help_level(level,guild) or kind not in ["theft","recovery","recon"]):
		return {}
	var low := k <= level-4
	var bonus := level > cap and k == cap
	return _rates(kind,k,modifier,low,bonus)


static func _rates(kind: String, k: int, modifier: String, low: bool, bonus: bool) -> Dictionary:
	var rates: Array = Catalog.RATES[kind]
	var progress := 50 if low and not bonus else 100
	var money: int = (40+25*k)*rates[1]*Catalog.GOLD[modifier]*(60 if low else 100)
	var xp: int = (30+12*k)*rates[2]*progress
	var reputation: int = (6+2*k)*rates[3]*(125 if bonus else progress)
	return {"kind":kind,"k":k,"skulls":Catalog.risk(k),"modifier":modifier,"low":low,"cap_bonus":bonus,
		"reward":[(money+500000)/1000000,(xp+5000)/10000,(reputation+5000)/10000]}


static func roles(p: Dictionary, cap: int, storm: int, heat: int, office: bool) -> Array:
	var roles := ["storm" if storm else "easy","rank_cap" if p.level > cap else "standard","alternative"]
	if heat < 75:
		roles.append("challenge")
		if p.guild >= 4:
			roles.append("guild_bonus")
		if office:
			roles.append("office_bonus")
	return roles


static func refresh_cost(level: int, trust: int, used: int) -> int:
	return 0 if trust == 100 and used == 0 else 20*level


static func contract(state: Dictionary, k: int, tier: int, duration: int, protected: bool, kind: String) -> Dictionary:
	var storm: bool = tier >= 3
	var wallet: int = state.profile.gold
	var price := quote(kind,k,state.profile.level,state.hero.guild,"storm" if storm else "normal")
	if not price.get("reward") is Array or price.reward.size() != 3:
		return {}
	price.wallet = wallet
	price.minutes = duration
	price.protected = protected
	price.caught = Settlement.penalty("caught",k,wallet,protected)
	price.abandoned = Settlement.penalty("waived" if storm else "abandoned",k,wallet,protected)
	# Stan z chwili wyceny, przed upływem czasu i innymi operacjami na profilu.
	var reputation: int = state.profile.reputation
	price.limited = {"loss":mini(price.caught.loss,reputation),
		"heat":mini(price.caught.heat,100-state.profile.heat),
		"abandon":mini(price.abandoned.loss,reputation)}
	return price


## Karty widoczne w jednej publikacji muszą wynikać z tego samego poziomu i rangi.
static func _matches(cards: Array, level: int, guild: int) -> bool:
	if level not in range(1,31) or guild not in range(Settlement.Player.OFFER.size()):
		return false
	var cap: int = Settlement.Player.OFFER[guild]
	var k := mini(level,cap)
	if cards[1].role != ("rank_cap" if level > cap else "standard") or cards[1].k != k or cards[2].k != k:
		return false
	var easy := Settlement.help_level(level,guild) if cards[0].storm else clampi(level-2,1,cap)
	if cards[0].k != easy:
		return false
	for card: Dictionary in cards:
		var price: Dictionary = card.price
		var expected := quote(price.kind,card.k,level,guild,"storm" if card.storm else "normal")
		if expected.is_empty() or price.get("low") != expected.low or price.get("cap_bonus") != expected.cap_bonus:
			return false
	return true


## Starsze tablice nie zapisywały parametrów. Szukamy jednej możliwej wyceny
## dla całej publikacji. Poziom postaci nie maleje, ranga mogła się zmienić.
static func valid_publication(s: Dictionary) -> bool:
	var b: Dictionary = s.board
	if b.has("pricing"):
		var basis: Variant = b.pricing
		return basis is Dictionary and basis.get("level") is int and basis.get("guild") is int \
			and basis.level <= s.profile.level and _matches(b.cards,basis.level,basis.guild)
	var rank: Dictionary = b.cards[1]
	var start: int = rank.k+int(rank.role == "rank_cap")
	for level in range(start,mini(30,s.profile.level)+1):
		for guild in Settlement.Player.OFFER.size():
			if _matches(b.cards,level,guild):
				return true
	return false


## Sprawdzamy wycenę zamrożoną przy publikacji, bez użycia dzisiejszego salda ani rangi.
static func valid_contract(card: Dictionary) -> bool:
	var p: Dictionary = card.price
	var storm: bool = card.storm > 0
	if not p.get("low") is bool or not p.get("cap_bonus") is bool or not p.get("wallet") is int \
			or p.wallet < 0 or p.wallet > 2147483647 or not p.get("limited") is Dictionary:
		return false
	if p.get("kind") not in ["theft","recovery","valuables"]:
		return false
	if p.cap_bonus and (card.k not in Settlement.Player.OFFER or card.k == 30):
		return false
	var base := _rates(p.kind,card.k,"storm" if storm else "normal",p.low,p.cap_bonus)
	for key: String in base:
		if p.get(key) != base[key]:
			return false
	var caught := Settlement.penalty("caught",card.k,p.wallet,p.protected)
	var quit := Settlement.penalty("waived" if storm else "abandoned",card.k,p.wallet,p.protected)
	if p.get("caught") != caught or p.get("abandoned") != quit:
		return false
	var limits := {"loss":caught.loss,"heat":caught.heat,"abandon":quit.loss}
	for key: String in limits:
		if not p.limited.get(key) is int or p.limited[key] < 0 or p.limited[key] > limits[key]:
			return false
	return true
