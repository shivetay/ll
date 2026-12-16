extends GutTest

const Senses = preload("res://sim/ai/guard_senses.gd")


func test_cone_range_periphery_and_occlusion() -> void:
	var rows := []
	rows.resize(11)
	rows.fill("...........")
	var start := Vector2i(1, 1)
	assert_eq(Senses.sight(rows, start, Vector2i.RIGHT, Vector2i(9, 1)), "main")
	assert_eq(Senses.sight(rows, start, Vector2i.RIGHT, Vector2i(10, 1)), "")
	assert_eq(Senses.sight(rows, start, Vector2i.RIGHT, Vector2i(3, 3)), "main")
	assert_eq(Senses.sight(rows, start, Vector2i.RIGHT, Vector2i(2, 3)), "peripheral")
	assert_eq(Senses.sight(rows, start, Vector2i.RIGHT, Vector2i(2, 4)), "")
	assert_eq(Senses.sight(rows, start, Vector2i.RIGHT, Vector2i(0, 1)), "")
	assert_eq(Senses.sight([".#."], Vector2i.ZERO, Vector2i.RIGHT, Vector2i(2, 0)), "")


func test_hearing_threshold_background_and_walls() -> void:
	var start := Vector2i.ZERO
	assert_false(Senses.hears(["."], start, start, 250))
	assert_true(Senses.hears(["."], start, start, 251))
	assert_false(Senses.hears(["."], start, start, 300, 50))
	assert_true(Senses.hears(["..."], start, Vector2i(2, 0), 400))
	assert_false(Senses.hears([".#."], start, Vector2i(2, 0), 400))
	assert_true(Senses.hears([".#."], start, Vector2i(2, 0), 1000))
	assert_false(Senses.hears([".##."], start, Vector2i(3, 0), 1000))


func test_corners_and_loud_sound_around_a_wall() -> void:
	assert_eq(Senses.sight([".#", "#."], Vector2i.ZERO, Vector2i.RIGHT, Vector2i.ONE), "")
	var rows := [".#.", "..."]
	assert_false(Senses.hears(rows, Vector2i.ZERO, Vector2i(2, 0), 500))
	assert_true(Senses.hears(rows, Vector2i.ZERO, Vector2i(2, 0), 501))
