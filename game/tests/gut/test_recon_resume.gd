extends GutTest

const Fake = preload("countdown_clock.gd")

const Run = preload("res://core/offline/recon_run.gd")
const Save = preload("res://core/save_service.gd")
const Editor = preload("res://sim/plan/plan_editor.gd")
var source: Save
var run: Run


func before_each() -> void:
	source = Save.new()
	source.directory = "user://resume_%s_%s" % [OS.get_process_id(), Time.get_ticks_usec()]
	run = Run.new()
	assert_eq(run.open(source), OK)


func after_each() -> void:
	source.free()


func _reject(next: Dictionary) -> void:
	assert_eq(run.slots.store.commit(next.ledger.seq + 1, {"test": true}, next, {}), OK)
	assert_eq(Run.new().open(source), ERR_FILE_CORRUPT)


func test_invalid_period_on_disk() -> void:
	var next := run.slots.store.snapshot()
	next.state.config.event.period = 0
	_reject(next)


func test_invalid_note_on_disk() -> void:
	var next := run.slots.store.snapshot()
	next.state.recon.notes[1].proof = true
	_reject(next)


func test_invalid_trace_on_disk() -> void:
	assert_eq(run.apply(run.trip(["south"], 0, 60)), OK)
	var next := run.slots.store.snapshot()
	next.state.recon.trace[0].found = 99
	_reject(next)


func test_forecast_uses_only_obtained_facts_after_save_and_rehearsal() -> void:
	assert_eq(run.apply(run.offer("RUMOUR")), OK)
	var before := Editor.new(run.journey.view)
	assert_true(before.result.forecast.facts.any(func(f): return f.get("value") == "SOUTH" and f.status == "rumour"))
	assert_eq(run.apply(run.offer("FILE")), OK)
	var draft: Dictionary = run.journey.scenario.plan.duplicate(true)
	draft.selected = -1
	assert_eq(run.journey.save_draft(draft), OK)
	run = Run.new()
	assert_eq(run.open(source), OK)
	var editor := Editor.new(run.journey.view)
	assert_true(editor.result.forecast.facts.any(func(f): return f.get("value") == "SOUTH" and f.at_start == "confirmed"))
	assert_false(editor.result.forecast.facts.any(func(f): return f.get("value") == "NORTH" and f.at_start == "confirmed"))
	assert_eq(run.journey.prepare(draft, true), OK)
	assert_eq(run.journey.resume(), OK)
	assert_eq(Run.new().open(source), OK)


func test_scout_reaches_forecast_without_refreshing_old_rumours() -> void:
	assert_eq(run.apply(run.trip(["south"], 0, 60)), OK)
	var editor := Editor.new(run.journey.view)
	var facts: Array = editor.result.forecast.facts
	assert_true(facts.any(func(f): return f.get("value") == "NORTH" and f.status == "expired"))
	assert_true(facts.any(func(f): return f.get("value") == "SOUTH" and f.status == "confirmed"))
	assert_true(facts.any(func(f): return f.get("value") == "PASSAGE" and f.status == "confirmed"))


func test_lost_scout_and_reset_responses_use_the_published_revision() -> void:
	var trip := run.trip(["south"], 0, 60)
	run.slots.store.cut = "current"
	assert_eq(run.confirm(trip), OK)
	assert_eq(run.confirm(trip), OK)
	assert_eq(run.panel().now, 1680)
	assert_eq(run.panel().fatigue, 6)
	var draft: Dictionary = run.journey.scenario.plan.duplicate(true)
	draft.selected = -1
	assert_eq(run.journey.prepare(draft, false), OK)
	assert_eq(run.journey.resume(), OK)
	assert_eq(Fake.complete(run.journey), OK)
	assert_true(run.complete())
	run.slots.store.cut = "response"
	assert_eq(run.confirm({"kind": "reset"}), OK)
	assert_false(run.complete())
	assert_eq(run.panel().now, 960)
	assert_eq(run.panel().wire, "RUMOUR")
	assert_eq(run.panel().trace, [])


func test_missing_knowledge_does_not_open_an_incomplete_panel() -> void:
	var next := run.slots.store.snapshot()
	next.state.knowledge = {}
	_reject(next)
