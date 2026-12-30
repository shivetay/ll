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


## Sprawdzamy wycenę zamrożoną przy publikacji, bez użycia dzisiejszego salda ani rangi.
static func valid_contract(card: Dictionary) -> bool:
	var p: Dictionary = card.price
	var storm: bool = card.storm > 0
	if not p.get("low") is bool or not p.get("cap_bonus") is bool or not p.get("wallet") is int \
			or p.wallet < 0 or p.wallet > 2147483647 or not p.get("limited") is Dictionary:
		return false
	if p.get("kind") not in ["theft","recovery"]:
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
