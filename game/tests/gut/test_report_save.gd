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


func _visit() -> void:
	var draft: Dictionary = run.slots.store.data.state.draft.duplicate(true)
	if draft.is_empty():
		draft = run.journey.scenario.plan.duplicate(true)
		draft.selected = 0
	assert_eq(run.journey.prepare(draft, false), OK)
	assert_eq(run.journey.resume(), OK)
	assert_eq(Fake.complete(run.journey), OK)


func test_courtyard_second_visit_uses_remaining_day() -> void:
	assert_eq(run.apply(run.variant()), OK)
	_visit()
	var first := run.journey.report()
	assert_eq(first.get("outcome"), "ESCAPE")
	if not first.has("outcome"):
		return
	assert_eq(first.contract, "ACTIVE")
	assert_eq(run.revise(first.visit_id, 0), OK)
	assert_eq(run.panel().now, 2400)
	assert_eq(run.panel().fatigue, first.fatigue)
	assert_false(run.variant().allowed)
	assert_eq(run.revise(first.visit_id, 0), ERR_BUSY)
	run = Run.new()
	assert_eq(run.open(save), OK)
	_visit()
	assert_eq(run.panel().now, 3840)
	assert_eq(run.journey.report().number, 2)
	assert_ne(run.journey.report().contract, "ACTIVE")
	assert_eq(run.revise(run.journey.report().visit_id, 0), ERR_BUSY)
	assert_eq_deep(run.journey.archived(first.visit_id), first)
	assert_eq(run.slots.store.data.visits.history.size(), 2)


func test_success_cannot_be_retried() -> void:
	_visit()
	assert_eq(run.journey.report().get("contract"), "DONE")
	assert_eq(run.revise(run.journey.report().visit_id, 0), ERR_BUSY)
	assert_eq(run.journey.save_draft(run.slots.store.data.state.draft), ERR_BUSY)


func test_scout_and_escape_close_contract_without_a_second_day() -> void:
	assert_eq(run.apply(run.variant()), OK)
	assert_eq(run.apply(run.trip(["south"], 0, 60)), OK)
	_visit()
	assert_eq(run.journey.report().contract, "FAILED")
	assert_eq(run.revise(run.journey.report().visit_id, 0), ERR_BUSY)


func test_archive_keeps_all_results_but_only_ten_tracks_even_with_same_hash() -> void:
	var ids := []
	for i in 11:
		if i > 0:
			assert_eq(run.restart(), OK)
		_visit()
		ids.append(run.journey.report().visit_id)
	run = Run.new()
	assert_eq(run.open(save), OK)
	var snapshot := run.slots.store.snapshot()
	assert_eq(run.journey.archive().size(), 11)
	assert_eq(run.journey.archive()[0].id, ids[10])
	assert_false(run.journey.archived(ids[0]).has("track"))
	assert_eq(run.journey.archived(ids[0]).outcome, "SUCCESS")
	assert_true(run.journey.archived(ids[1]).has("track"))
	assert_eq_deep(run.slots.store.snapshot(), snapshot)


func test_hidden_report_not_in_archive_and_missing_trace_keeps_balance() -> void:
	var draft: Dictionary = run.journey.scenario.plan.duplicate(true)
	draft.selected = 0
	assert_eq(run.journey.prepare(draft, false), OK)
	assert_eq(run.journey.resume(), OK)
	var pending: Dictionary = run.slots.store.data.visits.pending
	assert_eq(run.journey.archive(), [])
	assert_eq(run.journey.archived(pending.id), {})
	assert_eq(Fake.complete(run.journey), OK)
	var file := FileAccess.open(run.slots.store.path + "/traces/" + pending.trace + ".json", FileAccess.WRITE)
	file.store_string("damaged")
	file.close()
	var result := run.journey.report()
	assert_false(result.has("track"))
	assert_eq(result.kit.gold, 120)
	assert_eq(result.outcome, "SUCCESS")


func test_old_countdown_intent_keeps_legacy_report() -> void:
	var draft: Dictionary = run.journey.scenario.plan.duplicate(true)
	draft.selected = 0
	assert_eq(run.journey.prepare(draft, false), OK)
	var store := run.slots.store
	var next := store.snapshot()
	next.visits.erase("summary_version")
	next.visits.op_id = next.ledger.seq + 1
	next.visits.id = "%s-%d-%d" % [store.id, store.generation, next.visits.op_id]
	assert_eq(store.commit(next.visits.op_id, {"legacy": true}, next, {}), OK)
	run = Run.new()
	assert_eq(run.open(save), OK)
	assert_eq(Fake.complete(run.journey), OK)
	assert_false(run.journey.report().has("outcome"))
	assert_eq(run.journey.report().code, "SUCCESS")
	assert_eq(run.journey.archive().size(), 1)


