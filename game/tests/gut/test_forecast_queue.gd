extends GutTest

const Importer = preload("res://sim/input/scenario_import.gd")
const Castle = preload("res://sim/map/castle.gd")
const Queue = preload("res://core/plan_forecast.gd")
const Editor = preload("res://sim/plan/plan_editor.gd")
var queue: Queue
var view: RefCounted
var plan: Dictionary


func before_each() -> void:
	var importer := Importer.new()
	assert_eq(importer.import_file("res://data/castles/m1.json"), [])
	var data := importer.snapshot()
	data.location.patrol_version = 1
	view = Castle.project(data)
	plan = data.plan
	plan.backup = Editor.new(view).backup
	queue = Queue.new()


func after_each() -> void:
	queue.close()


func test_debounce_and_late_result_after_edit() -> void:
	queue.update(view, plan, true, 10)
	queue.poll(309)
	assert_eq(queue._task, -1)
	queue.poll(310)
	assert_gte(queue._task, 0)
	plan.steps[0] = ["move", "west"]
	queue.update(view, plan, false, 311)
	var limit := Time.get_ticks_msec() + 5000
	while queue._task >= 0 and Time.get_ticks_msec() < limit:
		queue.poll(900)
		await get_tree().process_frame
	assert_eq(queue._task, -1)
	assert_eq(queue._current, [])
	assert_eq(queue.summary, {})


func test_version_includes_knowledge_time_load_fatigue_heat_and_backup() -> void:
	queue.update(view, plan, true, 0)
	plan.selected = 0
	queue.update(view, plan, true, 1)
	assert_eq(queue.version, 1)
	for key in ["fatigue", "heat_band", "load", "bonus", "hypothesis"]:
		var old := queue.version
		view.rules[key] = 50
		queue.update(view, plan, true, 10)
		assert_eq(queue.version, old + 1)
	plan.backup.stance = "bold"
	queue.update(view, plan, true, 20)
	plan.start_min += 1
	queue.update(view, plan, true, 30)
	view.revision += 1
	queue.update(view, plan, true, 40)
	assert_eq(queue.version, 9)


func test_pinned_loadout_stays_independent_of_current_purse_and_items() -> void:
	plan.bag = preload("res://sim/plan/loadout.gd").EMPTY.duplicate()
	queue.update(view, plan, true, 0)
	queue.pin(1)
	var pinned := queue.version
	plan.bag.gold = 20
	queue.update(view, plan, true, 2)
	plan.bag.lure = 1
	queue.update(view, plan, true, 3)
	assert_eq(queue.version, pinned + 2)
	assert_eq(queue.pinned.bag.gold, 0)
	assert_eq(queue.pinned.bag.lure, 0)
