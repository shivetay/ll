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
	await _tap("Undo")
	assert_eq(screen.editor.selected, 6)
	assert_true(screen.board.has_node("Step6"))
	assert_eq(screen.page, 1)


func test_deadline_and_step_error_are_independently_visible() -> void:
	await get_tree().process_frame
	await _tap("Time")
	await _tap("use")
	await _tap("Start")
	assert_true(screen.board.has_node("Deadline"))
	assert_true(screen.board.has_node("Error"))
	if screen.board.has_node("Error"):
		await _tap("Error")
		assert_eq(screen.editor.selected, 0)
		await _tap("Delete")
		assert_true(screen.board.has_node("Deadline"))
		assert_false(screen.board.has_node("Error"))


func test_wait_cancel_and_android_back_discard_only_pending_value() -> void:
	await get_tree().process_frame
	await _tap("wait")
	await _tap("Adjust3")
	await _tap("Cancel")
	assert_eq(screen.delay, 10)
	await _tap("wait")
	await _tap("Adjust2")
	await _tap("Add")
	assert_eq(screen.delay, 11)
	await _tap("wait")
	await _tap("Adjust1")
	screen.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	assert_false(screen.waiting)
	assert_eq(screen.delay, 11)
	assert_eq(screen.editor.steps[0], ["wait", 11])


func test_wait_panel_is_opaque_and_shade_dims_background() -> void:
	await get_tree().process_frame
	await _tap("wait")
	var shade := screen.board.get_node_or_null("Shade") as ColorRect
	var panel := screen.board.get_node_or_null("WaitPanel") as ColorRect
	assert_not_null(shade)
	assert_not_null(panel)
	if shade and panel:
		assert_gte(shade.color.a, 0.75)
		assert_eq(panel.color.a, 1.0)
		for id in ["Adjust0", "Adjust3", "Cancel", "Add"]:
			assert_true(panel.get_rect().encloses(screen.board.get_node(id).get_rect()))


func test_small_safe_area_can_pan_from_button_without_adding_step() -> void:
	await get_tree().process_frame
	screen.layout_in(Rect2(0, 0, 1136, 640), 0.5)
	var transform := get_viewport().get_final_transform()
	var start := Vector2(840, 580)
	var touch := InputEventScreenTouch.new()
	touch.window_id = get_window().get_window_id()
	touch.position = transform * start
	touch.pressed = true
	Input.parse_input_event(touch)
	await get_tree().process_frame
	var drag := InputEventScreenDrag.new()
	drag.window_id = touch.window_id
	drag.position = transform * (start - Vector2(80, 60))
	drag.relative = drag.position - touch.position
	Input.parse_input_event(drag)
	await get_tree().process_frame
	touch.position = drag.position
	touch.pressed = false
	Input.parse_input_event(touch)
	await get_tree().process_frame
	await get_tree().process_frame
	assert_true(screen.board.position.is_equal_approx(Vector2(-144, -80)))
	assert_eq(screen.editor.steps.size(), 6)
	await _tap("take")
	assert_eq(screen.editor.steps.size(), 7)


func test_trial_report_and_edit_copy_by_touch() -> void:
	var importer := Importer.new()
	assert_eq(importer.import_file("res://data/castles/m0.json"), [])
	var session := preload("res://sim/visit/heist_session.gd").new(importer.snapshot())
	await get_tree().process_frame
	assert_true(screen.board.has_node("Trial"))
	if not screen.board.has_node("Trial"):
		return
	screen.visit_requested.connect(func(draft: Dictionary, dry: bool, operation_id: int) -> void:
		screen.show_report(session.play(draft, dry, operation_id), session.copy_plan()))
	await _tap("Step1")
	await _tap("Delete")
	await _tap("Trial")
	assert_eq(session.replay().code, "MISSING_STAMP")
	assert_true(session.replay().dry)
	await _tap("EditCopy")
	await _tap("Step0")
	await _tap("use")
	await _tap("Execute")
	assert_eq(session.replay().code, "SUCCESS")
	assert_eq(session.replay().tick, 90)
	assert_false(session.replay().dry)
	await _tap("EditCopy")
	await _tap("wait")
	await _tap("Add")
	await _tap("Trial")
	await _tap("ReportNext")
	assert_true(screen.board.has_node("ReportPrev"))
	await _tap("ReportPrev")
	assert_eq(session.replay().attempt, 3)
	await _tap("EditCopy")
	await _tap("Clear")
	assert_eq(session.copy_plan().steps.size(), 7)
	assert_false(screen.board.has_node("Execute"))


func test_double_tap_starts_one_visit_then_edit_allows_another() -> void:
	var importer := Importer.new()
	assert_eq(importer.import_file("res://data/castles/m0.json"), [])
	var session := preload("res://sim/visit/heist_session.gd").new(importer.snapshot())
	screen.visit_requested.connect(func(draft: Dictionary, dry: bool, operation_id: int) -> void:
		screen.show_report(session.play(draft, dry, operation_id), session.copy_plan()))
	await get_tree().process_frame
	var button := screen.board.get_node("Execute") as Button
	var transform := get_viewport().get_final_transform() * button.get_global_transform_with_canvas()
	for down in [true, false, true, false]:
		var event := InputEventScreenTouch.new()
		event.window_id = get_window().get_window_id()
		event.position = transform * (button.size / 2)
		event.pressed = down
		Input.parse_input_event(event)
	await get_tree().process_frame
	await get_tree().process_frame
	assert_eq(session.replay().attempt, 1)
	await _tap("EditCopy")
	await _tap("Execute")
	assert_eq(session.replay().attempt, 2)
