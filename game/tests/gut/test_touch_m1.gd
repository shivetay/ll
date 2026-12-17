extends GutTest

const Boot = preload("res://ui/boot/boot.tscn")
var original: String
var language: String
var boot: Control


func before_each() -> void:
	language = TranslationServer.get_locale()
	original = SaveService.directory
	SaveService.directory = "user://touch_m1_%s_%s" % [OS.get_process_id(), Time.get_ticks_usec()]
	boot = Boot.instantiate()
	add_child_autofree(boot)
	boot._open_recon()
	boot._open_plan(true)


func after_each() -> void:
	SaveService.directory = original
	TranslationServer.set_locale(language)


func _tap(id: String) -> void:
	boot.screen.board.get_node(id).pressed.emit()
	await get_tree().process_frame


func test_point_opens_three_cards_swipe_and_resume_keep_target_and_page() -> void:
	var p: CanvasLayer = boot.screen
	assert_false(p.board.has_node("DeckNext"))
	await _tap("seal")
	var cards := 0
	for child in p.board.get_children():
		if child is Button and child.position.y >= 616 and child.has_method("present"):
			cards += 1
	assert_eq(cards, 3)
	assert_true(p.board.get_node("move").text.contains(tr("PLAN_seal")))
	var press := InputEventScreenTouch.new()
	press.pressed = true
	press.position = p.frame.position + p.board.position + Vector2(740, 670) * p.board.scale
	p._input(press)
	var drag := InputEventScreenDrag.new()
	drag.position = press.position - Vector2(210, 0) * p.board.scale
	p._input(drag)
	press.position = drag.position
	press.pressed = false
	p._input(press)
	await get_tree().process_frame
	await get_tree().process_frame
	assert_eq(p.deck.page, 1)
	assert_eq(p.deck.selected, "")
	await _tap("DeckPrev")
	assert_eq(p.deck.page, 0)
	await _tap("DeckNext")
	await _tap("Step2")
	await _tap("DeckNext")
	var draft: Dictionary = p.draft()
	await _tap("Back")
	boot._open_plan(true)
	assert_eq_deep(boot.screen.draft(), draft)
	assert_true(boot.screen.board.has_node("DeckPrev"))


func test_contract_limits_cancel_undo_redo_and_list() -> void:
	var p: CanvasLayer = boot.screen
	for id in ["Time", "MinuteMinus", "ApplyTime"]:
		await _tap(id)
	assert_eq(p.editor.start, 960)
	for id in ["Time", "DayPlus", "HourPlus", "MinutePlus", "ApplyTime"]:
		await _tap(id)
	assert_eq(p.editor.start, 2400)
	for id in ["Time", "HourMinus", "Cancel"]:
		await _tap(id)
	assert_eq(p.editor.start, 2400)
	await _tap("Undo")
	assert_eq(p.editor.start, 960)
	await _tap("Redo")
	assert_eq(p.editor.start, 2400)
	for id in ["List", "TextSize", "ListNext", "Row5"]:
		await _tap(id)
	assert_eq(p.editor.selected, 5)
	assert_true(p.tools.large)


func test_layout_and_accessibility_in_both_languages() -> void:
	var p: CanvasLayer = boot.screen
	for locale in ["pl", "en"]:
		TranslationServer.set_locale(locale)
		await get_tree().process_frame
		p.layout_in(Rect2(0, 0, 640, 360), 1.0)
		for id in ["Time", "Cancel", "bell", "DeckNext", "CloseDeck", "List", "TextSize", "Row1"]:
			await _tap(id)
			var seen: Array[Rect2] = []
			for item in p.board.get_children():
				if item is Label or item is Button:
					assert_false(item.text.contains("PLAN_"), item.text)
					assert_true(Rect2(0, 0, 1280, 720).encloses(item.get_rect()), item.text)
				if item is Button:
					assert_ne(item.accessibility_name, "", item.name)
					var box: Rect2 = item.get_rect()
					assert_gte(minf(box.size.x, box.size.y), 96.0, item.name)
					for other in seen:
						assert_false(box.grow(16).intersects(other), item.name)
					seen.append(box)


func test_card_describes_actual_change_after_moving_start() -> void:
	for id in ["Time", "MinutePlus", "ApplyTime", "west"]:
		await _tap(id)
	var board: Control = boot.screen.board
	for i in 6:
		if board.has_node("A01"):
			break
		await _tap("DeckNext")
	await _tap("A01")
	assert_true(board.get_node("Variant").text.contains("1800 s"))
	assert_false(board.has_node("AddCard"))
