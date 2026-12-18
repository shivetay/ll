extends GutTest

const Fake = preload("countdown_clock.gd")

const Run = preload("res://core/offline/recon_run.gd")
const Save = preload("res://core/save_service.gd")
var save: Save
var run: Run


func before_each() -> void:
	save = Save.new()
	save.directory = "user://yard_%s_%s" % [OS.get_process_id(), Time.get_ticks_usec()]
	run = Run.new()
	assert_eq(run.open(save), OK)


func after_each() -> void:
	save.free()


func test_profile_is_saved_without_resetting_draft_or_spending_and_intent_resumes() -> void:
	var draft: Dictionary = run.journey.scenario.plan.duplicate(true)
	draft.selected = 0
	assert_eq(run.journey.save_draft(draft), OK)
	var request := run.variant()
	assert_eq(run.apply(request), OK)
	assert_eq(run.apply(request), OK)
	assert_eq(run.panel().gold, 120)
	assert_eq(run.slots.store.data.state.draft, draft)
	assert_false(run.journey.view.rules.has("wind_known"))
	assert_eq(run.apply(run.trip(["south"], 0, 60)), OK)
	run = Run.new()
	assert_eq(run.open(save), OK)
	assert_true(run.panel().courtyard)
	assert_true(run.journey.view.rules.wind_known == 1)
	assert_eq(run.journey.prepare(run.slots.store.data.state.draft, false), OK)
	assert_false(run.variant().allowed)
	run = Run.new()
	assert_eq(run.open(save), OK)
	assert_eq(Fake.complete(run.journey), OK)
	var report := run.journey.report()
	assert_true(report.security.any(func(e): return e.kind == "BARK"))
	assert_false(str(report).contains("marta"))
	assert_false(run.variant().allowed)
	run = Run.new()
	assert_eq(run.open(save), OK)
	assert_eq_deep(run.journey.report(), report)


func test_switch_back_to_simple_after_lost_reply() -> void:
	run.slots.store.cut = "response"
	assert_eq(run.confirm(run.variant()), OK)
	assert_true(run.panel().courtyard)
	assert_eq(run.apply(run.variant()), OK)
	assert_false(run.journey.view.rules.has("courtyard"))
	assert_eq(run.panel().gold, 120)
