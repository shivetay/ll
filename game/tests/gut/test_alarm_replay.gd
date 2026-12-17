extends GutTest

const Route = preload("res://ui/castle/route_preview.gd")


func test_rewind_does_not_show_future_alarm_or_door() -> void:
	var route := Route.new()
	add_child_autofree(route)
	route.setup({"code": "SUCCESS", "tick": 100, "track": [[0, 0, 1]], "timeline": [], "alarm": 2,
		"security": [{"tick": 10, "kind": "DOOR", "level": 0}, {"tick": 20, "kind": "ALARM", "level": 2}]}, 1)
	route.seek(20)
	assert_true(route.security.text.contains(tr("PLAN_DOOR")))
	assert_true(route.security.text.contains(tr("PLAN_ALARM") + " 2"))
	route.seek(9)
	assert_eq(route.security.text, tr("PLAN_ALARM") + " 0")


func test_closed_exit_keeps_decision_before_roundup_in_report() -> void:
	var report := {"timeline": [{"start_s": 0}], "decisions": [{"tick": 215}],
		"security": [{"tick": 215}, {"tick": 936}]}
	var rows := preload("res://ui/plan/planner.gd").report_rows(report)
	assert_true(rows[1].has("incident"))
	assert_true(rows[2].has("decision"))
	assert_eq(rows[3].incident.tick, 936)


func test_all_same_tick_signals_survive_seek_in_both_directions() -> void:
	var route := Route.new()
	add_child_autofree(route)
	route.setup({"code": "CAUGHT", "tick": 16, "track": [[0, 1, 2]], "timeline": [], "alarm": 2,
		"security": [{"tick": 1, "kind": "WIRE", "level": 0}, {"tick": 1, "kind": "ALARM", "level": 1},
			{"tick": 1, "kind": "SEEN", "level": 1}, {"tick": 6, "kind": "REPORTED", "level": 1},
			{"tick": 6, "kind": "ALARM", "level": 2}, {"tick": 6, "kind": "CHASE", "level": 2},
			{"tick": 16, "kind": "CONTACT", "level": 2}]}, 1)
	route.seek(16)
	assert_true(route.security.text.contains(tr("PLAN_CONTACT")))
	route.seek(6)
	for kind in ["REPORTED", "CHASE"]:
		assert_true(route.security.text.contains(tr("PLAN_" + kind)))
	assert_false(route.security.text.contains(tr("PLAN_CONTACT")))
	route.seek(1)
	for kind in ["WIRE", "SEEN"]:
		assert_true(route.security.text.contains(tr("PLAN_" + kind)))
	assert_false(route.security.text.contains(tr("PLAN_CHASE")))
	assert_true(route.security.text.contains(tr("PLAN_ALARM") + " 1"))
	route.seek(0)
	assert_eq(route.security.text, tr("PLAN_ALARM") + " 0")
