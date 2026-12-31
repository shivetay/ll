extends GutTest

const Boot = preload("res://ui/boot/boot.tscn")
var old: String
var lang: String
var boot: Control
var h: Control


func before_each() -> void:
	old = SaveService.directory
	lang = TranslationServer.get_locale()
	SaveService.directory = "user://board_run_ui_%s_%s" % [OS.get_process_id(),Time.get_ticks_usec()]
	boot = Boot.instantiate()
	add_child_autofree(boot)
	var store := ProfileService.slots.store
	assert_eq(ProfileService.change(["create","Runa",2,0],store.token()),OK)
	boot._services()
	h = boot.hub


func after_each() -> void:
	TranslationServer.set_locale(lang)
	SaveService.directory = old


func tap(key: String) -> void:
	var btn: Button = h.sheet.get_node(key)
	assert_false(btn.disabled,key)
	btn.pressed.emit()


func _train() -> void:
	var store := ProfileService.slots.store
	var next := store.snapshot()
	next.state.trained = true
	assert_eq(store.commit(2,{"train":true},next,{}),OK)
	h.draw_page()
	tap("Table")
	assert_eq(h.page,"PlayerBoard")


func _check_layout() -> void:
	for node in h.sheet.get_children():
		if node is Label or node is Button:
			assert_false(node.text.contains("PB_"),node.text)
			assert_true(Rect2(0,0,1280,720).encloses(node.get_rect()),node.text)
			if node.name == "Stages":
				assert_eq(node.get_line_count(),1,node.text)
			if node is Label:
				assert_lte(node.get_line_count()*node.get_line_height(),int(node.size.y)+6,node.text)


func test_item_label_survives_signing_plan_and_report_in_both_languages() -> void:
	_train()
	var item: Dictionary = h.state.board.cards[0].item
	var labels := {}
	for language in ["pl","en"]:
		TranslationServer.set_locale(language)
		h.draw_page()
		assert_true(h.sheet.has_node("Item"))
		if not h.sheet.has_node("Item"):
			return
		assert_true(h.sheet.has_node("Stages"))
		if h.sheet.has_node("Stages"):
			assert_string_contains(h.sheet.get_node("Stages").text,"60%")
			assert_string_contains(h.sheet.get_node("Stages").text,"10%")
			assert_string_contains(h.sheet.get_node("Stages").text,"30%")
		labels[language] = h.sheet.get_node("Item").text
		assert_string_contains(labels[language],item.id.left(6).to_upper())
		_check_layout()
	tap("Sign")
	tap("Confirm")
	tap("Plan")
	tap("Trial")
	for language in ["pl","en"]:
		TranslationServer.set_locale(language)
		h.draw_page()
		assert_true(h.sheet.has_node("Stages"))
		assert_eq(h.sheet.get_node("Item").text,labels[language])
		_check_layout()
	tap("Back")
	tap("Launch")
	tap("Confirm")
	ProfileService.Deal.Clock.finish(h.state.theft.id)
	h._process(0.1)
	for language in ["pl","en"]:
		TranslationServer.set_locale(language)
		h.draw_page()
		assert_true(h.sheet.has_node("Stages"))
		if h.sheet.has_node("Stages"):
			assert_string_contains(h.sheet.get_node("Stages").text,"100%")
		assert_string_contains(h.sheet.get_node("Item").text,labels[language])
		_check_layout()


func test_recovery_card_plan_and_return_show_owner_and_weights() -> void:
	_train()
	tap("Card2")
	var item: Dictionary = h.state.board.cards[2].item
	for op in ["board","Sign","Confirm","Plan","Trial","Back","Launch","Confirm"]:
		if op != "board":
			tap(op)
		if h.state.has("theft"):
			ProfileService.Deal.Clock.finish(h.state.theft.id)
			h._process(0.1)
		for language in ["pl","en"]:
			TranslationServer.set_locale(language)
			h.draw_page()
			assert_true(h.sheet.has_node("Stages"))
			if not h.sheet.has_node("Stages"):
				return
			var label: Label = h.sheet.get_node("Stages")
			assert_string_contains(label.text,"40%")
			assert_string_contains(label.text,"20%")
			var found := false
			for child in h.sheet.get_children():
				if child is Label and child.text.contains(item.owner):
					found = true
			assert_true(found,op)
			_check_layout()
	assert_eq(h.page,"VisitReport")
	assert_string_contains(h.sheet.get_node("Stages").text,"100%")


