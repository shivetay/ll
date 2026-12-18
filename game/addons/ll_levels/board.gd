@tool
extends Control

signal picked(cell: Array)
var layer := {}
var area := Rect2()
var unit := 0.0
const STONE := Color("394551")
const GOLD := Color("ffc47a")
const PAPER := Color("f6ead2")
const ZONES := [Color("365454"), Color("494365"), Color("62453b"), Color("314c65")]


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT \
			and area.has_point(event.position) and unit > 0:
		var cell: Vector2 = (event.position - area.position) / unit
		picked.emit([floori(cell.x), floori(cell.y)])


func _text(box: Rect2, y: float, title: String, color: Color, points: int) -> void:
	draw_string(get_theme_default_font(), box.position + Vector2(2, y), title,
		HORIZONTAL_ALIGNMENT_CENTER, box.size.x - 4,
		clampi(roundi(points * get_theme_default_font_size() / 15.0), 1, maxi(1, int(unit * 0.17))), color)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("10181e"))
	area = Rect2()
	if layer.is_empty():
		return
	unit = floorf(minf((size.x - 20) / 7, (size.y - 20) / 3))
	if unit < 1:
		return
	area.size = Vector2(7, 3) * unit
	area.position = ((size - area.size) * 0.5).floor()
	for y in 3:
		for x in 7:
			var tile: String = layer.rows[y][x]
			var box := Rect2(area.position + Vector2(x, y) * unit, Vector2.ONE * unit).grow(-2)
			var color := STONE
			var zone := ""
			for i in layer.zones.size():
				if [x,y] in layer.zones[i].cells:
					color = ZONES[i % ZONES.size()]
					zone = layer.zones[i].id
			draw_rect(box, Color("202932") if tile == "#" else Color("11151a") if tile == "?" else color)
			if zone != "" and layer.get("show_zones", false):
				_text(box, unit * 0.2, zone, GOLD, 11)
			if tile != ".":
				_text(box, unit * 0.58, tile, Color("788792"), 19)
			if Vector2i(x,y) in layer.get("sight", []):
				draw_rect(box, Color("ffac4838"))
			if layer.get("selected") == [x,y]:
				draw_rect(box, GOLD, false, 2)
			for id: String in layer.points:
				if layer.points[id] != [x,y]:
					continue
				_text(box, unit * 0.44, id, PAPER, 14)
				var line := 0
				for obj: Dictionary in layer.objects:
					if obj.point == id:
						_text(box, unit * (0.68 + line * 0.16), obj.id, GOLD, 12)
						line += 1
			if layer.has("guard") and layer.guard.cell == Vector2i(x, y):
				var center := box.get_center()
				var tip := center + Vector2(layer.guard.face) * unit * 0.44
				draw_line(center, tip, Color("ef8169"), 4)
				draw_circle(tip, 4, GOLD)
				if not layer.get("show_zones", false):
					_text(box, unit * 0.21, layer.guard.id, GOLD, 12)
