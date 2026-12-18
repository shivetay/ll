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


func _draft() -> Dictionary:
	var draft: Dictionary = data.plan.duplicate(true)
	draft.selected = 0
	draft.steps = [["A01", "shift"], ["move", "bell"], ["A06", "offer"]] + draft.steps
	draft.bag = {"tool": 0, "lure": 0, "sleep": 0, "rope": 0, "key": 0, "gold": 24}
	return draft


func test_missing_gold_blocks_start_but_not_saving() -> void:
	var draft := _draft()
	draft.bag.gold = 19
	assert_eq(run.journey.save_draft(draft), OK)
	assert_eq(run.journey.prepare(draft, false), ERR_INVALID_DATA)
	assert_eq(run.slots.store.data.visits.phase, "draft")
	assert_eq(run.panel().gold, 120)


func test_reserved_purse_survives_restart_and_settles_once() -> void:
	var draft := _draft()
	assert_eq(run.journey.prepare(draft, false), OK)
	draft.bag.gold = 1
	assert_eq(run.journey.save_draft(draft), ERR_BUSY)
	assert_eq(run.slots.store.data.state.draft.bag.gold, 24)
	run = Run.new()
	assert_eq(run.open(save), OK)
	assert_eq(Fake.complete(run.journey), OK)
	var report := run.journey.report()
	assert_eq(report.kit.get("spent"), 20)
	assert_eq(report.kit.get("refund"), 4)
	assert_eq(report.kit.tool, 0)
	assert_eq(run.panel().gold, 100)
	assert_eq(run.journey.resume(), OK)
	assert_eq(run.panel().gold, 100)
	assert_eq(run.slots.store.data.visits.attempt, 1)


func test_intent_from_before_bags_resumes_with_original_inventory() -> void:
	var store := run.slots.store
	var next := store.snapshot()
	next.state.draft = _draft()
	next.state.draft.erase("bag")
	var seq: int = next.ledger.seq + 1
	var id := "%s-%d-%d" % [store.id, store.generation, seq]
	next.visits.merge({"phase": "intent", "id": id, "op_id": seq, "dry": false,
		"seed": data.seed, "reserved": [], "versions": store.VERSION}, true)
	assert_eq(store.commit(seq, {"start": id}, next, {}), OK)
	run = Run.new()
	assert_eq(run.open(save), OK)
	var report := run.journey.report()
	assert_eq(report.kit.tool, 2)
	assert_false(report.kit.has("refund"))
	assert_eq(run.panel().gold, 100)


func test_reject_invented_stock_and_overdrawn_purse() -> void:
	var draft := _draft()
	draft.bag.tool = 4
	assert_eq(run.journey.save_draft(draft), ERR_INVALID_DATA)
	draft.bag.tool = 0
	draft.bag.gold = 121
	assert_eq(run.journey.prepare(draft, false), ERR_INVALID_DATA)
	draft.bag.gold = 20
	assert_eq(run.journey.prepare(draft, false), OK)
	assert_false(run.offer("FILE").allowed)
	assert_eq(run.slots.store.data.visits.reserved, [draft.bag])
	assert_eq(run.journey.resume(), OK)
	assert_eq(Fake.complete(run.journey), OK)
	assert_eq(run.journey.report().kit.refund, 0)
	assert_eq(run.slots.store.data.visits.reserved, [])
