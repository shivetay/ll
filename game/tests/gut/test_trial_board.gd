extends GutTest

const Boot = preload("res://ui/boot/boot.tscn")
const Demo = preload("res://debug_board/panel.gd")
var old: String
var lang: String
var boot: Control


func before_each() -> void:
	old = SaveService.directory
	lang = TranslationServer.get_locale()
	SaveService.directory = "user://demo_%s_%s" % [OS.get_process_id(),Time.get_ticks_usec()]
	boot = Boot.instantiate()
	add_child_autofree(boot)
	boot.get_node("Content/Services").pressed.emit()


func after_each() -> void:
	TranslationServer.set_locale(lang)
	ProfileService.slots.disk.purge(SaveService.directory)
	SaveService.directory = old


func _tap(id: String) -> void:
	var btn: Button = boot.hub.sheet.get_node(id)
	assert_false(btn.disabled)
	btn.pressed.emit()


func _layout() -> void:
	var boxes := []
	var lines := []
	for child in boot.hub.sheet.get_children():
		if child is Button:
			assert_true(child.name == "Back" or child.name == "NextSet" or child.name.begins_with("Offer"))
			assert_gte(child.size.y,110.0)
			assert_gte(child.size.x,child.get_combined_minimum_size().x)
			for other: Rect2 in boxes:
				assert_false(child.get_rect().intersects(other))
			boxes.append(child.get_rect())
		if child is Label or child is Button:
			assert_true(Rect2(0,0,1280,720).encloses(child.get_rect()),child.text)
			assert_false(child.text.is_empty() or child.text.contains("DEMO_"),child.text)
			if child is Label:
				assert_lte(child.get_minimum_size().y,child.size.y,child.text)
				assert_false(child.text.contains("−0 "))
				for prior: Label in lines:
					assert_false(child.get_rect().intersects(prior.get_rect()),child.text+" / "+prior.text)
				lines.append(child)


func test_debug_preview_both_languages_all_sets_and_back_leave_profile_untouched() -> void:
	var store := ProfileService.slots.store
	var before := store.snapshot()
	var token := store.token()
	for locale in ["pl","en"]:
		TranslationServer.set_locale(locale)
		boot.hub.draw_page()
		assert_eq(boot.hub.sheet.get_node("SampleBoard").text,"Tablica próbna" if locale == "pl" else "Trial board")
		_tap("SampleBoard")
		var sample: Demo = boot.hub.sample_board
		var families := {}
		for pack in 4:
			assert_eq(sample.pack,pack)
			assert_eq(sample.selected,0)
			for slot in sample.packs[pack].cards.size():
				_tap("Offer%d" % slot)
				await get_tree().process_frame
				var item: Dictionary = sample.packs[pack].cards[slot]
				families[item.family] = true
				assert_eq(boot.hub.sheet.get_node("Target").text,sample.text(item.family+"_GOAL"))
				_layout()
			_tap("NextSet")
		assert_eq(families.size(),12)
		assert_eq(sample.pack,0)
		if locale == "pl":
			_tap("Back")
		else:
			boot.hub._notification(NOTIFICATION_WM_GO_BACK_REQUEST)
		assert_eq(boot.hub.page,"Home")
		assert_true(boot.hub.sheet.get_node("City").disabled)
		assert_eq(store.token(),token)
		assert_eq_deep(store.snapshot(),before)
		assert_null(ProfileService.recon)
		await get_tree().process_frame


func test_only_public_fields_and_example_prices() -> void:
	var sample: Demo = boot.hub.sample_board
	assert_eq(sample.packs.size(),4)
	for pack: Dictionary in sample.packs:
		assert_eq(pack.keys().size(),3)
		assert_eq(pack.cards.size(),3 if pack.heat >= 75 else 4)
		for card: Dictionary in pack.cards:
			assert_eq(card.keys().size(),13)
			for key in ["family","k","role","risk","reward","protected","fine","loss","heat","abandon","hours","scout","cost"]:
				assert_has(card,key)
			assert_eq(int(card.cost),0)
			assert_eq(int(card.hours),48)
			assert_eq(int(card.scout),12)
			assert_between(int(card.risk),1,5)
	assert_true(sample.packs[0].cards[0].protected)
	assert_eq(sample.packs[1].cards[0].role,"storm")
	assert_eq(int(sample.packs[1].cards[0].abandon),0)
	assert_eq(sample.packs[1].cards[1].reward,[99.0,90.0,20.0])


func test_no_entry_when_debug_module_is_absent_or_countdown_is_running() -> void:
	var hub: Control = boot.hub
	hub.running = true
	hub._go("SampleBoard")
	assert_eq(hub.page,"Home")
	hub.sample_board = null
	hub.draw_page()
	assert_false(hub.sheet.has_node("SampleBoard"))
	hub._go("SampleBoard")
	assert_eq(hub.page,"Home")
	await get_tree().process_frame
