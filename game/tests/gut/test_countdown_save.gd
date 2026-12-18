extends GutTest

const Fake = preload("countdown_clock.gd")

const Clock = preload("res://core/offline/countdown.gd")
const Run = preload("res://core/offline/recon_run.gd")
const Save = preload("res://core/save_service.gd")
var save: Save
var run: Run
var draft: Dictionary


func before_each() -> void:
	save = Save.new()
	save.directory = "user://countdown_%s_%s" % [OS.get_process_id(), Time.get_ticks_usec()]
	run = Run.new()
	assert_eq(run.open(save), OK)
	draft = run.journey.scenario.plan.duplicate(true)
	draft.selected = 0


func after_each() -> void:
	save.free()


func test_no_report_or_settlement_before_countdown() -> void:
	draft.steps = [["A01", "shift"], ["move", "bell"], ["A06", "offer"]] + draft.steps
	var before := run.panel()
	assert_eq(run.journey.prepare(draft, false), OK)
	assert_eq(run.journey.resume(), OK)
	assert_eq(run.slots.store.data.visits.phase, "committed_hidden")
	assert_eq(run.journey.report(), {})
	assert_false(run.complete())
	assert_eq(run.panel().now, before.now)
	assert_eq(run.panel().fatigue, before.fatigue)
	assert_eq(run.slots.store.data.state.profile.gold, before.gold)
	assert_eq(run.slots.store.data.visits.history.size(), 0)
	assert_eq(run.journey.prepare(draft, false), ERR_BUSY)
	assert_eq(run.journey.save_draft(draft), ERR_BUSY)
	assert_eq(run.restart(), ERR_BUSY)
	assert_false(run.trip(["south"], 0, 60).allowed)
	assert_false(run.variant().allowed)
	assert_eq(run.panel().gold, 100)
	assert_eq(run.journey.resume(), OK)
	assert_true(run.journey.counting())
	var id: String = run.slots.store.data.visits.id
	var trace: String = run.slots.store.data.visits.pending.trace
	run = Run.new()
	assert_eq(run.open(save), OK)
	assert_true(run.journey.counting())
	assert_eq(run.journey.report(), {})
	assert_eq(Fake.complete(run.journey), OK)
	assert_eq(run.panel().gold, 100)
	assert_eq(run.slots.store.data.visits.history.back().id, id)
	assert_eq(run.slots.store.data.visits.history.back().trace, trace)
	assert_eq(run.slots.store.data.visits.attempt, 1)
	assert_eq(run.journey.resume(), OK)
	assert_eq(run.slots.store.data.visits.attempt, 1)


func test_lost_clock_reveals_saved_result_once() -> void:
	assert_eq(run.apply(run.variant()), OK)
	assert_eq(run.journey.prepare(draft, false), OK)
	assert_eq(run.journey.resume(), OK)
	var visit: Dictionary = run.slots.store.data.visits
	var pending: Dictionary = visit.pending.duplicate(true)
	assert_eq(visit.duration_s, 30)
	assert_eq(run.panel().notes.size(), 2)
	Clock._starts.erase(visit.id)
	run = Run.new()
	assert_eq(run.open(save), OK)
	assert_true(run.complete())
	assert_eq_deep(run.journey.report(), pending.report)
	assert_eq(run.slots.store.data.visits.history, [pending])
	assert_eq(run.slots.store.data.visits.traces, [pending.trace])
	run = Run.new()
	assert_eq(run.open(save), OK)
	assert_eq(run.slots.store.data.visits.history, [pending])


func test_lost_reveal_response_recovers_single_visit() -> void:
	assert_eq(run.journey.prepare(draft, false), OK)
	assert_eq(run.journey.resume(), OK)
	run.slots.store.cut = "response"
	assert_eq(Fake.complete(run.journey), ERR_BUSY)
	run = Run.new()
	assert_eq(run.open(save), OK)
	assert_true(run.complete())
	assert_eq(run.slots.store.data.visits.history.size(), 1)
	assert_eq(run.slots.store.data.visits.traces.size(), 1)


func test_same_plan_hides_different_outcomes_for_same_duration() -> void:
	assert_eq(run.journey.prepare(draft, false), OK)
	var duration: int = run.slots.store.data.visits.duration_s
	assert_eq(run.journey.resume(), OK)
	var first: Dictionary = run.slots.store.data.visits.pending.report
	assert_eq(Fake.complete(run.journey), OK)
	assert_eq(run.restart(), OK)
	assert_eq(run.apply(run.variant()), OK)
	assert_eq(run.journey.prepare(draft, false), OK)
	assert_eq(run.journey.resume(), OK)
	var second: Dictionary = run.slots.store.data.visits.pending.report
	assert_ne(first.code, second.code)
	assert_ne(first.tick, second.tick)
	assert_eq(run.slots.store.data.visits.duration_s, duration)
	assert_eq(Fake.complete(run.journey), OK)


func test_lost_response_after_hidden_publication_preserves_trace() -> void:
	assert_eq(run.journey.prepare(draft, false), OK)
	var id: String = run.slots.store.data.visits.id
	run.slots.store.cut = "response"
	assert_eq(run.journey.resume(), ERR_BUSY)
	run = Run.new()
	assert_eq(run.open(save), OK)
	assert_true(run.complete())
	var visit: Dictionary = run.slots.store.data.visits
	assert_eq(visit.history.size(), 1)
	assert_eq(visit.history[0].id, id)
	assert_eq(visit.traces, [visit.history[0].trace])
