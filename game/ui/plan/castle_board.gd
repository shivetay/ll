extends Control

const View = preload("res://sim/recon/knowledge_view.gd")
const GOLD := Color("ffcf54")
const INK := Color("101321")
const STONE := [Color("465370"), Color("394866"), Color("43506a"), Color("35435b")]

var view: View
var trial: Array
var selected: int


static func center(cell: Array) -> Vector2:
	return Vector2(130 + cell[0] * 170, 135 if cell[1] == 0 else 104 + cell[1] * 112)


func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), INK)
	for y in range(0, 720, 16):
		for x in range(-32 if y % 32 else 0, 1280, 64):
			var color := Color("172137") if y >= 108 and y < 384 else Color("36212a")
			draw_rect(Rect2(x, y, 62, 14), color.lightened(posmod(x + y, 5) * 0.009))
	for y in [106, 382, 606]:
		draw_rect(Rect2(0, y, 1280, 4), Color("b58042"))
	for y in view.rows.size():
		for x in view.rows[y].length():
			var p := center([x, y])
			match view.rows[y][x]:
				".":
					_floor(p, x, y)
				"?":
					for i in range(-36, 40, 12):
						draw_line(p + Vector2(i - 20, 25), p + Vector2(i + 20, -25), Color("25324e"), 5)
					draw_string(ThemeDB.fallback_font, p + Vector2(-14, 14), "?", HORIZONTAL_ALIGNMENT_CENTER, 28, 36, Color("a4abc0"))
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
			draw_rect(Rect2(corner, Vector2(32, 35)), STONE[(x * 3 + i + y + j * 2) % 4])
			draw_rect(Rect2(corner, Vector2(32, 3)), Color("657593"))
	for side in [-1, 1]:
		if y + side >= 0 and y + side < view.rows.size() and view.rows[y + side][x] == ".":
			continue
		for i in 5:
			var brick := start + Vector2(i * 34, 0 if side == -1 else 98)
			draw_rect(Rect2(brick, Vector2(32, 14)), Color("8792ac"))
			draw_rect(Rect2(brick, Vector2(32, 4)), Color("c2d0df"))
			draw_rect(Rect2(brick + Vector2(0, 10), Vector2(32, 4)), Color("28314a"))


func _torch(p: Vector2) -> void:
	for radius in [54, 38, 25]:
		draw_circle(p, radius, Color(1, 0.52, 0.06, 0.12))
	draw_rect(Rect2(p + Vector2(-5, 6), Vector2(10, 34)), Color("67381f"))
	draw_rect(Rect2(p + Vector2(-13, 6), Vector2(26, 8)), INK)
	for i in 4:
		draw_rect(Rect2(p + Vector2(-12 + i * 3, -9 - i * 6), Vector2(24 - 6 * i, 15 + i * 6)), Color("ff8c18"))
	draw_rect(Rect2(p + Vector2(-5, -12), Vector2(10, 18)), Color("fff3a1"))
