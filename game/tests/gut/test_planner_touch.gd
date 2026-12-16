extends GutTest

const Screen = preload("res://ui/plan/planner.gd")
const Importer = preload("res://sim/input/scenario_import.gd")

var screen: Screen
var locale: String


func before_each() -> void:
	locale = TranslationServer.get_locale()
	var importer := Importer.new()
	assert_eq(importer.import_file("res://data/castles/m0.json"), [])
	screen = Screen.new()
	## Nad panelem GUT, który przechwytuje dotyk na warstwie 128.
	screen.layer = 129
	screen.setup(importer.knowledge_view())
	add_child_autofree(screen)


func after_each() -> void:
	TranslationServer.set_locale(locale)


func _tap(id: String) -> void:
	var button := screen.board.get_node(id) as Button
	var point := get_viewport().get_final_transform() * button.get_global_transform_with_canvas() * (button.size / 2)
	for down in [true, false]:
		var touch := InputEventScreenTouch.new()
		touch.position = point
		touch.pressed = down
		touch.window_id = get_window().get_window_id()
		Input.parse_input_event(touch)
		await get_tree().process_frame
		await get_tree().process_frame


func test_touch_entry_clock_and_wait() -> void:
	await get_tree().process_frame
	await _tap("Entry")
	assert_eq(screen.editor.entry, "south")
	await _tap("Time")
	assert_eq(screen.editor.start, 961)
	await _tap("Undo")
	assert_eq(screen.editor.start, 960)
	await _tap("Step0")
	await _tap("wait")
	assert_true(screen.waiting)
	if screen.waiting:
		await _tap("Adjust2")
		await _tap("Add")
		assert_eq(screen.editor.steps[1], ["wait", 11])
		assert_eq(screen.editor.result.forecast.end_s, 101)


func test_manual_route_in_both_languages_and_error_navigation() -> void:
	for lang in ["pl", "en"]:
		TranslationServer.set_locale(lang)
		await get_tree().process_frame
		await get_tree().process_frame
		await _tap("Clear")
		assert_eq(screen.board.get_node("take").text, "Zabierz" if lang == "pl" else "Take")
		for id in ["seal", "move", "use", "book", "move", "take", "east", "move", "exit"]:
			await _tap(id)
		assert_eq(screen.editor.result.errors, [])
		assert_eq(screen.editor.result.forecast.end_s, 90)
		assert_eq(screen.editor.result.forecast.warning, "")
		await _tap("Step1")
		await _tap("Earlier")
		assert_false(screen.editor.result.errors.is_empty())
		await _tap("Start")
		await _tap("Error")
		assert_eq(screen.editor.selected, 0)
		await _tap("Later")
		assert_eq(screen.editor.result.errors, [])
		await _tap("Delete")
		assert_eq(screen.editor.result.forecast.warning, "MISSING_STAMP")
		await _tap("Auto")
		assert_eq(screen.editor.steps.size(), 6)


func test_wait_blocks_background_and_page_shows_exit() -> void:
	await get_tree().process_frame
	await _tap("wait")
	await _tap("Clear")
	assert_eq(screen.editor.steps.size(), 6)
	await _tap("Cancel")
	assert_false(screen.waiting)
	await _tap("wait")
	await _tap("Add")
	await _tap("Next")
	assert_true(screen.board.has_node("Step6"))
	await _tap("Step6")
	assert_eq(screen.editor.selected, 6)
	await _tap("Delete")
	assert_eq(screen.editor.result.errors[0].code, "MISSING_EXIT")
	assert_true(screen.board.has_node("Step5"))
