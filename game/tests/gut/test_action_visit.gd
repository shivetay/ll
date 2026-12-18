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


func test_trial_intent_resume_and_replay_charge_only_once() -> void:
	var draft: Dictionary = data.plan
	draft.selected = 1
	draft.steps = [["A01", "shift"], ["move", "bell"], ["A06", "offer"]] + draft.steps
	assert_eq(run.journey.save_draft(draft), OK)
	assert_eq(run.journey.prepare(draft, true), OK)
	assert_eq(run.journey.resume(), OK)
	assert_eq(run.panel().gold, 120)
	assert_eq(run.panel().now, 960)
	assert_eq(run.journey.save_draft(draft), OK)
	assert_eq(run.journey.prepare(draft, false), OK)
	run = Run.new()
	assert_eq(run.open(save), OK)
	assert_eq(Fake.complete(run.journey), OK)
	assert_eq(run.panel().gold, 100)
	var report := run.journey.report()
	assert_true(report.timeline[2].has("roll"))
	assert_eq(report.timeline[2].amount, 20)
	assert_eq(report.timeline[2].chance, 5000)
	assert_eq(run.journey.resume(), OK)
	run = Run.new()
	assert_eq(run.open(save), OK)
	assert_eq(run.panel().gold, 100)
	assert_eq_deep(run.journey.report(), report)
	assert_true(run.complete())


func test_interruption_keeps_cost_not_effect_and_no_partial_loot() -> void:
	data.plan.steps = [["move", "bell"], ["A04", "lure"]] + data.plan.steps
	var interrupted := Heist.execute(data, 4)
	assert_eq(interrupted.code, "RETREAT")
	assert_eq(interrupted.decisions[0].reason, "DETECTED")
	assert_eq(interrupted.kit.lure, 0)
	assert_false(interrupted.effects.has("lure"))
	assert_eq(interrupted.unfinished.action, "A04")
	assert_eq(interrupted.timeline.size(), 2)
	assert_eq(interrupted.timeline.back().target, "east")
	data.plan.steps = [["wait", 60]] + data.plan.steps.slice(2)
	var loot := Heist.execute(data, 80)
	assert_eq(loot.code, "RETREAT")
	assert_eq(loot.decisions[0].reason, "DETECTED")
	assert_eq(loot.unfinished.action, "A13")
	assert_false(loot.effects.has("ledger"))
	assert_eq(loot.kit.mass, 0)


func test_same_seed_same_trace_and_no_knowledge_leak() -> void:
	data.plan.steps.push_front(["A03", "bell"])
	var a := Heist.execute(data)
	var b := Heist.execute(data)
	assert_eq(a.digest, b.digest)
	assert_eq(a.timeline[0].roll, b.timeline[0].roll)
	var before := Castle.project(data)
	data.location.grid[0] = "#######"
	data.location.objects[2].point = "loft"
	var after := Castle.project(data)
	assert_eq_deep(Editor.new(before).result, Editor.new(after).result)
	assert_false(Actions.new(before, "south", 960).visible("A11"))
	assert_false(Actions.new(after, "south", 960).visible("A11"))
	assert_eq(run.apply(run.offer("FILE")), OK)
	assert_true(Actions.new(run.journey.view, "south", 960).visible("A11"))


func test_zero_duration_steps_and_strict_window() -> void:
	var editor := Editor.new(run.journey.view)
	for i in 9:
		editor.insert_step(["wait", 179])
	editor.insert_step(["wait", 112])
	assert_eq(editor.result.forecast.end_s, 605)
	assert_eq(editor.result.forecast.warning, "B_FORCED")
	editor.insert_step(["wait", 1])
	assert_eq(editor.result.errors[0].code, "WINDOW_CLOSED")
	data.plan.steps = [["wait", 60], ["A01", "shift"], ["move", "bell"], ["A10", "torch"], ["A10", "torch"]] + data.plan.steps
	var result := Heist.execute(data)
	assert_eq(result.code, "SUCCESS")
	assert_true(result.timeline[4].skip)
	assert_eq(result.timeline[4].start_s, result.timeline[5].start_s)
	assert_eq(result.active, 78)


func test_previous_m1_snapshot_keeps_180_seconds_and_old_commands() -> void:
	var next := run.slots.store.snapshot()
	var old: Dictionary = next.state.scenario
	old.location.erase("patrol_version")
	old.contract.window_s[1] = 180
	old.location.guards[1].shift[1] = 180
	old.plan.steps[3] = ["take", "ledger"]
	old.plan.steps[5] = ["exit", "east"]
	next.state.knowledge = Castle.project(old).snapshot()
	next.state.draft = old.plan.duplicate(true)
	next.state.draft.selected = 2
	assert_eq(run.slots.store.commit(next.ledger.seq + 1, {"old": true}, next, {}), OK)
	run = Run.new()
	assert_eq(run.open(save), OK)
	assert_eq(run.journey.view.window, [0, 180])
	assert_eq(run.journey.prepare(run.slots.store.data.state.draft, false), OK)
	assert_eq(run.journey.resume(), OK)
	assert_eq(run.journey.report().tick, 90)
	assert_eq(run.restart(), OK)
	assert_eq(run.journey.view.window, [0, 1800])


func test_all_card_ids_round_trip_in_an_unfinished_draft() -> void:
	var draft: Dictionary = data.plan
	draft.selected = 0
	draft.steps = [["A01", 965], ["A02", "shift"], ["A03", "bell"], ["A04", "lure"],
		["A05", "sleep"], ["A06", "offer"], ["A07", "stun"], ["A08", "pick"],
		["A09", "rope"], ["A10", "torch"], ["A11", "wire"], ["A12", "bypass"],
		["A13", "ledger"], ["A14", "vertical"]]
	assert_eq(run.apply(run.offer("FILE")), OK)
	assert_eq(run.journey.save_draft(draft), OK)
	run = Run.new()
	assert_eq(run.open(save), OK)
	assert_eq_deep(run.slots.store.data.state.draft.steps, draft.steps)
	assert_ne(run.journey.prepare(draft, false), OK)
	assert_eq(run.panel().gold, 106)
