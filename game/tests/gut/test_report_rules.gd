extends GutTest

const Summary = preload("res://core/offline/visit_summary.gd")
const Cursor = preload("res://ui/plan/replay_cursor.gd")


func test_discretion_requires_both_goal_and_low_alarm() -> void:
	for level in [0, 1]:
		assert_eq(Summary.outcome("SUCCESS", level), "SUCCESS")
	for level in [2, 3]:
		assert_eq(Summary.outcome("SUCCESS", level), "PARTIAL")
	for code in ["MISSING_STAMP", "LATE_ESCAPE", "RETREAT"]:
		assert_eq(Summary.outcome(code, 3), "ESCAPE")
	assert_eq(Summary.outcome("CAUGHT", 3), "CAUGHT")


func test_contract_deadline_and_second_capture() -> void:
	for grade in ["SUCCESS", "PARTIAL"]:
		assert_eq(Summary.contract(grade, 1, 2400, 3840), "DONE")
	for grade in ["ESCAPE", "CAUGHT"]:
		assert_eq(Summary.contract(grade, 1, 2400, 3840), "ACTIVE")
		assert_eq(Summary.contract(grade, 1, 2401, 3840), "FAILED")
		assert_eq(Summary.contract(grade, 2, 3840, 3840), "FAILED")


func test_same_second_events_and_end_of_replay() -> void:
	var player := Cursor.new()
	player.setup([{"start_s": 0}, {"incident": {"tick": 5}}, {"decision": {"tick": 5}}], 12)
	player.advance(5.0)
	assert_eq(player.seconds, 0.0)
	for i in [1, 2]:
		player.jump(1)
		assert_eq(player.index, i)
		assert_eq(player.seconds, 5.0)
	player.jump(-1)
	assert_eq(player.index, 1)
	player.seek(-3)
	for rate in [1, 2, 4, 8]:
		assert_eq(player.speed, rate)
		player.toggle()
		player.advance(1.0)
		assert_eq(player.seconds, float(rate))
		player.advance(15.0)
		assert_eq(player.seconds, 12.0)
		assert_false(player.playing)
		player.faster()
	assert_eq(player.speed, 1)


func test_group_causes_and_limit_to_three() -> void:
	var decisions := []
	for key in ["ALARM", "ALARM", "DETECTED", "RESOURCE", "TIMEOUT"]:
		decisions.append({"tick": 10, "reason": key, "step": 2})
	var list := Summary.reasons({"code": "RETREAT", "decisions": decisions})
	assert_eq(list.size(), 3)
	assert_eq(list[1].key, "DETECTED")
	assert_eq(list[2].key, "RESOURCE")


func test_incident_and_backup_do_not_shift_planned_steps() -> void:
	var events := [{"plan_index": 0}, {"incident": {"tick": 3}},
		{"decision": {"step": 2}}, {"origin": "B", "plan_index": 1},
		{"origin": "RETURN", "plan_index": 2}]
	var result := preload("res://ui/plan/report_panel.gd").compare({"steps": [1, 2, 3]}, events)
	assert_eq(result.size(), 6)
	assert_eq(result[1].step, -1)
	assert_eq(result[2].step, 1)
	assert_eq(result[3].step, 1)
	assert_eq(result[4].step, -1)
	assert_eq(result[5], {"step": 2, "event": -1})
