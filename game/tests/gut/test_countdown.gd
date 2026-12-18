extends GutTest

const Clock = preload("res://core/offline/countdown.gd")


func test_plan_duration_rounds_up_before_scaling() -> void:
	assert_eq(Clock.duration(0), 30)
	assert_eq(Clock.duration(360), 30)
	assert_eq(Clock.duration(361), 31)
	assert_eq(Clock.duration(1200), 70)
	assert_eq(Clock.duration(1201), 73)
	assert_eq(Clock.duration(3600), 180)


func test_monotonic_boundaries_and_discontinuity() -> void:
	assert_eq(Clock.remaining(70, 42000), 28)
	assert_eq(Clock.remaining(70, 69999), 1)
	assert_eq(Clock.remaining(70, 70000), 0)
	assert_eq(Clock.remaining(70, -1), 0)