func test_valuables_preview_manual_choice_reset_and_delivery_in_both_languages() -> void:
	_train()
	tap("Card3")
	assert_true(h.sheet.has_node("LotInfo"))
	tap("Sign")
	tap("Confirm")
	tap("Plan")
	tap("Trial")
	tap("Lot")
	assert_true(h.sheet.get_node("Lot4").disabled)
	for language in ["pl","en"]:
		TranslationServer.set_locale(language)
		h.draw_page()
		_check_layout()
	tap("Lot1")
	assert_true(h.sheet.get_node("LotSave").disabled)
	tap("Lot2")
	tap("Lot3")
	assert_true(h.sheet.get_node("LotSave").disabled)
	tap("Lot3")
	tap("LotSave")
	assert_false(h.sheet.has_node("Forecast"))
	assert_eq(h.state.lot_mask,5)
	tap("Lot")
	tap("Lot0")
	tap("Back")
	assert_eq(h.state.lot_mask,5)
	tap("Lot")
	tap("LotAuto")
	assert_false(h.state.has("lot_mask"))
	tap("Lot")
	tap("Lot1")
	tap("Lot2")
	tap("LotSave")
	tap("Trial")
	assert_eq(h.offers.planner.trial.item.lot.mask,5)
	tap("Back")
	tap("Launch")
	tap("Confirm")
	ProfileService.Deal.Clock.finish(h.state.theft.id)
	h._process(0.1)
	assert_eq(h.page,"VisitReport")
	for language in ["pl","en"]:
		TranslationServer.set_locale(language)
		h.draw_page()
		assert_string_contains(h.sheet.get_node("Stages").text,"100%")
		_check_layout()


func test_double_tap_on_loot_cannot_restore_automatic_selection() -> void:
	_train()
	for key in ["Card3","Sign","Confirm","Plan","Lot","Lot1","Lot2","LotSave"]:
		tap(key)
	var edit: Rect2 = h.sheet.get_node("Lot").get_rect()
	assert_eq(h.state.lot_mask,5)
	tap("Lot")
	for key in ["LotAuto","LotSave"]:
		assert_false(edit.intersects(h.sheet.get_node(key).get_rect()),key)
	tap("Back")
	assert_eq(ProfileService.slots.store.data.state.lot_mask,5)


func test_reset_shows_overload_and_direct_correction_before_launch() -> void:
	var store := ProfileService.slots.store
	var next := store.snapshot()
	next.state.trained = true
	ProfileService.Player.reward(next.state,0,100)
	assert_true(ProfileService.Player.buy(next.state,2,1))
	assert_eq(store.commit(2,{"train":true},next,{}),OK)
	h.draw_page()
	for key in ["Table","Card3","Sign","Confirm","Plan","Lot","Lot2","LotSave","Trial"]:
		tap(key)
	assert_true(h.offers.planner.trial.passed)
	assert_eq(h.offers.planner.trial.count,32)
	tap("Back")
	tap("Back")
	assert_eq(store.data.state.lot_mask,7)
	assert_eq(ProfileService.change(["reset"],store.token()),OK)
	h.draw_page()
	tap("Table")
	for language in ["pl","en"]:
		TranslationServer.set_locale(language)
		h.draw_page()
		assert_true(h.sheet.get_node("Launch").disabled)
		assert_true(h.sheet.has_node("Overload"))
		if h.sheet.has_node("Overload"):
			assert_string_contains(h.sheet.get_node("Overload").text,"10/9")
		_check_layout()
	var change: Rect2 = h.sheet.get_node("Plan").get_rect()
	tap("Plan")
	assert_true(h.sheet.has_node("LotAuto"))
	if not h.sheet.has_node("LotAuto"):
		return
	assert_false(change.intersects(h.sheet.get_node("LotAuto").get_rect()))
	assert_true(h.sheet.get_node("LotSave").disabled)
	tap("Back")
	tap("Trial")
	assert_string_contains(h.offers.planner.notice,"10/9")
	tap("Lot")
	tap("LotAuto")
	tap("Trial")
	assert_true(h.offers.planner.trial.passed)
	tap("Back")
	assert_false(h.sheet.get_node("Launch").disabled)
	assert_false(h.sheet.has_node("Overload"))
