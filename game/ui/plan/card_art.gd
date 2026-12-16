extends RefCounted

## Komendy prototypu niezależne od katalogu akcji.
const COMMANDS := preload("res://assets/art/m1/commands.png")
const ICONS := {"move": 0, "use": 1}


static func texture(verb: String) -> AtlasTexture:
	var icon := AtlasTexture.new()
	icon.atlas = COMMANDS
	icon.region = Rect2(ICONS[verb] * 48, 0, 48, 48)
	return icon
