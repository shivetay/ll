extends Control

const View = preload("res://sim/recon/knowledge_view.gd")
const GOLD := Color("efbb73")
const INK := Color("0c1115")
const STONE := [Color("405056"), Color("34464a"), Color("3c494d"), Color("354043")]

const BODY := preload("res://assets/fonts/body.tres")
const LIGHT := [Color.WHITE, Color("889ada"), Color("a0d4da")]

var weather := 0
var side_width := 0.0
var _tile := _stone_tile()
var view: View
var trial: Array
var selected: int


func set_weather(mode: int) -> void:
	weather = mode
	queue_redraw()


static func _stone_tile() -> Texture2D:
	var tile := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	tile.fill(Color.WHITE)
	tile.fill_rect(Rect2i(0, 0, 16, 1), Color("171d20"))
	tile.fill_rect(Rect2i(0, 1, 16, 1), Color("eeeeee"))
	tile.fill_rect(Rect2i(0, 2, 1, 14), Color("596263"))
	tile.fill_rect(Rect2i(1, 3, 14, 12), Color("c2c5c6"))
	for chip in [Vector2i(4, 5), Vector2i(5, 5), Vector2i(12, 12), Vector2i(9, 8)]:
		tile.set_pixelv(chip, Color("99999a"))
	return ImageTexture.create_from_image(tile)


static func center(cell: Array) -> Vector2:
	return Vector2(130 + cell[0] * 170, 135 if cell[1] == 0 else 104 + cell[1] * 112)


func _draw() -> void:
	var bounds := Rect2(-side_width, 0, 1280 + 2 * side_width, 720)
	draw_rect(bounds, INK)
	var extra := ceili(side_width / 64) * 64
	for y in range(0, 720, 16):
		for x in range((-32 if y % 32 else 0) - extra, 1280 + extra, 64):
			var color := Color("39291f")
			var brick := Rect2(x, y, 62, 14).intersection(bounds)
			if y >= 108 and y < 384:
				color = [Color("263239"), Color("111d30"), Color("19353a")][weather]
			draw_rect(brick, color.lightened(posmod(x + y, 5) * 0.009))
	for y in [106, 382, 606]:
		draw_rect(Rect2(bounds.position.x, y, bounds.size.x, 4), Color("b58042"))
	for y in view.rows.size():
		for x in view.rows[y].length():
			var p := center([x, y])
			match view.rows[y][x]:
				".":
					_floor(p, x, y)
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
			draw_line(a, b, INK, 12)
			draw_dashed_line(a, b, tint, 6, 12)
			var dir := a.direction_to(b)
			var tip := (a + b) / 2 + dir * 7
			for side in [-1, 1]:
				draw_line(tip, tip - dir * 11 + dir.orthogonal() * side * 9, tint, 5)
	for x in [45, 1235]:
		_torch(Vector2(x, 216))


func _floor(p: Vector2, x: int, y: int) -> void:
	var start := p - Vector2(85, 56)
	draw_rect(Rect2(start, Vector2(170, 112)), INK)
	for j in 3:
		for i in 5:
			var corner := start + Vector2(i * 34, j * 37)
			var shade: Color = STONE[(x * 3 + i + y + j * 2) % 4]
			draw_texture_rect(_tile, Rect2(corner, Vector2(32, 32)), false, shade.lightened(0.12) * LIGHT[weather])
			if weather == 2 and (x + y + i + j) % 3 == 0:
				draw_rect(Rect2(corner + Vector2(8, 24), Vector2(14, 2)), Color("7ea3a7"))
	for side in [-1, 1]:
		if y + side >= 0 and y + side < view.rows.size() and view.rows[y + side][x] == ".":
			continue
		for i in 5:
			var brick := start + Vector2(i * 34, 0 if side == -1 else 98)
			draw_rect(Rect2(brick, Vector2(32, 14)), Color("627272"))
			draw_rect(Rect2(brick, Vector2(32, 4)), Color("a7b6ac"))
			draw_rect(Rect2(brick + Vector2(0, 10), Vector2(32, 4)), Color("263239"))


func _torch(p: Vector2) -> void:
	for radius in [54, 38, 25]:
		draw_circle(p, radius, Color(1, 0.52, 0.06, 0.12))
	draw_rect(Rect2(p + Vector2(-5, 6), Vector2(10, 34)), Color("67381f"))
	draw_rect(Rect2(p + Vector2(-13, 6), Vector2(26, 8)), INK)
	for i in 4:
		draw_rect(Rect2(p + Vector2(-12 + i * 3, -9 - i * 6), Vector2(24 - 6 * i, 15 + i * 6)), Color("ff8c18"))
	draw_rect(Rect2(p + Vector2(-5, -12), Vector2(10, 18)), Color("fff3a1"))
