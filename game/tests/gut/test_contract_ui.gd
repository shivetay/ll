extends GutTest

const Boot = preload("res://ui/boot/boot.tscn")

var old: String
var lang: String
var boot: Control
var h: Control


func before_each() -> void:
	old = SaveService.directory
	lang = TranslationServer.get_locale()
	SaveService.directory = "user://city_%s_%s" % [OS.get_process_id(),Time.get_ticks_usec()]
	boot = Boot.instantiate()
	add_child_autofree(boot)
	var store := ProfileService.slots.store
	assert_eq(ProfileService.change(["create","Runa",2,0],store.token()),OK)
	assert_ne(ProfileService.change(["city","meal"],store.token()),OK)
	var next := store.snapshot()
	next.state.trained = true
	ProfileService.Player.reward(next.state,200000,1600,30000)
	assert_eq(store.commit(2,{"test":"trained"},next,{}),OK)
	boot._services()
	h = boot.hub
	tap("Mail")
	tap("Offers")


func after_each() -> void:
	TranslationServer.set_locale(lang)
	SaveService.directory = old


func tap(key: String) -> void:
	var btn: Button = h.sheet.get_node(key)
	assert_false(btn.disabled,key)
	btn.pressed.emit()


func test_refuse_accept_confirm_and_back() -> void:
	for lang_id in ["pl","en"]:
		TranslationServer.set_locale(lang_id)
		h.draw_page()
		assert_true(h.sheet.has_node("K4"))
		if not h.sheet.has_node("K4"):
			return
		tap("K4")
		for item in h.sheet.get_children():
			if item is Label or item is Button:
				assert_false(item.text.contains("K4_"),item.text)
				assert_true(Rect2(0,0,1280,720).encloses(item.get_rect()),item.text)
		tap("Decline")
		assert_false(h.state.has("contract"))
	tap("K4")
	tap("Accept")
	tap("Scout")
	tap("Confirm")
	assert_eq(h.state.minute,h.state.contract.start+720)
	assert_true(h.sheet.get_node("Scout").disabled)
	tap("Abandon")
	tap("Back")
	assert_eq(h.state.contract.status,"active")
	tap("Abandon")
	tap("Confirm")
	assert_eq(h.state.contract.status,"abandoned")


func test_double_tap_cannot_confirm_scout_or_abandon() -> void:
	tap("K4")
	tap("Accept")
	for action in ["Scout","Abandon"]:
		var area: Rect2 = h.sheet.get_node(action).get_rect()
		tap(action)
		var confirm: Button = h.sheet.get_node("Confirm")
		assert_false(area.intersects(confirm.get_rect()),action)
		if confirm.get_rect().has_point(area.get_center()):
			confirm.pressed.emit()
		assert_eq(h.state.minute,h.state.contract.start)
		assert_eq(h.state.contract.status,"active")
		if h.page != "Contract":
			tap("Back")


func test_back_invalidates_abandon_even_after_reopening() -> void:
	tap("K4")
	tap("Accept")
	tap("Abandon")
	var stale: Button = h.sheet.get_node("Confirm")
	tap("Back")
	stale.pressed.emit()
	assert_eq(h.state.contract.status,"active")
	if h.state.contract.status != "active":
		return
	tap("Abandon")
	stale.pressed.emit()
	assert_eq(h.state.contract.status,"active")
	tap("Confirm")
	assert_eq(h.state.contract.status,"abandoned")


func test_schedule_prioritizes_k4_and_restores_m1_after_abandon() -> void:
	tap("K4")
	tap("Accept")
	for locale in ["pl","en"]:
		TranslationServer.set_locale(locale)
		h._go("Schedule")
		var text: String = h.sheet.get_node("Deadline").text
		assert_true(text.contains(tr("K4_TITLE")),text)
		assert_true(text.contains(h.city._time(h.state.contract.deadline)),text)
		h._back()
	assert_eq(ProfileService.open_recon(),OK)
	h.draw_page()
	h._go("Schedule")
	assert_true(h.sheet.get_node("Deadline").text.contains(tr("K4_TITLE")))
	h._back()
	tap("Abandon")
	tap("Confirm")
	h._go("Schedule")
	assert_eq(h.sheet.get_node("Deadline").text,tr("CITY_DEADLINE") % h.city._time(h.run.panel().deadline))
