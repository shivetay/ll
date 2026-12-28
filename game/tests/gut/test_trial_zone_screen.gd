extends GutTest

const Boot = preload("res://ui/boot/boot.tscn")
var old: String
var lang: String
var hub: Control


func before_each() -> void:
	old = SaveService.directory
	lang = TranslationServer.get_locale()
	SaveService.directory = "user://zones_%s_%s" % [OS.get_process_id(),Time.get_ticks_usec()]
	var boot := Boot.instantiate()
	add_child_autofree(boot)
	boot.get_node("Content/Services").pressed.emit()
	hub = boot.hub


func after_each() -> void:
	TranslationServer.set_locale(lang)
	ProfileService.slots.disk.purge(SaveService.directory)
	SaveService.directory = old


func _tap(id: String) -> void:
	var btn: Button = hub.sheet.get_node(id)
	assert_false(btn.disabled,id)
	btn.pressed.emit()


func _layout() -> void:
	var boxes := []
	for child in hub.sheet.get_children():
		if child is Panel:
			continue
		assert_true(Rect2(0,0,1280,720).encloses(child.get_rect()),child.name)
		for box: Rect2 in boxes:
			assert_false(box.intersects(child.get_rect()),child.name)
		boxes.append(child.get_rect())
		if child is Label or child is Button:
			assert_false(child.text.is_empty() or child.text.contains("DEMO_"))
		if child is Button:
			assert_gte(child.size.y,110.0)
	var map: Control = hub.sheet.get_node("Sketch")
	boxes.clear()
	for pin: Button in map.get_children():
		assert_true(Rect2(Vector2.ZERO,map.size).encloses(pin.get_rect()))
		assert_true(pin.size.x >= 110 and pin.size.y >= 110)
		for box: Rect2 in boxes:
			assert_false(box.intersects(pin.get_rect()))
		boxes.append(pin.get_rect())


func test_each_offer_in_pl_and_en_has_isolated_draft_and_no_profile_writes() -> void:
	var store := ProfileService.slots.store
	var token := store.token()
	var before := store.snapshot()
	var board: RefCounted = hub.sample_board
	for locale in ["pl","en"]:
		TranslationServer.set_locale(locale)
		_tap("SampleBoard")
		for sample: Dictionary in board.packs:
			for i in sample.cards.size():
				var card: Dictionary = sample.cards[i]
				var market: bool = card.family == "market"
				_tap("Offer%d" % i)
				_tap("Scout")
				if locale == "pl":
					_tap("Advance")
				assert_eq(board.recon.stage,1)
				_tap("Plan")
				var map: Control = hub.sheet.get_node("Sketch")
				assert_eq(map.get_child_count(),card.recon.entries.size()+1)
				if locale == "pl":
					assert_true(map.chosen.is_empty())
					var pin: Button = map.get_child(-1)
					pin.pressed.emit()
					_tap("quiet" if market else "key")
				else:
					assert_eq(map.chosen,card.recon.gate)
				assert_eq(hub.sheet.get_node("Status").text,board.text("DRAFT"))
				var special := "distract" if market else "force"
				assert_true(hub.sheet.get_node(special).disabled)
				await get_tree().process_frame
				_layout()
				_tap("Gear")
				_tap(special)
				await get_tree().process_frame
				_layout()
				_tap("Undo")
				_tap("Undo")
				hub._notification(NOTIFICATION_WM_GO_BACK_REQUEST)
				assert_eq(hub.page,"SampleRecon")
				_tap("Back")
				assert_eq(board.selected,i)
			_tap("NextSet")
		_tap("Back")
		assert_eq(board.planner.drafts.size(),15)
		assert_eq(store.token(),token)
		assert_eq_deep(store.snapshot(),before)
		assert_null(ProfileService.recon)
	await get_tree().process_frame


func test_no_shortcut_hidden_pin_or_undo_after_expiry() -> void:
	hub._go("SamplePlan")
	assert_eq(hub.page,"Home")
	_tap("SampleBoard")
	_tap("Scout")
	hub.running = true
	hub._go("SamplePlan")
	assert_eq(hub.page,"SampleRecon")
	hub.running = false
	_tap("Plan")
	assert_false(hub.sheet.has_node("Sketch/GateB3"))
	_tap("Back")
	_tap("Advance")
	_tap("Plan")
	_tap("Sketch/GateB3")
	_tap("key")
	_tap("Back")
	_tap("Advance")
	_tap("Plan")
	assert_eq(hub.sheet.get_node("Status").text,hub.sample_board.text("LATE"))
	_tap("Back")
	_tap("Advance")
	_tap("Plan")
	assert_false(hub.sheet.has_node("Sketch/GateB3"))
	assert_true(hub.sheet.get_node("Undo").disabled)
	assert_false(hub.sheet.get_node("Step0").text.contains("B3"))
	_tap("Clear")
	assert_true(hub.sheet.get_node("Sketch").chosen.is_empty())
	await get_tree().process_frame
