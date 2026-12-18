extends GutTest

const Boot = preload("res://ui/boot/boot.tscn")
const Fake = preload("countdown_clock.gd")
const Summary = preload("res://core/offline/visit_summary.gd")
var original: String
var boot: Control
var run: RefCounted


func before_each() -> void:
	original = SaveService.directory
	SaveService.directory = "user://review120_%s_%s" % [OS.get_process_id(), Time.get_ticks_usec()]
	boot = Boot.instantiate()
	add_child_autofree(boot)
	boot._open_recon()
	run = boot.notebook.run


func after_each() -> void:
	SaveService.directory = original


func _report(prefix := []) -> void:
	var draft: Dictionary = run.journey.scenario.plan.duplicate(true)
	draft.selected = 0
	draft.steps = prefix + draft.steps
	assert_eq(run.journey.prepare(draft, false), OK)
	assert_eq(run.journey.resume(), OK)
	assert_eq(Fake.complete(run.journey), OK)
	boot._open_plan(true)


func _tap(id: String) -> void:
	boot.screen.board.get_node(id).pressed.emit()
	await get_tree().process_frame


func test_detection_opens_decision_instead_of_retreat_in_same_second() -> void:
	assert_eq(run.apply(run.variant()), OK)
	_report()
	await _tap("Cause0")
	var panel: RefCounted = boot.screen.log_panel
	assert_eq(panel.cursor.seconds, 25.0)
	assert_eq(panel.rows[panel.cursor.index].get("decision", {}).get("reason"), "DETECTED")
	assert_false(panel.cursor.playing)


func test_plate_opens_alarm_instead_of_next_move() -> void:
	assert_eq(run.apply(run.offer("MAP")), OK)
	var draft: Dictionary = run.journey.scenario.plan.duplicate(true)
	draft.selected = 0
	draft.steps = [draft.steps[0], ["A08", "key"], ["move", "passage"], ["move", "seal"]] + draft.steps.slice(1)
	assert_eq(run.journey.prepare(draft, false), OK)
	assert_eq(run.journey.resume(), OK)
	assert_eq(Fake.complete(run.journey), OK)
	boot._open_plan(true)
	await _tap("Cause0")
	var panel: RefCounted = boot.screen.log_panel
	assert_eq(panel.rows[panel.cursor.index].get("incident", {}).get("kind"), "ALARM")


func test_interrupted_loot_has_own_event_and_actual_duration() -> void:
	assert_eq(run.apply(run.variant()), OK)
	_report()
	await _tap("Route")
	var panel: RefCounted = boot.screen.log_panel
	var index: int = panel.cursor.events.find(15)
	assert_gte(index, 0)
	if index >= 0:
		var action: Dictionary = panel.rows[index]
		assert_eq(action.action, "A13")
		assert_eq(action.end_s, 25)
		assert_eq(action.plan_index, 3)
		assert_true(action.interrupted)
		boot.screen.board.get_node("Seek").value = 15
		assert_string_contains(boot.screen.board.get_node("Event").text, tr("LOG_INTERRUPTED"))


func test_jump_stays_in_direction_between_events_and_at_boundaries() -> void:
	_report()
	await _tap("Route")
	var board: Control = boot.screen.board
	var cursor: RefCounted = boot.screen.log_panel.cursor
	assert_true(board.get_node("PrevEvent").disabled)
	board.get_node("Seek").value = 75
	assert_true(board.get_node("NextEvent").disabled)
	cursor.jump(1)
	assert_eq(cursor.seconds, 75.0)
	cursor.seek(75)
	cursor.jump(-1)
	assert_eq(cursor.seconds, 46.0)


func test_background_pauses_without_reset_or_auto_resume() -> void:
	_report()
	await _tap("Route")
	await _tap("Play")
	var cursor: RefCounted = boot.screen.log_panel.cursor
	var time: float = cursor.seconds
	boot.screen.notification(NOTIFICATION_APPLICATION_PAUSED)
	boot.screen.notification(NOTIFICATION_APPLICATION_RESUMED)
	boot.screen._process(0.5)
	assert_false(cursor.playing)
	assert_eq(cursor.seconds, time)
	assert_eq(boot.screen.board.get_node("Play").text, tr("LOG_PLAY"))


func test_expected_skip_is_not_a_divergence() -> void:
	_report([["move", "bell"], ["A10", "torch"], ["A10", "torch"]])
	var r: Dictionary = boot.screen._report.duplicate(true)
	assert_true(r.planned[2].skip and r.timeline[2].skip)
	assert_eq(Summary.divergence(r), -1)
	r.planned[2].skip = false
	assert_eq(Summary.divergence(r), 2)


func test_timeout_picks_plan_b_decision_before_replacement_action() -> void:
	var draft: Dictionary = run.journey.scenario.plan.duplicate(true)
	draft.selected = 0
	draft.steps.push_front(["A01", "limit"])
	draft.backup = {"stance": "bold", "rules": [
		{"id": 9, "step": 0, "when": "TIMEOUT", "action": ["A04", "lure"]}]}
	assert_eq(run.journey.prepare(draft, false), OK)
	assert_eq(run.journey.resume(), OK)
	assert_eq(Fake.complete(run.journey), OK)
	boot._open_plan(true)
	await _tap("Cause0")
	var panel: RefCounted = boot.screen.log_panel
	assert_eq(panel.rows[panel.cursor.index].get("decision", {}).get("id"), 9)


func test_terminal_reason_selects_the_result_instead_of_last_move() -> void:
	var draft: Dictionary = run.journey.scenario.plan.duplicate(true)
	draft.selected = 0
	draft.steps.erase(["use", "desk"])
	assert_eq(run.journey.prepare(draft, false), OK)
	assert_eq(run.journey.resume(), OK)
	assert_eq(Fake.complete(run.journey), OK)
	boot._open_plan(true)
	await _tap("Cause0")
	var panel: RefCounted = boot.screen.log_panel
	assert_eq(panel.rows[panel.cursor.index].get("result"), "MISSING_STAMP")
