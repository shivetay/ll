@tool
extends RefCounted

const ROWS = preload("res://data/contract_items.gd").VALUABLES
const Kit = preload("res://data/loadout.gd")
const REQUIRED := 50
const MAX_MASS := 12 # 10 jednostek z maksymalną premią 25%, po zaokrągleniu w dół.


static func valid_capacity(value: Variant) -> bool:
	return value is int and value >= 0 and value <= MAX_MASS


static func room(capacity: int, method: String) -> int:
	# Przy podnoszeniu kosztowności klucz wciąż jest w torbie. Przynęta została zużyta.
	return capacity - (Kit.MASS.tool if method == "force" else (Kit.MASS.key if method == "key" else 0))


static func total(k: int, mask: int) -> Dictionary:
	if k not in range(1,31) or mask < 0 or mask >= (1 << ROWS.size()):
		return {}
	var value := 0
	var mass := 0
	for i in ROWS.size():
		if mask & (1 << i):
			if ROWS[i][3]:
				return {}
			value += ROWS[i][1]*k
			mass += ROWS[i][2]
	return {"k":k,"mask":mask,"mass":mass,"value":value}


static func fits(lot: Dictionary, capacity: int) -> bool:
	return not lot.is_empty() and lot.mass <= capacity and lot.value >= REQUIRED*lot.k


static func automatic(k: int, capacity: int) -> Dictionary:
	var best := {}
	for mask in range(1,1 << ROWS.size()):
		var lot := total(k,mask)
		if fits(lot,capacity) and (best.is_empty() or lot.mass < best.mass):
			best = lot
	return best


static func valid(lot: Variant, k: int) -> bool:
	if not lot is Dictionary or not lot.get("mask") is int:
		return false
	var expected := total(k,lot.mask)
	return fits(expected,MAX_MASS) and lot.get("mass") is int and lot.get("value") is int and lot.get("k") is int and lot == expected
