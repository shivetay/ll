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
