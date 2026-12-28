extends GutTest

const Boot = preload("res://ui/boot/boot.tscn")
var old: String
var lang: String
var hub: Control


func before_each() -> void:
	old = SaveService.directory
	lang = TranslationServer.get_locale()
	SaveService.directory = "user://recon_demo_%s_%s" % [OS.get_process_id(),Time.get_ticks_usec()]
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
	assert_false(btn.disabled)
	btn.pressed.emit()


func _check_screen(stage: int, r: Dictionary) -> void:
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
			assert_lte(child.get_combined_minimum_size().y,child.size.y,child.text)
			if child is Button:
				assert_true(child.name in ["Back","Advance","Plan"])
				assert_gte(child.size.y,110.0)
	var points: Dictionary = hub.sheet.get_node("Sketch").points
	assert_eq(points.entries,r.entries)
	assert_eq(points.target,r.target)
	assert_eq(points.has("gate"),stage in [1,2])
	assert_eq(points.has("role"),stage == 1)
	assert_eq(hub.sheet.get_node("Shift").text.contains(hub.sample_board.text(r.role)),stage == 1)
	assert_string_contains(hub.sheet.get_node("Clock").text,["21:00","09:00","05:00","09:00"][stage])


func test_all_offers_both_locales_back_and_replay_are_read_only() -> void:
	var store := ProfileService.slots.store
	var token := store.token()
	var before := store.snapshot()
	for locale in ["pl","en"]:
		TranslationServer.set_locale(locale)
		_tap("SampleBoard")
		for index in 4:
			var cards: Array = hub.sample_board.packs[index].cards
			for i in cards.size():
				_tap("Offer%d" % i)
				var target: String = hub.sheet.get_node("Target").text
				_tap("Scout")
				for stage in 4:
					await get_tree().process_frame
					_check_screen(stage,cards[i].recon)
					_tap("Advance")
				assert_eq(hub.sample_board.recon.stage,0)
				_tap("Advance")
				if locale == "pl":
					_tap("Back")
				else:
					hub._notification(NOTIFICATION_WM_GO_BACK_REQUEST)
				assert_eq(hub.page,"SampleBoard")
				assert_eq(hub.sample_board.pack,index)
				assert_eq(hub.sample_board.selected,i)
				assert_eq(hub.sheet.get_node("Target").text,target)
			_tap("NextSet")
		_tap("Back")
		assert_eq(hub.page,"Home")
		assert_eq(store.token(),token)
		assert_eq_deep(store.snapshot(),before)
		assert_null(ProfileService.recon)
	await get_tree().process_frame


func test_no_shortcut_and_missing_data_returns_home() -> void:
	hub._go("SampleRecon")
	assert_eq(hub.page,"Home")
	_tap("SampleBoard")
	hub.running = true
	hub._go("SampleRecon")
	assert_eq(hub.page,"SampleBoard")
	hub.running = false
	_tap("Scout")
	hub.sample_board.packs[0].cards[0].erase("recon")
	hub.draw_page()
	assert_eq(hub.page,"Home")
	assert_true(hub.sheet.has_node("Back"))
	assert_false(hub.sheet.has_node("SampleBoard"))
	await get_tree().process_frame
