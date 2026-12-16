extends GutTest

const Solo = preload("res://sim/time/solo_time.gd")


func test_control_visit_and_meal() -> void:
	var state := Solo.new(960, 40, 10, 3)
	assert_true(state.act("scout"))
	assert_eq(state.fatigue, 46)
	assert_true(state.act("meal"))
	assert_false(state.act("meal"))
	assert_eq(state.gold, 0)
	assert_true(state.act("preview"))
	assert_true(state.meal)
	assert_true(state.visit(3, 1800, 800))
	assert_eq(state.minute, 3120)
	assert_eq(state.fatigue, 68)
	assert_false(state.meal)
	assert_eq(state.physical(10), [2, -30, 11])
	assert_true(state.act("nap"))
	assert_eq(state.fatigue, 43)
	assert_eq(state.physical(10), [1, 0, 10])


func test_effort_and_caps() -> void:
	for pair in [[750, 16], [751, 20], [1000, 20], [1001, 24]]:
		var state := Solo.new()
		assert_true(state.visit(1, 899, pair[0]))
		assert_eq(state.fatigue, pair[1])
	var full := Solo.new(960, 90)
	assert_true(full.visit(5, 7200, 1100, 700, 200))
	assert_eq(full.fatigue, 100)
	assert_true(full.visit(1, 0, 0))
	var reduced := Solo.new()
	assert_true(reduced.visit(1, 7200, 0, 400, 200))
	assert_eq(reduced.fatigue, 12)


func test_thresholds_strength_and_potion_expiry() -> void:
	for row in [[24, 0, 0, 40], [25, 1, 0, 40], [49, 1, 0, 40], [50, 2, -30, 42],
			[74, 2, -30, 42], [75, 3, -60, 44], [89, 3, -60, 44],
			[90, 4, -100, 46], [100, 4, -100, 46]]:
		assert_eq(Solo.new(960, row[0]).physical(40), row.slice(1))
	var state := Solo.new(960, 50)
	assert_eq(state.physical(40, true), [2, -15, 41])
	assert_eq(state.physical(40, false, 9, 10), [2, 0, 40])
	assert_eq(state.physical(40, false, 10, 10), [2, -30, 42])


func test_modified_duration_must_fit_int32() -> void:
	var state := Solo.new(960, 100)
	assert_eq(state.physical(2147483647), [])
	assert_eq(state.physical(2147483647, false, 0, 1), [4, 0, 2147483647])
	@warning_ignore("integer_division")
	var last := 2147483647 * 1000 / 1150
	assert_eq(state.physical(last), [4, -100, 2147483647])
	assert_eq(state.physical(last + 1), [])
