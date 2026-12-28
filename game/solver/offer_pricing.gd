@tool
extends RefCounted

const Settlement = preload("res://meta/settlement.gd")
const Catalog = preload("res://data/maps/offer_rates.gd")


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
