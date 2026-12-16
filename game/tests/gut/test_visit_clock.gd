extends GutTest

const Clock = preload("res://sim/time/visit_clock.gd")


func test_seven_phases_and_terminal_stop() -> void:
	var clock := Clock.new()
	assert_false(clock.record(2, []))
	assert_false(clock.record(1, [[0, "a", 0, 0.1]]))
	assert_false(clock.record(1, [[0, "a", 0, 1], [0, "a", 0, 2]]))
	for phase in range(1, 8):
		assert_eq(clock.tick, 0)
		assert_true(clock.record(phase, []))
	assert_eq(clock.tick, 1)
	assert_eq(clock.digest().length(), 64)
	assert_true(clock.record(1, []))
	assert_eq(clock.digest(), "")
	assert_true(clock.record(2, [], true))
	assert_false(clock.record(3, []))
	assert_eq(clock.tick, 1)
	assert_eq(clock.digest().length(), 64)


func test_order_and_first_difference() -> void:
	var a := Clock.new()
	var b := Clock.new()
	var items := [[0, "z", 0, true], [0, "a", 1, false], [0, "a", 0, true]]
	assert_true(a.record(1, items))
	items.reverse()
	assert_true(b.record(1, items))
	assert_eq_deep(a.first_difference(b), [])
	assert_true(a.record(2, [], true))
	assert_true(b.record(2, items, true))
	assert_eq_deep(a.first_difference(b), [0, 2])
	assert_ne(a.digest(), b.digest())
