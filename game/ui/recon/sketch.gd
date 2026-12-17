extends Control

const BODY := preload("res://assets/fonts/body.tres")
const TITLE := preload("res://assets/fonts/alegreya/Alegreya.ttf")
const INK := Color("402d22")
const MARK := Color("883727")
const PAPER := Color("dec08a")
var rows: Array
var highlight := ""
var picks := []
var route := []


func _draw() -> void:
	draw_rect(Rect2(4, 8, 562, 450), Color("0d0e0fc0"))
	draw_rect(Rect2(0, 0, 562, 450), PAPER)
	for i in 2000:
		var x := posmod(i * 193 + i * i, 560)
		var y := posmod(i * 47 + x * 17, 449)
		draw_line(Vector2(x, y), Vector2(mini(561, x + 3 + i % 23), y), Color("512d1810"))
	for offset in [10, 14]:
		draw_rect(Rect2(offset, offset, 562 - offset * 2, 450 - offset * 2), Color("805c37"), false, 1)
	for x in [22, 540]:
		for y in [22, 428]:
			draw_circle(Vector2(x, y), 5, INK)
	draw_string(TITLE, Vector2(30, 54), tr("REC_MAP_TITLE"), HORIZONTAL_ALIGNMENT_CENTER, 502, 32, INK)
	draw_line(Vector2(50, 72), Vector2(512, 72), INK, 2)
	for y in rows.size():
		for x in rows[y].length():
			var cell := Rect2(36 + x * 70, 99 + y * 66, 70, 66)
			var value: String = rows[y][x]
			if value == "#":
				draw_rect(cell, Color("6c5034"))
				for k in range(0, 66, 6):
					draw_line(cell.position + Vector2(k, 0), cell.position + Vector2(0, k), INK, 2)
					draw_line(cell.end - Vector2(k, 0), cell.end - Vector2(0, k), INK, 2)
			elif value == "?":
				draw_rect(cell, Color("a78252"))
				draw_string(TITLE, cell.position + Vector2(0, 45), "?", HORIZONTAL_ALIGNMENT_CENTER, 70, 34, INK)
			else:
				draw_rect(cell, Color("f6dcab"))
			draw_rect(cell, INK, false, 2)
	for item in [["west", 0, 1, "I"], ["bell", 2, 1, "A"], ["book", 5, 1, "B"],
			["south", 1, 2, "C"], ["east", 6, 1, "›"]]:
		var pos := Vector2(71 + item[1] * 70, 132 + item[2] * 66)
		var tint := MARK if item[0] == "book" else INK
		if item[0] == highlight or item[0] in picks:
			draw_circle(pos, 27, MARK, false, 4)
		draw_circle(pos, 19, tint)
		draw_string(BODY, pos + Vector2(-19, 8), item[3], HORIZONTAL_ALIGNMENT_CENTER, 38, 22, PAPER)
	draw_string(BODY, Vector2(28, 338), tr("REC_LEGEND"), HORIZONTAL_ALIGNMENT_CENTER, 506, 19, INK)
	draw_line(Vector2(48, 360), Vector2(514, 360), INK, 2)
	if not route.is_empty():
		_timeline()
		return
	draw_string(TITLE, Vector2(25, 407), tr("REC_GOAL"), HORIZONTAL_ALIGNMENT_CENTER, 512, 27, MARK)


func _timeline() -> void:
	draw_rect(Rect2(41, 379, 480, 17), Color("9d8159"))
	for stop: Dictionary in route:
		var x: float = 41.0 + stop.start / 1.5
		draw_rect(Rect2(x - 20, 379, 20, 17), INK)
		draw_rect(Rect2(x, 379, (stop.end - stop.start) / 1.5, 17), MARK)
	draw_rect(Rect2(41 + route.back().end / 1.5, 379, 20, 17), INK)
	draw_string(BODY, Vector2(40, 423), tr("REC_AXIS"), HORIZONTAL_ALIGNMENT_CENTER, 482, 18, INK)
