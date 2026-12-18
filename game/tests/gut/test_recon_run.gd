extends GutTest

const Fake = preload("countdown_clock.gd")

const Run = preload("res://core/offline/recon_run.gd")
const Save = preload("res://core/save_service.gd")
const Slots = preload("res://core/offline/slots.gd")
var source: Save
var run: Run


func before_each() -> void:
	source = Save.new()
	source.directory = "user://recon_%s_%s" % [OS.get_process_id(), Time.get_ticks_usec()]
	run = Run.new()
	assert_eq(run.open(source), OK)


func after_each() -> void:
	source.free()


func test_client_can_skip_scout_and_m0_remains_separate() -> void:
	var original := Slots.new(source)
	assert_eq(original.open(0), OK)
	var draft: Dictionary = run.journey.scenario.plan.duplicate(true)
	draft.selected = -1
	assert_eq(run.panel().gold, 120)
	assert_eq(run.panel().deadline - run.panel().now, 2880)
	assert_eq(run.journey.prepare(draft, false), OK)
	assert_eq(run.journey.resume(), OK)
	assert_eq(Fake.complete(run.journey), OK)
	assert_eq(run.journey.report().code, "SUCCESS")
	assert_eq(original.open(0), OK)
	assert_eq(original.store.data.state.profile.gold, 0)
	assert_eq(original.store.rev, 1)


func test_purchase_retry_restart_and_hidden_world() -> void:
	var quote := run.offer("MAP")
	var before := run.panel()
	run.journey.scenario.location.grid[0] = "#######"
	assert_eq_deep(run.panel(), before)
	assert_eq_deep(run.offer("MAP"), quote)
	assert_eq(run.apply(quote), OK)
	assert_eq(run.panel().gold, 99)
	assert_eq(run.panel().now, 960)
	assert_eq(run.panel().fatigue, 0)
	assert_eq(run.panel().rows, ["##.##.#", ".......", "#.##.##"])
	run = Run.new()
	assert_eq(run.open(source), OK)
	assert_eq(run.apply(quote), OK)
	assert_eq(run.panel().gold, 99)
	assert_eq(run.offer("MAP").price, 0)
	assert_ne(run.apply(run.offer("MAP")), OK)


func test_scout_and_deadline_keep_plan_and_new_projection() -> void:
	var draft: Dictionary = run.journey.scenario.plan.duplicate(true)
	draft.selected = 2
	assert_eq(run.journey.save_draft(draft), OK)
	var first := run.trip(["south"], 0, 60)
	assert_eq(run.apply(first), OK)
	assert_eq(run.panel().rows, ["##?##?#", ".......", "#.##.##"])
	assert_eq(run.panel().wire, "PROOF")
	assert_eq(run.offer("MAP").price, 14)
	assert_eq(run.apply(first), OK)
	assert_eq(run.panel().now, 1680)
	assert_eq(run.apply(run.trip(["bell"], 0, 60)), OK)
	run = Run.new()
	assert_eq(run.open(source), OK)
	assert_eq(run.panel().now, 2400)
	assert_eq(run.panel().fatigue, 12)
	assert_eq(run.panel().gold, 120)
	assert_eq(run.panel().rows, run.journey.view.rows)
	assert_eq(run.journey.store.data.state.draft.selected, 2)
	assert_false(run.trip(["book"], 0, 60).allowed)
	assert_ne(run.apply(run.trip(["book"], 0, 60)), OK)
	assert_eq(run.journey.prepare(run.journey.store.data.state.draft, false), OK)
	assert_eq(run.journey.resume(), OK)
	assert_eq(Fake.complete(run.journey), OK)
	assert_eq(run.journey.report().return_min, 3840)
	assert_eq(run.journey.report().fatigue, 28)


func test_missing_wire_does_not_change_quote_or_charge_for_false_proof() -> void:
	var state: Dictionary = run.slots.store.data.state
	state.scenario = preload("res://addons/ll_levels/level.gd").template()
	var quote := run.offer("FILE")
	assert_true(quote.allowed)
	var before := run.panel()
	state.scenario.location.objects.remove_at(3)
	assert_eq_deep(run.offer("FILE"), quote)
	assert_eq(run.apply(quote), ERR_INVALID_DATA)
	assert_eq_deep(run.panel(), before)


