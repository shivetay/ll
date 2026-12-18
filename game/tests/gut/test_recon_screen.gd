extends GutTest

const Boot = preload("res://ui/boot/boot.tscn")
var original: String
var language: String


func before_each() -> void:
	language = TranslationServer.get_locale()
	original = SaveService.directory
	SaveService.directory = "user://recon_ui_%s_%s" % [OS.get_process_id(), Time.get_ticks_usec()]


func after_each() -> void:
	SaveService.directory = original
	TranslationServer.set_locale(language)


func test_recon_and_original_planner_use_separate_profiles() -> void:
	var boot := Boot.instantiate()
	add_child_autofree(boot)
	boot._open_plan()
	var original_screen: CanvasLayer = boot.screen
	boot.screen._back()
	boot._open_recon()
	var sheet: Control = boot.notebook.sheet
	for id in ["SOURCES", "FILE", "Cancel", "SCOUT", "Review", "Confirm", "Plan"]:
		sheet.get_node(id).pressed.emit()
		await get_tree().process_frame
	assert_eq(boot.screen.editor.start, 1680)
	assert_eq(boot.screen.board.get_node("Time").text, "09:00")
	assert_eq(boot.screen.board.view.rows[2], "#.##.##")
	assert_eq(boot.notebook.run.panel().gold, 120)
	boot.screen.board.get_node("Execute").pressed.emit()
	await get_tree().process_frame
	boot.screen.board.get_node("Launch").pressed.emit()
	await get_tree().process_frame
	boot.screen.board.get_node("ConfirmLaunch").pressed.emit()
	await get_tree().process_frame
	assert_not_null(boot.countdown)
	preload("countdown_clock.gd").elapse(boot.notebook.run.journey)
	boot._process(0.0)
	assert_true(boot.screen.board.has_node("Notebook"))
	boot.screen._back()
	assert_true(boot.notebook.run.complete())
	sheet.get_node("Back").pressed.emit()
	await get_tree().process_frame
	boot._open_plan()
	assert_same(boot.screen, original_screen)
	assert_eq(boot.screen.editor.start, 960)
	assert_eq(boot.screen.board.view.rows[2], "#.##?##")
	assert_eq(ProfileService.snapshot().gold, 0)


func test_localized_controls_fit_at_568_by_320() -> void:
	var boot := Boot.instantiate()
	add_child_autofree(boot)
	boot._open_recon()
	var notebook: Control = boot.notebook
	for lang in ["pl", "en"]:
		TranslationServer.set_locale(lang)
		await get_tree().process_frame
		for tab in 3:
			notebook._tab_to(tab)
			notebook.refresh()
			await get_tree().process_frame
			var boxes: Array[Rect2] = []
			for node in notebook.sheet.get_children():
				if node is Label or node is Button:
					assert_false(node.text.contains("REC_"), node.text)
					assert_true(Rect2(0, 0, 1280, 720).encloses(node.get_rect()), node.text)
				if node is Button:
					var box: Rect2 = node.get_rect()
					assert_gte(minf(box.size.x, box.size.y) * 568 / 1280, 48.0, node.name)
					for other in boxes:
						assert_false(box.grow(8.0 * 1280 / 568).intersects(other), node.name)
					boxes.append(box)


func test_lost_response_refreshes_balance_before_next_purchase() -> void:
	var boot := Boot.instantiate()
	add_child_autofree(boot)
	boot._open_recon()
	var notebook: Control = boot.notebook
	notebook.run.slots.store.cut = "response"
	for id in ["SOURCES", "FILE", "Confirm"]:
		notebook.sheet.get_node(id).pressed.emit()
		await get_tree().process_frame
	assert_eq(notebook._data.gold, 106)
	assert_eq(notebook._data.wire, "PROOF")
	assert_ne(notebook._feedback, "ERROR")
	assert_false(notebook.run.offer("FILE").allowed)
	assert_eq(notebook.run.apply(notebook.run.offer("MAP")), OK)
	assert_eq(notebook.run.panel().gold, 85)


func test_small_safe_area_can_pan_to_both_edges_without_buying() -> void:
	var boot := Boot.instantiate()
	add_child_autofree(boot)
	boot._open_recon()
	var book: Control = boot.notebook
	assert_true(book.has_method("layout_in"))
	if not book.has_method("layout_in"):
		return
	for area in [Rect2(12, 5, 512, 288), Rect2(0, 0, 540, 300)]:
		book.layout_in(area, 1.0)
		var sheet: Control = book.sheet
		assert_gte(sheet.scale.y * sheet.get_node("Plan").size.y, 48.0)
		for direction in [-1, 1]:
			var press := InputEventScreenTouch.new()
			press.pressed = true
			press.position = area.get_center()
			book._input(press)
			var drag := InputEventScreenDrag.new()
			drag.position = press.position + Vector2.ONE * 100 * direction
			book._input(drag)
			var corner: Vector2 = sheet.global_position
			if direction < 0:
				assert_eq(corner + sheet.size * sheet.scale, area.end)
			else:
				assert_eq(corner, area.position)
		assert_eq(book.run.panel().gold, 120)
