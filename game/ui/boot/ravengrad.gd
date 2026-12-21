extends TextureRect

## Punkt na ilustracji 1860 × 846 i szerokość pola dotykowego w układzie 1280 × 720.
const LANDMARKS := {
	"hall":[Vector2(929,172),140],
	"shop":[Vector2(254,301),252],
	"alley":[Vector2(432,514),216],
	"private":[Vector2(211,728),222],
	"market":[Vector2(905,419),134],
	"inn":[Vector2(860,694),162],
	"masters":[Vector2(1636,204),216],
	"library":[Vector2(1674,501),184],
}


var private_locked := true


func _init() -> void:
	name = "Ravengrad"
	texture = preload("res://assets/art/m1/ravengrad.png")
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	position = Vector2(16,130)
	size = Vector2(1248,568)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _point(id: String) -> Vector2:
	var pixel: Vector2 = LANDMARKS[id][0]
	return (pixel * size / texture.get_size()).round()


func target(id: String) -> Rect2:
	var width: int = LANDMARKS[id][1]
	return Rect2(position + _point(id) - Vector2(width/2,84),Vector2(width,102))


func _draw() -> void:
	for id: String in LANDMARKS:
		var p := _point(id)
		var gold := Color("ffce72") if id != "private" or not private_locked else Color("ccc6b7")
		var shadow := Color("191412")
		draw_line(p-Vector2(0,40),p,shadow,7)
		draw_line(p-Vector2(0,40),p,gold,3)
		draw_circle(p,16,shadow)
		draw_circle(p,14,gold)
		draw_circle(p,11,shadow)
		draw_colored_polygon(PackedVector2Array([p+Vector2.UP*8,p+Vector2.RIGHT*6,
			p+Vector2.DOWN*8,p+Vector2.LEFT*6]),gold)
