extends GutTest

const Slots = preload("res://core/offline/slots.gd")
const Save = preload("res://core/save_service.gd")
const Journey = preload("res://core/offline/journey.gd")
var legacy: Save
var slots: Slots
var journey: Journey
var draft: Dictionary


func before_each() -> void:
	legacy = Save.new()
	legacy.directory = "user://visit_%s_%s" % [OS.get_process_id(), Time.get_ticks_usec()]
	slots = Slots.new(legacy)
	assert_eq(slots.open(0), OK)
	journey = Journey.new(slots.store)
	assert_eq(journey.load_scenario(), OK)
	draft = journey.scenario.plan.duplicate(true)
	draft.selected = 2


func after_each() -> void:
	legacy.free()


func test_restart_intent_and_lost_result_response() -> void:
	assert_eq(journey.prepare(draft, false), OK)
	var visit: String = slots.store.data.visits.id
	assert_eq(slots.open(0), OK)
	var restarted := Journey.new(slots.store)
	assert_eq(restarted.load_scenario(), OK)
	slots.store.cut = "response"
	assert_eq(restarted.resume(), ERR_BUSY)
	assert_eq(restarted.report(), {})
	assert_eq(slots.open(0), OK)
	var restored := Journey.new(slots.store)
	assert_eq(restored.load_scenario(), OK)
	var rev := slots.store.rev
	assert_eq(restored.resume(), OK)
	assert_eq(restored.report().code, "SUCCESS")
	assert_eq(restored.report().attempt, 1)
	assert_eq(slots.store.data.visits.id, visit)
	assert_eq(slots.store.data.state.minute, 2400)
	assert_eq(slots.store.data.state.draft.selected, 2)
	assert_eq(slots.store.data.visits.history.size(), 1)
	assert_eq(restored.resume(), OK)
	assert_eq(slots.store.rev, rev)
	assert_eq(restored.prepare(draft, false), ERR_BUSY)
	assert_eq(slots.store.data.visits.traces.size(), 1)


func test_draft_and_trial_preserve_knowledge_without_time_cost() -> void:
	var partial := draft.duplicate(true)
	partial.steps = []
	partial.selected = -1
	assert_eq(journey.save_draft(partial), OK)
	var rev := slots.store.rev
	assert_eq(journey.save_draft(partial), OK)
	assert_eq(slots.store.rev, rev)
	assert_eq(slots.open(0), OK)
	journey = Journey.new(slots.store)
	assert_eq(journey.load_scenario(), OK)
	assert_eq(slots.store.data.state.draft, partial)
	assert_eq(journey.view.snapshot(), slots.store.data.state.knowledge)
	assert_eq(journey.prepare(draft, true), OK)
	assert_eq(journey.resume(), OK)
	assert_true(journey.report().dry)
	assert_eq(slots.store.data.state.minute, 960)
	assert_eq(slots.store.data.state.fatigue, 0)
	assert_eq(journey.save_draft(draft), OK)
	assert_eq(journey.report(), {})


func test_damaged_trace_keeps_report_and_settlement() -> void:
	assert_eq(journey.prepare(draft, false), OK)
	assert_eq(journey.resume(), OK)
	var trace: String = slots.store.data.visits.traces[0]
	var file := FileAccess.open(slots.store.path + "/traces/" + trace + ".json", FileAccess.WRITE)
	file.store_string("broken")
	file.close()
	assert_eq(slots.open(0), OK)
	journey = Journey.new(slots.store)
	assert_eq(journey.load_scenario(), OK)
	assert_eq(journey.report().code, "SUCCESS")
	assert_false(journey.report().has("track"))
	assert_eq(slots.store.data.state.minute, 2400)


func test_cuts_at_start_and_resolution_match_a_single_uninterrupted_visit() -> void:
	for point in ["before", "state", "visits", "ledger", "manifest", "previous", "current", "response"]:
		for resolving in [false, true]:
			legacy.directory = "user://cut_%s_%s" % [OS.get_process_id(), Time.get_ticks_usec()]
			slots = Slots.new(legacy)
			assert_eq(slots.open(0), OK)
			journey = Journey.new(slots.store)
			assert_eq(journey.load_scenario(), OK)
			if resolving:
				assert_eq(journey.prepare(draft, false), OK)
			slots.store.cut = point
			var result := journey.resume() if resolving else journey.prepare(draft, false)
			assert_ne(result, OK)
			assert_eq(slots.open(0), OK)
			var published: bool = point in ["current", "response"]
			var expected := "intent" if resolving else "draft"
			if published:
				expected = "revealed" if resolving else "intent"
			assert_eq(slots.store.data.visits.phase, expected, point)
			journey = Journey.new(slots.store)
			assert_eq(journey.load_scenario(), OK)
			if expected == "draft":
				assert_eq(journey.prepare(draft, false), OK)
			assert_eq(journey.resume(), OK)
			assert_eq(slots.store.data.visits.history.size(), 1)
			assert_eq(slots.store.data.state.minute, 2400)
			assert_eq(journey.report().attempt, 1)
			assert_eq(slots.store.rev, 3)


func test_restart_keeps_library_bonus_without_extending_twice() -> void:
	journey.view.notes.extend_library(960, journey.view.deadline)
	var knowledge := journey.view.snapshot()
	assert_true(knowledge.facts.f2.library_bonus_applied)
	assert_eq(journey.save_draft(draft), OK)
	assert_eq(slots.open(0), OK)
	journey = Journey.new(slots.store)
	assert_eq(journey.load_scenario(), OK)
	assert_eq(journey.view.snapshot(), knowledge)
	journey.view.notes.extend_library(960, journey.view.deadline)
	assert_eq(journey.view.snapshot(), knowledge)


func test_pending_visit_uses_only_committed_rules_before_and_after_restart() -> void:
	assert_eq(journey.prepare(draft, false), OK)
	var store := slots.store
	journey.scenario.rules.move = 11
	store.data.state.scenario.rules.move = 12
	store.cut = "ledger"
	assert_eq(journey.resume(), ERR_FILE_CANT_WRITE)
	var staged := store.disk.read(store.path + "/3/visits.json", false)
	assert_eq(staged.visits.history.back().report.tick, 90)
	assert_eq(slots.open(0), OK)
	var fresh := Journey.new(slots.store)
	assert_eq(fresh.load_scenario(), OK)
	assert_eq(fresh.resume(), OK)
	assert_eq_deep(slots.store.data.visits, staged.visits)
