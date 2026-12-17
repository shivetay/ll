extends GutTest

const Boot = preload("res://ui/boot/boot.tscn")
var original: String
var lang: String
var boot: Control


func before_each() -> void:
	original = SaveService.directory
	lang = TranslationServer.get_locale()
	SaveService.directory = "user://deck_%s_%s" % [OS.get_process_id(), Time.get_ticks_usec()]
	boot = Boot.instantiate()
	add_child_autofree(boot)
	boot._open_recon()


func after_each() -> void:
	SaveService.directory = original
	TranslationServer.set_locale(lang)


func _tap(id: String) -> void:
	boot.screen.board.get_node(id).pressed.emit()
	await get_tree().process_frame


func _find(id: String) -> bool:
	if boot.screen.board.has_node("OpenDeck"):
		await _tap("OpenDeck")
	for i in 6:
		if boot.screen.board.has_node(id):
			return true
		await _tap("DeckNext")
	return false


func test_both_languages_and_blocked_details() -> void:
	assert_eq(boot.notebook.run.apply(boot.notebook.run.offer("FILE")), OK)
	boot._open_plan(true)
	for locale in ["pl", "en"]:
		TranslationServer.set_locale(locale)
		await get_tree().process_frame
		for i in range(1, 15):
			var id := "A%02d" % i
			assert_true(await _find(id), id)
			await _tap(id)
			var buttons: Array[Rect2] = []
			for item in boot.screen.board.get_children():
				if item is Label or item is Button:
					assert_false(item.text.contains("PLAN_") or item.text.contains("REC_"), item.text)
					assert_true(Rect2(0, 0, 1280, 720).encloses(item.get_rect()), item.text)
				if item is Button:
					var box: Rect2 = item.get_rect()
					assert_gte(minf(box.size.x, box.size.y), 96.0)
					for other in buttons:
						assert_false(box.grow(16).intersects(other))
					buttons.append(box)
			if id == "A08":
				assert_false(boot.screen.board.has_node("AddCard"))
				assert_true(boot.screen.board.get_children().any(func(n):
					return n is Label and n.text == tr("PLAN_AT_seal")))
			await _tap("CancelCard")
	assert_eq(boot.screen.editor.steps.size(), 6)


func test_variant_undo_and_context_hidden_until_proof() -> void:
	boot._open_plan(true)
	assert_false(await _find("A11"))
	await _tap("Step0")
	assert_true(await _find("A08"))
	await _tap("A08")
	await _tap("Variant")
	await _tap("Variant")
	await _tap("AddCard")
	assert_eq(boot.screen.editor.steps[1], ["A08", "pick"])
	assert_eq(boot.screen.editor.result.forecast.remaining.tool, 1)
	await _tap("Step1")
	await _tap("Variant")
	await _tap("AddCard")
	assert_eq(boot.screen.editor.steps[1], ["A08", "key"])
	assert_eq(boot.screen.editor.steps.size(), 7)
	assert_eq(boot.screen.editor.result.forecast.remaining.tool, 0)
	assert_eq(boot.screen.editor.options(1, true).state.kit.tool, 2)
	await _tap("Undo")
	assert_eq(boot.screen.editor.steps[1], ["A08", "pick"])
	await _tap("Undo")
	assert_eq(boot.screen.editor.result.forecast.remaining.tool, 0)
	assert_eq(boot.screen.editor.options(1, true).state.kit.tool, 2)
	assert_eq(boot.screen.editor.result.forecast.end_s, 76)


func test_wait_until_clock_and_cancel_edit() -> void:
	boot._open_plan(true)
	assert_true(await _find("A01"))
	for id in ["A01", "Variant", "Variant", "More", "AddCard"]:
		await _tap(id)
	assert_eq(boot.screen.editor.steps[0], ["A01", 966])
	assert_eq(boot.screen.editor.result.forecast.end_s, 436)
	for id in ["Step0", "Less", "CancelCard"]:
		await _tap(id)
	assert_eq(boot.screen.editor.steps[0], ["A01", 966])


func test_movement_names_on_timeline_report_and_replay() -> void:
	boot._open_plan(true)
	var screen: CanvasLayer = boot.screen
	for locale in ["pl", "en"]:
		TranslationServer.set_locale(locale)
		await get_tree().process_frame
		for verb in ["move", "run", "A03"]:
			var title := tr("PLAN_" + verb)
			assert_true(screen._step_name([verb, "book"]).begins_with(title))
			var route := preload("res://ui/castle/route_preview.gd").new()
			add_child_autofree(route)
			route.setup({"track": [[0, 0, 1], [2, 1, 1]], "timeline": [
				{"action": verb, "target": "book", "start_s": 0, "end_s": 2}],
				"tick": 2, "code": "SUCCESS"}, 10)
			route.seek(1.0)
			assert_true(route.clock.text.contains(title), route.clock.text)


func test_timeout_points_to_step_and_keeps_dry_trial() -> void:
	boot._open_plan(true)
	assert_true(await _find("A01"))
	for id in ["A01", "Variant", "AddCard"]:
		await _tap(id)
	var board: Control = boot.screen.board
	assert_false(board.has_node("Execute"))
	assert_true(board.has_node("Trial"))
	assert_true(board.get_node("Error").text.contains(tr("PLAN_STEP") % 1))
	assert_true(board.get_node("Error").text.contains(tr("PLAN_TIMEOUT")))
	assert_eq(boot.notebook.run.journey.prepare(boot.screen.draft(), false), ERR_INVALID_DATA)
	await _tap("Trial")
	assert_eq(boot.screen._report.code, "TIMEOUT")
	assert_eq(boot.screen._report.tick, 30)
	assert_eq(boot.notebook.run.panel().now, 960)
