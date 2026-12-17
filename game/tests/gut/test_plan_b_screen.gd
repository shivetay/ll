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


func test_rule_undo_stance_and_dry_report() -> void:
	boot._open_plan(true)
	var board: Control = boot.screen.board
	boot.screen.editor.insert_step(["A01", "limit"])
	boot.screen._refresh()
	for locale in ["pl", "en"]:
		TranslationServer.set_locale(locale)
		await get_tree().process_frame
		await _tap("PlanB")
		var buttons: Array[Rect2] = []
		for child in board.get_children():
			if child is Button or child is Label:
				assert_false(child.text.contains("PLAN_"), child.text)
				assert_true(Rect2(0, 0, 1280, 720).encloses(child.get_rect()), child.text)
			if child is Button:
				var box: Rect2 = child.get_rect()
				assert_gte(minf(box.size.x, box.size.y), 96.0)
				for other in buttons:
					assert_false(box.grow(16).intersects(other))
				buttons.append(box)
		await _tap("BClose")
	await _tap("PlanB")
	await _tap("Stance")
	await _tap("BNext")
	await _tap("BSave")
	assert_eq(boot.screen.draft().backup.stance, "bold")
	assert_eq(boot.screen.draft().backup.rules[0].action, ["A01", "shift"])
	assert_true(board.has_node("Execute"))
	await _tap("Undo")
	assert_false(board.has_node("Execute"))
	await _tap("PlanB")
	await _tap("BNext")
	await _tap("BSave")
	await _tap("Trial")
	assert_eq(boot.notebook.run.journey.report().code, "SUCCESS")
	assert_true(board.get_children().any(func(n): return n is Label and n.text.contains(tr("PLAN_TIMEOUT"))))
	await _tap("EditCopy")
	assert_false(boot.screen.editor.context(1).blocked)
	assert_eq(boot.screen.editor.context(1).state.tick, 60)


func test_forced_return_time_is_not_assigned_to_the_next_card() -> void:
	boot._open_plan(true)
	var board: Control = boot.screen.board
	boot.screen.editor.insert_step(["A01", 971])
	boot.screen._refresh()
	assert_true(boot.screen.editor.context(1).blocked)
	assert_true(board.get_children().any(func(n): return n is Label and n.text.contains("605 s")))
	assert_eq(board.get_node("east").text, tr("PLAN_east"))
	assert_false(board.get_node("Step1").text.contains("605"))
