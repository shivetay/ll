extends GutTest

const Fake = preload("countdown_clock.gd")

const Run = preload("res://core/offline/recon_run.gd")
const Save = preload("res://core/save_service.gd")
const Heist = preload("res://sim/visit/heist.gd")
const Castle = preload("res://sim/map/castle.gd")
const Editor = preload("res://sim/plan/plan_editor.gd")
const Actions = preload("res://sim/plan/actions.gd")
var save: Save
var run: Run
var data: Dictionary


func before_each() -> void:
	save = Save.new()
	save.directory = "user://cards_%s_%s" % [OS.get_process_id(), Time.get_ticks_usec()]
	run = Run.new()
	assert_eq(run.open(save), OK)
	data = run.journey.scenario.duplicate(true)


func after_each() -> void:
	save.free()


func test_restore_backup_before_and_after_intent() -> void:
	var draft: Dictionary = data.plan
	draft.selected = 0
	draft.steps.push_front(["A01", "limit"])
	draft.backup = {"stance": "bold", "rules": [
		{"id": 9, "step": 0, "when": "TIMEOUT", "action": ["A04", "lure"]}]}
	assert_eq(run.journey.save_draft(draft), OK)
	run = Run.new()
	assert_eq(run.open(save), OK)
	assert_eq_deep(run.slots.store.data.state.draft.backup, draft.backup)
	assert_eq(run.journey.prepare(draft, false), OK)
	draft.backup.rules.clear()
	run = Run.new()
	assert_eq(run.open(save), OK)
	assert_eq(Fake.complete(run.journey), OK)
	var report := run.journey.report()
	assert_eq(report.code, "SUCCESS")
	assert_eq(report.decisions[0].id, 9)
	assert_eq(report.kit.lure, 0)
	assert_eq(run.journey.resume(), OK)
	assert_eq_deep(run.journey.report(), report)
	assert_eq(run.slots.store.data.visits.attempt, 1)


func test_keep_excess_rules_but_block_launch() -> void:
	var draft: Dictionary = data.plan
	draft.selected = 0
	draft.backup = {"stance": "bold", "rules": [
		{"id": 1, "step": 0, "when": "DETECTED", "action": ["return", "east"]},
		{"id": 2, "step": 1, "when": "DETECTED", "action": ["return", "east"]}]}
	assert_eq(run.journey.save_draft(draft), OK)
	assert_eq(run.journey.prepare(draft, true), ERR_INVALID_DATA)
	assert_eq(run.journey.prepare(draft, false), ERR_INVALID_DATA)
	run = Run.new()
	assert_eq(run.open(save), OK)
	assert_eq_deep(run.slots.store.data.state.draft.backup, draft.backup)
