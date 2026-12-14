extends RefCounted

## Minimalny profil lokalny. Sława PvP należy wyłącznie do serwera.
static func initial() -> Dictionary:
	return {
		"level": 1, "xp": 0, "gold": 0, "gems": 0,
		"skill_points": 0, "reputation": 0, "heat": 0,
	}


static func validated(data: Variant) -> Dictionary:
	if not data is Dictionary:
		return {}
	var fields := initial()
	if data.size() != fields.size():
		return {}
	for key in fields:
		var value: Variant = data.get(key)
		if not (value is int or value is float):
			return {}
		if value < 0 or value > 2147483647 or int(value) != value:
			return {}
		fields[key] = int(value)
	return fields if fields.level >= 1 else {}
