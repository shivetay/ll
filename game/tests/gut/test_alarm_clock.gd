extends GutTest

const Alarm = preload("res://sim/ai/visit_security.gd")


func test_s07_report_delivery_and_no_timer_reset() -> void:
	var alarm := Alarm.new()
	alarm.detect(10, "g1", Vector2i.ZERO)
	assert_eq(alarm.level, 1)
	alarm.advance(14, 1800)
	assert_eq(alarm.t2, -1)
	alarm.advance(15, 1800)
	alarm.raise_to(89, 2)
	alarm.raise_to(120, 1)
	assert_eq(alarm.t2, 15)
	alarm.advance(194, 1800)
	assert_false(alarm.gates)
	alarm.advance(195, 1800)
	assert_true(alarm.gates)
	assert_false(alarm.closed("vertical"))
	alarm.advance(915, 1800)
	assert_eq(alarm.level, 2)
	alarm.advance(916, 1800)
	assert_eq(alarm.level, 3)
	assert_true(alarm.closed("vertical"))


func test_s10_contact_precedes_closure_at_completion() -> void:
	var alarm := Alarm.new()
	alarm.raise_to(0, 2)
	alarm.advance(179, 1800)
	assert_eq(alarm.boundary(179, 1800, false, "gate"), "")
	alarm.advance(180, 1800)
	for method in ["gate", "canal"]:
		assert_eq(alarm.boundary(180, 1800, false, method), "GATE_CLOSED")
		assert_eq(alarm.boundary(180, 1800, true, method), "CAUGHT")


func test_s11_late_escape_has_strict_end() -> void:
	var alarm := Alarm.new()
	alarm.advance(1800, 1800)
	assert_eq(alarm.t2, 1800)
	assert_true(alarm.events.any(func(e): return e.kind == "SEEN" and e.tick == 1800))
	assert_eq(alarm.level, 2)
	alarm.advance(1979, 1800)
	assert_eq(alarm.boundary(1979, 1800, false, "gate"), "")
	alarm.advance(1980, 1800)
	assert_eq(alarm.boundary(1980, 1800, false, "gate"), "CAUGHT")


func test_contact_requires_same_tick_and_includes_swapping_edges() -> void:
	var a := Vector2i(1, 1)
	var b := Vector2i(2, 1)
	var c := Vector2i(3, 1)
	assert_true(Alarm.contact(a, b, [c, b]))
	assert_true(Alarm.contact(b, a, [a, b, c]))
	assert_true(Alarm.contact(b, b, [a, b, c]))
	assert_false(Alarm.contact(a, b, [b, c]))
	assert_false(Alarm.contact(c, c, [a, b]))


func test_interrupted_guard_does_not_deliver_report() -> void:
	var alarm := Alarm.new()
	alarm.detect(10, "g1", Vector2i.ZERO)
	alarm.advance(15, 1800, null, true)
	alarm.advance(16, 1800)
	assert_eq(alarm.level, 1)
	assert_eq(alarm.t2, -1)
	assert_false(alarm.events.any(func(e): return e.kind == "CHASE"))
