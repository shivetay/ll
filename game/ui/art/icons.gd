extends RefCounted

const SHEET := preload("res://assets/art/m1/icons.png")
var _icons := {}


func _init() -> void:
	## A15–A40 mają zarezerwowane miejsca. U01 zaczyna szósty rząd.
	for prefix in ["A", "U"]:
		for n in range(1, 15 if prefix == "A" else 25):
			var cell := n - 1 + (40 if prefix == "U" else 0)
			var icon := AtlasTexture.new()
			icon.atlas = SHEET
			icon.region = Rect2((cell % 8) * 32, (cell / 8) * 32, 32, 32)
			_icons["%s%02d" % [prefix, n]] = icon


func get_icon(id: String) -> AtlasTexture:
	return _icons.get(id)
