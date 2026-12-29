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


func test_run_countdown_restart_and_persistent_report() -> void:
	_train()
	tap("Sign")
	tap("Confirm")
	assert_true(h.sheet.has_node("Launch"))
	if not h.sheet.has_node("Launch"):
		return
	for language in ["pl","en"]:
		TranslationServer.set_locale(language)
		var launch: Rect2 = h.sheet.get_node("Launch").get_rect()
		tap("Launch")
		_check_layout()
		assert_false(launch.intersects(h.sheet.get_node("Confirm").get_rect()))
		tap("Cancel")
	tap("Launch")
	var stale: Button = h.sheet.get_node("Confirm")
	ProfileService.slots.store.cut = "response"
	tap("Confirm")
	stale.pressed.emit()
	assert_true(h.sheet.has_node("VisitClock"))
	assert_false(h.sheet.has_node("Back"))
	assert_false(h.sheet.has_node("Drop"))
	var id: String = h.state.board.active.id
	var clock := ProfileService.Signature.Clock
	assert_gt(clock.left(h.state.theft),0)
	assert_eq(ProfileService.change(["city","wait:300"],ProfileService.slots.store.token()),ERR_BUSY)
	boot.free()
	boot = Boot.instantiate()
	add_child_autofree(boot)
	h = boot.hub
	assert_true(h.sheet.has_node("VisitClock"))
	h._back()
	assert_true(h.is_visible_in_tree())
	clock.finish(id)
	ProfileService.slots.store.cut = "response"
	h._process(0.1)
	assert_false(h.sheet.has_node("VisitClock"))
	assert_true(h.sheet.has_node("Result"))
	assert_eq(h.state.billing.entries.size(),1)
	var paid := ProfileService.slots.store.snapshot()
	for language in ["pl","en"]:
		TranslationServer.set_locale(language)
		h.draw_page()
		_check_layout()
	tap("Back")
	assert_eq(ProfileService.initialize(),OK)
	h.draw_page()
	tap("Table")
	tap("LastVisit")
	assert_true(h.sheet.has_node("Result"))
	assert_eq_deep(ProfileService.slots.store.snapshot(),paid)


func test_reveal_failure_keeps_clock_and_retry_without_reexecution() -> void:
	_train()
	for key in ["Sign","Confirm","Launch","Confirm"]:
		tap(key)
	var store := ProfileService.slots.store
	var pending: Dictionary = store.data.state.theft
	ProfileService.Deal.Clock.finish(pending.id)
	store.cut = "before"
	h._process(0.1)
	assert_true(h.sheet.has_node("Retry"))
	assert_false(h.sheet.has_node("Back"))
	assert_true(store.data.state.billing.entries.is_empty())
	store.cut = ""
	tap("Retry")
	h._process(0.1)
	assert_true(h.sheet.has_node("Result"))
	assert_eq_deep(h.state.billing.entries[pending.id].report,pending.report)


func test_countdown_has_its_own_non_navigable_hint_in_both_languages() -> void:
	_train()
	for key in ["Sign","Confirm","Launch","Confirm"]:
		tap(key)
	for locale in ["pl","en"]:
		TranslationServer.set_locale(locale)
		h.draw_page()
		h._back()
		_check_layout()
		var lines := []
		for child in h.sheet.get_children():
			if child is Label:
				lines.append(child.text)
		assert_true(h.sheet.has_node("VisitClock"))
		assert_false(h.sheet.has_node("Back"))
		assert_false(tr("TIMER_HINT") in lines)
		assert_ne(tr("PB_TIMER_HINT"),"PB_TIMER_HINT")
		assert_true(tr("PB_TIMER_HINT") in lines)
	ProfileService.Deal.Clock.finish(h.state.theft.id)
