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