func test_failed_commit_stale_quote_and_lost_acknowledgement() -> void:
	var quote := run.offer("FILE")
	var prior := run.panel()
	run.journey.store.cut = "previous"
	assert_ne(run.apply(quote), OK)
	assert_eq_deep(run.panel(), prior)
	run.journey.store.cut = "response"
	assert_eq(run.apply(quote), ERR_BUSY)
	run = Run.new()
	assert_eq(run.open(source), OK)
	assert_eq(run.apply(quote), OK)
	assert_eq(run.panel().gold, 106)
	var changed := quote.duplicate()
	changed.price = 1
	assert_eq(run.apply(changed), ERR_ALREADY_EXISTS)
	assert_eq(run.panel().gold, 106)


func test_dispute_document_and_no_second_payment_after_reload() -> void:
	var rumour := run.offer("RUMOUR")
	assert_eq(run.apply(rumour), OK)
	assert_eq(run.panel().wire, "DISPUTE")
	var snapshot := run.panel()
	run = Run.new()
	assert_eq(run.open(source), OK)
	assert_eq_deep(run.panel(), snapshot)
	assert_eq(run.offer("RUMOUR").price, 0)
	assert_eq(run.apply(run.offer("FILE")), OK)
	assert_eq(run.panel().wire, "PROOF")
	assert_eq(run.panel().gold, 99)
	assert_eq(run.panel().rows, snapshot.rows)
	assert_eq(run.panel().notes.size(), 4)


func test_price_change_requires_new_confirmation() -> void:
	var store := run.journey.store
	var change := store.snapshot()
	change.state.profile.heat = 49
	assert_eq(store.commit(change.ledger.seq + 1, {"heat": 49}, change, {}), OK)
	var old := run.offer("FILE")
	assert_eq(old.price, 16)
	change = store.snapshot()
	change.state.profile.heat = 50
	assert_eq(store.commit(change.ledger.seq + 1, {"heat": 50}, change, {}), OK)
	assert_ne(run.apply(old), OK)
	assert_eq(run.panel().gold, 120)
	assert_eq(run.offer("FILE").price, 28)


func test_missed_event_does_not_confirm_or_disclose_the_schedule() -> void:
	var trip := run.trip(["south"], 270, 60)
	assert_eq(run.apply(trip), OK)
	assert_eq(run.panel().wire, "EXPIRED")
	assert_eq(run.panel().trace[0].found, 1)
	assert_false(JSON.stringify(run.panel()).contains("event"))
	assert_false(JSON.stringify(run.panel()).contains("SOUTH"))
	assert_eq(run.panel().rows[0], "##?##?#")


func test_invalid_request_and_duplicate_observation_do_not_create_facts() -> void:
	var malformed := run.trip(["south"], 0, 60)
	malformed.erase("wait")
	assert_eq(run.apply(malformed), ERR_INVALID_PARAMETER)
	assert_false(run.trip([5], 0, 60).allowed)
	assert_eq(run.panel().now, 960)
	assert_eq(run.apply(run.trip(["south"], 0, 60)), OK)
	var notes: Array = run.panel().notes
	assert_eq(run.apply(run.trip(["south"], 0, 60)), OK)
	assert_eq_deep(run.panel().notes, notes)
	assert_eq(run.panel().trace[0].found, 0)


func test_same_scenario_produces_identical_trace_and_notes() -> void:
	var second := Run.new()
	var separate := Save.new()
	separate.directory = source.directory + "_other"
	assert_eq(second.open(separate), OK)
	for current: Run in [run, second]:
		assert_eq(current.apply(current.offer("RUMOUR")), OK)
		assert_eq(current.apply(current.trip(["south", "bell"], 0, 60)), OK)
	assert_eq_deep(run.panel(), second.panel())
	assert_eq(run.panel().trace.size(), 2)
	separate.free()


func test_invalid_schedule_or_cell_is_rejected() -> void:
	var state: Dictionary = run.journey.store.snapshot().state
	state.config.event.period = 0
	assert_false(Run.Recon.valid_config(state.config, state.scenario))
	state.config.event.period = 720
	state.config.sites.bell.cell = [999, 0]
	assert_false(Run.Recon.valid_config(state.config, state.scenario))
