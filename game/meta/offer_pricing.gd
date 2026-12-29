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
	var progress := 50 if low and not bonus else 100
	var money: int = (40+25*k)*rates[1]*Catalog.GOLD[modifier]*(60 if low else 100)
	var xp: int = (30+12*k)*rates[2]*progress
	var reputation: int = (6+2*k)*rates[3]*(125 if bonus else progress)
	var skulls := 1
	for threshold in [6,11,16,23]:
		if k >= threshold:
			skulls += 1
	return {"kind":kind,"k":k,"skulls":skulls,"modifier":modifier,"low":low,"cap_bonus":bonus,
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


static func theft(state: Dictionary, k: int, tier: int, duration: int, protected: bool) -> Dictionary:
	var storm: bool = tier >= 3
	var wallet: int = state.profile.gold
	var price := quote("theft",k,state.profile.level,state.hero.guild,"storm" if storm else "normal")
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