func test_retry_keeps_first_notes_and_does_not_invent_scouting() -> void:
	assert_eq(run.apply(run.offer("MAP")), OK)
	var draft: Dictionary = run.journey.scenario.plan.duplicate(true)
	draft.selected = 0
	draft.entry = "south"
	draft.steps.insert(1, ["A08", "key"])
	draft.steps.insert(2, ["move", "passage"])
	draft.steps.insert(3, ["move", "seal"])
	draft.steps.erase(["use", "desk"])
	assert_eq(run.journey.save_draft(draft), OK)
	_visit()
	var first := run.journey.report()
	assert_eq(first.contract, "ACTIVE")
	assert_false(first.knowledge.is_empty())
	var notes: Array = run.panel().notes
	assert_eq(run.revise(first.visit_id, 1), OK)
	assert_eq(run.panel().notes, notes)
	assert_eq(run.journey.view.rules.gold, first.kit.gold)
	assert_false(run.journey.view.rules.has("observed"))
	assert_eq(run.journey.prepare(draft, false), ERR_INVALID_DATA)
	_visit()
	run = Run.new()
	assert_eq(run.open(save), OK)
	assert_eq(run.panel().notes.slice(0, notes.size()), notes)
	assert_eq(run.journey.report().number, 2)


func test_success_through_plate_closes_contract_as_partial() -> void:
	assert_eq(run.apply(run.offer("MAP")), OK)
	var draft: Dictionary = run.journey.scenario.plan.duplicate(true)
	draft.selected = 0
	draft.steps.insert(1, ["A08", "key"])
	draft.steps.insert(2, ["move", "passage"])
	draft.steps.insert(3, ["move", "seal"])
	assert_eq(run.journey.save_draft(draft), OK)
	_visit()
	var report := run.journey.report()
	assert_eq(report.code, "SUCCESS")
	assert_eq(report.outcome, "PARTIAL")
	assert_eq(report.contract, "DONE")
	assert_eq(report.knowledge, [{"topic": "tile", "status": "NEW"}])
	assert_eq(report.kit.gold, report.gold_before)
	assert_eq(run.revise(report.visit_id, 0), ERR_BUSY)


func test_lost_revision_response_and_absolute_wait() -> void:
	var draft: Dictionary = run.journey.scenario.plan.duplicate(true)
	draft.selected = 0
	draft.steps.push_front(["A01", 961])
	draft.steps.erase(["use", "desk"])
	assert_eq(run.journey.save_draft(draft), OK)
	_visit()
	var id: String = run.journey.report().visit_id
	run.slots.store.cut = "response"
	assert_eq(run.revise(id, 1), OK)
	assert_eq(run.slots.store.data.state.draft.steps[0], ["A01", 2401])
	assert_eq(run.journey.archived(id).steps[0], ["A01", 961])
	assert_eq(run.revise(id, 2), ERR_BUSY)
	assert_eq(run.slots.store.data.state.draft.selected, 1)


func test_invalid_grade_or_parent_does_not_reopen_contract() -> void:
	_visit()
	var store := run.slots.store
	var next := store.snapshot()
	next.visits.history.back().report.contract = "ACTIVE"
	assert_eq(store.commit(next.ledger.seq + 1, {"wrong": true}, next, {}), ERR_INVALID_DATA)
	assert_eq(run.journey.report().contract, "DONE")


func _remove_summary_fields() -> void:
	var store := run.slots.store
	var next := store.snapshot()
	var r: Dictionary = next.visits.history.back().report
	for key in ["visit_id", "outcome", "number", "peak_alarm", "contract", "deadline",
			"gold_before", "fatigue_before", "courtyard", "rows", "move_seconds", "steps", "knowledge"]:
		r.erase(key)
	assert_eq(store.commit(next.ledger.seq + 1, {"legacy": true}, next, {}), OK)


func test_old_courtyard_report_never_defaults_to_castle() -> void:
	assert_eq(run.apply(run.variant()), OK)
	_visit()
	_remove_summary_fields()
	assert_eq(run.journey.archive()[0].yard, true)
	assert_eq(run.restart(), OK)
	assert_ne(run.journey.archive()[0].yard, false)


func test_malformed_summary_is_rejected_without_script_error() -> void:
	_visit()
	var store := run.slots.store
	for field in ["contract", "alarm", "active", "security", "decisions"]:
		var next := store.snapshot()
		next.visits.history.back().report.erase(field)
		assert_eq(store.commit(next.ledger.seq + 1, {"bad": field}, next, {}), ERR_INVALID_DATA, field)
	assert_eq(run.journey.report().contract, "DONE")


func test_unidentified_old_location_after_reset_is_unknown() -> void:
	_visit()
	_remove_summary_fields()
	assert_eq(run.journey.archive()[0].yard, false)
	assert_eq(run.restart(), OK)
	assert_null(run.journey.archive()[0].yard)
