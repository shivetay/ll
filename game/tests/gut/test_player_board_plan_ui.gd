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
			if node is Label:
				assert_lte(node.get_line_count()*node.get_line_height(),int(node.size.y)+6,node.text)


func test_map_draft_preview_and_auto_in_both_languages() -> void:
	_train()
	tap("Sign")
	tap("Confirm")
	assert_true(h.sheet.has_node("Plan"))
	if not h.sheet.has_node("Plan"):
		return
	for language in ["pl","en"]:
		TranslationServer.set_locale(language)
		var plan_box: Rect2 = h.sheet.get_node("Plan").get_rect()
		tap("Plan")
		assert_false(plan_box.intersects(h.sheet.get_node("Auto").get_rect()))
		_check_layout()
		var original := ProfileService.slots.store.snapshot()
		tap("Trial")
		assert_true(h.sheet.get_node("Forecast").text.contains("32"))
		assert_eq_deep(ProfileService.slots.store.snapshot(),original)
		var old_auto: Button = h.sheet.get_node("Auto")
		ProfileService.slots.store.cut = "response"
		tap("Sketch/Pin0")
		old_auto.pressed.emit()
		assert_eq(h.state.route.entry,h.sheet.get_node("Sketch").points.entries[0])
		tap("Via")
		assert_false(h.state.route.via.is_empty())
		var draft: Dictionary = h.state.route.duplicate(true)
		tap("Back")
		tap("Plan")
		assert_eq(h.sheet.get_node("Sketch").chosen,draft.entry)
		assert_eq(h.sheet.get_node("Sketch").via,draft.via)
		tap("Trial")
		_check_layout()
		tap("Auto")
		assert_false(h.state.has("route"))
		h._back()
		assert_true(h.sheet.has_node("Launch"))
