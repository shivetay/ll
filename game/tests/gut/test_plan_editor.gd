extends GutTest

const Importer = preload("res://sim/input/scenario_import.gd")
const Editor = preload("res://sim/plan/plan_editor.gd")

var editor: Editor


func before_each() -> void:
	var importer := Importer.new()
	assert_eq(importer.import_file("res://data/castles/m0.json"), [])
	editor = Editor.new(importer.knowledge_view())


func test_auto_route_uses_both_entries_and_checks_return() -> void:
	assert_eq(editor.steps.size(), 6)
	assert_eq(editor.result.forecast.end_s, 90)
	editor.choose("south", 961)
	assert_eq(editor.result.errors[0].code, "DEADLINE")
	editor.choose("south", 960)
	assert_eq(editor.result.trial[0].cells[0], [1, 2])
	assert_eq(editor.result.forecast.return_min, 2400)
	editor.undo()
	assert_eq(editor.start, 961)


func test_wait_window_reorder_remove_and_restore() -> void:
	editor.insert_step(["wait", 89])
	assert_eq(editor.result.forecast.end_s, 179)
	editor.insert_step(["wait", 1])
	assert_eq(editor.result.errors[0].code, "WINDOW_CLOSED")
	editor.undo()
	editor.remove_step()
	assert_eq(editor.result.forecast.end_s, 90)
	editor.selected = 1
	editor.shift(-1)
	assert_eq(editor.result.errors[0].path, "/plan/steps/0/1")
	editor.undo()
	editor.remove_step()
	assert_eq(editor.result.forecast.warning, "MISSING_STAMP")
	editor.auto_route()
	assert_eq(editor.result.forecast.warning, "")


func test_manual_draft_shows_valid_prefix_and_no_stale_forecast() -> void:
	editor.clear_steps()
	editor.insert_step(["move", "book"])
	assert_eq(editor.result.errors[0].code, "MISSING_EXIT")
	assert_eq(editor.result.trial[0].end_s, 50)
	editor.insert_step(["use", "desk"])
	assert_eq(editor.result.trial.size(), 1)
	assert_false(editor.result.has("forecast"))
	editor.undo()
	editor.insert_step(["take", "ledger"])
	editor.insert_step(["move", "east"])
	editor.insert_step(["exit", "east"])
	assert_eq(editor.result.forecast.end_s, 80)
