extends GutTest

const Solo = preload("res://sim/time/solo_time.gd")


func test_scout_rest_and_room_costs() -> void:
	var state := Solo.new(0, 68, 25)
	assert_true(state.act("room"))
	assert_eq(state.minute, 1440)
	assert_eq(state.gold, 0)
	assert_eq(state.fatigue, 0)
	assert_false(state.act("room"))
	for action in ["tutorial", "preview", "replay", "scout", "scout"]:
		assert_true(state.act(action))
	assert_eq(state.minute, 2880)
	assert_eq(state.fatigue, 12)
	assert_true(state.act("rest"))
	assert_eq(state.minute, 3600)
	assert_eq(state.fatigue, 0)


func test_sleep_choices_survive_scout_and_apply_once() -> void:
	var state := Solo.new(0, 68, 0, 5)
	assert_false(state.act("nap", ["rested"]))
	assert_false(state.act("sleep", ["rested", "rested"]))
	assert_true(state.act("sleep", ["rested", "quiet"]))
	assert_eq(state.fatigue, 8)
	assert_false(state.act("sleep", ["focused"]))
	assert_eq(state.minute, 480)
	assert_true(state.act("meal", [], true))
	assert_true(state.act("scout"))
	assert_eq(state.fatigue, 14)
	assert_true(state.visit(3, 0, 0))
	assert_eq(state.fatigue, 26)
	assert_true(state.bonuses.is_empty())
	assert_true(state.visit(3, 0, 0))
	assert_eq(state.fatigue, 42)


func test_overflow_preserves_pending_bonuses() -> void:
	var state := Solo.new(2147483646, 20, 10)
	assert_true(state.act("meal"))
	assert_false(state.visit(1, 0, 0))
	assert_eq(state.minute, 2147483646)
	assert_true(state.meal)
	assert_eq(state.fatigue, 20)
