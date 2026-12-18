extends GutTest

const Fake = preload("countdown_clock.gd")

const Run = preload("res://core/offline/recon_run.gd")
const Save = preload("res://core/save_service.gd")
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


func _set_ranks(guile: int, intelligence: int) -> void:
	var store := run.slots.store
	var next := store.snapshot()
	next.state.ranks = [6, guile, 6, 6, 6, intelligence, 6, 6, 6]
	assert_eq(store.commit(next.ledger.seq + 1, {"skills": next.state.ranks}, next, {}), OK)
	assert_eq(run.journey.load_scenario(), OK)


func test_thresholds_without_bonuses_from_other_skills() -> void:
	for row in [[0,0,1], [2,2,1], [3,0,2], [6,2,2], [0,3,2], [2,5,2], [0,6,3], [3,3,3], [3,6,4], [6,6,4]]:
		_set_ranks(row[0], row[1])
		assert_eq(run.journey.view.rules.slots, row[2], str(row))
		assert_eq(run.journey.view.rules.tries, 1)


func test_fourth_rule_survives_downgrade_and_runs_after_restart() -> void:
	var draft: Dictionary = data.plan
	draft.selected = 0
	draft.steps.push_front(["A01", "limit"])
	draft.backup = {"stance": "cautious", "rules": []}
	for i in 3:
		draft.backup.rules.append({"id": i + 1, "step": i, "when": "DETECTED", "action": ["return", "east"]})
	draft.backup.rules.append({"id": 4, "step": 0, "when": "TIMEOUT", "action": ["wait", 10]})
	_set_ranks(3, 6)
	assert_eq(run.journey.save_draft(draft), OK)
	_set_ranks(3, 5)
	assert_eq(run.journey.prepare(draft, true), ERR_INVALID_DATA)
	assert_eq_deep(run.slots.store.data.state.draft, draft)
	_set_ranks(3, 6)
	var status := run.journey.prepare(draft, false)
	assert_eq(status, OK)
	if status != OK:
		return
	run = Run.new()
	assert_eq(run.open(save), OK)
	assert_eq(Fake.complete(run.journey), OK)
	var report := run.journey.report()
	assert_eq(report.code, "SUCCESS")
	assert_eq(report.decisions[0].id, 4)


func test_invalid_ranks_cannot_grant_slots() -> void:
	var store := run.slots.store
	for rank in [7, -1, "6", 3.5, true, null]:
		var next := store.snapshot()
		next.state.ranks[5] = rank
		assert_eq(store.commit(next.ledger.seq + 1, {"test": "rank"}, next, {}), ERR_INVALID_DATA)
	assert_eq(run.journey.view.rules.slots, 1)
