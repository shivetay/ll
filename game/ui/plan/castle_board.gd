extends Control

const View = preload("res://sim/recon/knowledge_view.gd")
const GOLD := Color("efbb73")
const INK := Color("0c1115")
const Layers = preload("res://ui/castle/stone_layers.gd")
const BODY := preload("res://assets/fonts/body.tres")
var layers := Layers.new()
var weather := 0
var side_width := 0.0
var view: View
var trial: Array
var selected: int
var comparing := false


func set_weather(mode: int) -> void:
	weather = mode
	layers.set_weather(mode)
	queue_redraw()


func _ready() -> void:
	layers.setup(view)
	layers.show_behind_parent = true
	add_child(layers)


static func center(cell: Array) -> Vector2:
	return Layers.center(cell)


func _draw() -> void:
	var bounds := Rect2(-side_width, 0, 1280 + 2 * side_width, 720)
	draw_rect(Rect2(bounds.position.x, 0, bounds.size.x, 112), INK)
	draw_rect(Rect2(bounds.position.x, 384, bounds.size.x, 336), INK)
	var extra := ceili(side_width / 64) * 64
	for y in range(0, 720, 16):
		for x in range((-32 if y % 32 else 0) - extra, 1280 + extra, 64):
			var color := Color("39291f")
			var brick := Rect2(x, y, 62, 14).intersection(bounds)
			if y >= 112 and y < 384:
				if brick.position.x < 640:
					brick = brick.intersection(Rect2(bounds.position.x, 112, side_width + 45, 272))
				else:
					brick = brick.intersection(Rect2(1235, 112, side_width + 45, 272))
				color = [Color("263239"), Color("111d30"), Color("19353a")][weather]
			draw_rect(brick, color.lightened(posmod(x + y, 5) * 0.009))
	for y in [106, 382, 606]:
		draw_rect(Rect2(bounds.position.x, y, bounds.size.x, 4), Color("b58042"))
	for y in view.rows.size():
		for x in view.rows[y].length():
			var p := center([x, y])
			match view.rows[y][x]:
				".":
					if weather == 2:
						for k in 5:
							var spot := p + Vector2(-72 + k * 31, posmod(k * 13 + x * 7, 32) - 16)
							draw_rect(Rect2(spot, Vector2(10, 2)), Color("7ea3a7"))
				"?":
					for i in range(-36, 40, 12):
						draw_line(p + Vector2(i - 20, 25), p + Vector2(i + 20, -25), Color("405056"), 5)
					draw_string(BODY, p + Vector2(-14, 14), "?", HORIZONTAL_ALIGNMENT_CENTER, 28, 36, Color("a4abc0"))
	for i in trial.size():
		var cells: Array = trial[i].cells
		for j in range(1, cells.size()):
			var a := center(cells[j - 1])
			var b := center(cells[j])
			var tint := Color.WHITE if selected == i else GOLD
			draw_line(a, b, INK, 16 if comparing else 12)
			draw_dashed_line(a, b, tint, 12 if comparing else 6, 14)
			var dir := a.direction_to(b)
			var tip := (a + b) / 2 + dir * 7
			for side in [-1, 1]:
				draw_line(tip, tip - dir * 11 + dir.orthogonal() * side * 9, tint, 5)
	for x in [45, 1235]:
		_torch(Vector2(x, 216))


func _torch(p: Vector2) -> void:
	for radius in [54, 38, 25]:
		draw_circle(p, radius, Color(1, 0.52, 0.06, 0.12))
	draw_rect(Rect2(p + Vector2(-5, 6), Vector2(10, 34)), Color("67381f"))
	draw_rect(Rect2(p + Vector2(-13, 6), Vector2(26, 8)), INK)
	for i in 4:
		draw_rect(Rect2(p + Vector2(-12 + i * 3, -9 - i * 6), Vector2(24 - 6 * i, 15 + i * 6)), Color("ff8c18"))
	draw_rect(Rect2(p + Vector2(-5, -12), Vector2(10, 18)), Color("fff3a1"))
