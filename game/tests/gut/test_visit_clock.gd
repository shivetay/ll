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


class ObservedClock extends Clock:
	var joins := 0

	func trace_json() -> String:
		joins += 1
		return super.trace_json()


func test_tick_digests_do_not_rebuild_history() -> void:
	var clock := ObservedClock.new()
	var other := Clock.new()
	for i in 32:
		for phase in range(1, 8):
			clock.record(phase, [])
			other.record(phase, [[0, "a", 0, true]] if i == 0 and phase == 1 else [])
		var digest := clock.digest()
		assert_eq(digest.length(), 64)
		assert_eq(clock.digest(), digest)
		assert_ne(digest, other.digest())
	assert_eq(clock.digest(), "8d85c128e90f0016fd994c7facc9eff2691f050481e4557b722f48268c5856b9")
	assert_eq(clock.joins, 0)
	assert_true(clock.record(1, [], true))
	var final_hash := clock.digest()
	assert_eq(clock.digest(), final_hash)
	assert_eq(clock.joins, 1)
	assert_eq(final_hash, clock.trace_json().sha256_text())
