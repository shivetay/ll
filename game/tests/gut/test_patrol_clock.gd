extends GutTest

const Importer = preload("res://sim/input/scenario_import.gd")
const Castle = preload("res://sim/map/castle.gd")
const Heist = preload("res://sim/visit/heist.gd")
var data: Dictionary


func before_each() -> void:
	var importer := Importer.new()
	assert_eq(importer.import_file("res://data/castles/m1.json"), [])
	data = importer.snapshot()


func test_clock_and_actual_patrol_agree_across_handover() -> void:
	data.location.patrol_version = 1
	data.world.minute = 1020
	for minute in [1020, 1021, 1139, 1140, 1440]:
		data.plan.start_min = minute
		var guards := preload("res://sim/ai/guard_visit.gd").new()
		assert_eq(guards.prepare(data), OK)
		var editor := preload("res://sim/plan/plan_editor.gd").new(Castle.project(data))
		editor.choose("west", minute)
		var state = editor.context(0).state
		assert_eq(state.quote(["A02", "shift"]).end_s, guards.schedule.choice.boundary)
		var seen := 0
		for t in 185:
			guards.advance([])
			var point: String = editor.patrol_at(t)
			if point != "":
				seen += 1
				var pair: Array = data.location.points[point]
				assert_eq(guards.positions[guards.schedule.active(t)[0]], Vector2i(pair[0], pair[1]))
		assert_gt(seen, 0)


func test_only_scouted_routes_warn_and_redo_recomputes_conflicts() -> void:
	const Editor = preload("res://sim/plan/plan_editor.gd")
	data.location.patrol_version = 1
	var hidden := Editor.new(Castle.project(data))
	hidden.choose("west", 1020)
	assert_eq(hidden.conflicts, {})
	data.world.minute = 1020
	var editor := Editor.new(Castle.project(data))
	assert_true(editor.conflicts.has(0))
	editor.choose("west", 1080)
	assert_false(editor.conflicts.has(0))
	editor.undo()
	assert_true(editor.conflicts.has(0))
	editor.redo()
	assert_eq(editor.start, 1080)
	editor.undo()
	editor.clear_steps()
	editor.redo()
	assert_eq(editor.steps, [])
	data.location.erase("patrol_version")
	var legacy := Editor.new(Castle.project(data))
	assert_eq(legacy.patrol_at(0), "")
	assert_eq(legacy.context(0).state.quote(["A02", "shift"]).end_s, 60)


func test_new_profile_requires_supported_clock_and_patrol_points() -> void:
	var importer := Importer.new()
	data.location.patrol_version = 1
	assert_eq(importer.import_text(JSON.stringify(data), "clock"), [])
	data.location.patrol_version = 2
	assert_false(importer.import_text(JSON.stringify(data), "clock").is_empty())
	data.location.patrol_version = 1
	data.location.points.erase("book")
	assert_false(importer.import_text(JSON.stringify(data), "clock").is_empty())


func test_both_variants_repeat_the_same_visit_after_hour_change() -> void:
	data.world.minute = 1680
	data.location.patrol_version = 1
	data.plan.start_min = 1740
	for courtyard in [false, true]:
		if courtyard:
			data.location.courtyard = 1
		var trial := Heist.rehearse(Castle.project(data), data.plan)
		assert_eq(trial.code, "SUCCESS")
		var result := Heist.execute(data)
		assert_ne(result.code, "INVALID")
		assert_eq_deep(result, Heist.execute(data))
		assert_eq(result.return_min, 3180)


func test_fast_run_warns_even_when_final_cell_is_clear() -> void:
	data.world.minute = 1020
	data.location.patrol_version = 1
	var editor := preload("res://sim/plan/plan_editor.gd").new(Castle.project(data))
	editor.clear_steps()
	editor.insert_step(["run", "seal"])
	assert_eq(editor.conflicts[0], {"point": "bell", "tick": 1})
