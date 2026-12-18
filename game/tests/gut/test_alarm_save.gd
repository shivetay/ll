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


func test_unknown_traps_are_recorded_once_across_restart() -> void:
	assert_eq(run.apply(run.offer("MAP")), OK)
	var draft: Dictionary = run.journey.scenario.plan.duplicate(true)
	draft.entry = "south"
	draft.selected = 0
	draft.steps.insert(1, ["A08", "key"])
	draft.steps.insert(2, ["move", "passage"])
	draft.steps.insert(3, ["move", "seal"])
	var initial: Array = run.panel().notes
	for dry in [true, false]:
		assert_eq(run.journey.save_draft(draft), OK)
		assert_eq(run.journey.prepare(draft, dry), OK)
		run = Run.new()
		assert_eq(run.open(save), OK)
		if dry:
			assert_eq(run.panel().notes, initial)
		else:
			assert_eq(run.panel().notes, initial)
			assert_eq(Fake.complete(run.journey), OK)
			assert_eq(run.panel().wire, "PROOF")
			assert_eq(run.journey.report().discoveries, ["wire", "tile"])
			assert_eq(run.panel().notes.size(), initial.size() + 2)
	var received := run.panel()
	run = Run.new()
	assert_eq(run.open(save), OK)
	assert_eq_deep(run.panel(), received)


func test_disarming_known_wire_leaves_plate_active() -> void:
	assert_eq(run.apply(run.offer("FILE")), OK)
	assert_eq(run.apply(run.offer("MAP")), OK)
	data = run.journey.scenario.duplicate(true)
	data.plan.entry = "south"
	data.plan.steps = [["A11", "wire"], ["move", "seal"], ["A08", "key"], ["move", "passage"],
		["move", "seal"]] + data.plan.steps.slice(1)
	for seed_value in range(16):
		data.seed = "%016x" % seed_value
		var result := preload("res://sim/visit/heist.gd").execute(data, -1, run.panel().notes)
		if result.get("effects", {}).has("safe"):
			assert_eq(result.discoveries, ["tile"])
			assert_false(result.security.any(func(e): return e.kind == "WIRE"))
			return
	fail_test("A11")
