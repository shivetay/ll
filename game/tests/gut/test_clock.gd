extends GutTest


func before_each() -> void:
	GameClock.reset()


func after_each() -> void:
	GameClock.reset()


func test_one_second_is_one_tick() -> void:
	assert_eq(GameClock.advance(), OK)
	assert_eq(GameClock.tick, 1)


func test_overflow_preserves_tick() -> void:
	assert_eq(GameClock.advance(9223372036854775807), OK)
	assert_eq(GameClock.advance(), ERR_INVALID_PARAMETER)
	assert_eq(GameClock.tick, 9223372036854775807)
