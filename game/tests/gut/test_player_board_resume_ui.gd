extends GutTest

const Boot = preload("res://ui/boot/boot.tscn")
var old: String
var lang: String
var boot: Control
var h: Control


func before_each() -> void:
	old = SaveService.directory
	lang = TranslationServer.get_locale()
	SaveService.directory = "user://resume_ui_%s_%s" % [OS.get_process_id(),Time.get_ticks_usec()]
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


func _sign() -> void:
	var store := ProfileService.slots.store
	var next := store.snapshot()
	next.state.trained = true
	assert_eq(store.commit(2,{"train":true},next,{}),OK)
	h.draw_page()
	tap("Table")
	assert_eq(h.page,"PlayerBoard")
	tap("Sign")
	tap("Confirm")
	assert_true(h.state.board.has("active"))
	tap("Back")


func test_city_wait_releases_slot_even_after_restart() -> void:
	_sign()
	var store := ProfileService.slots.store
	var a: Dictionary = store.data.state.board.active
	for key in ["wait:300","wait:480","wait:300","wait:480","wait:300"]:
		assert_eq(ProfileService.change(["city",key],store.token()),OK)
	assert_gt(store.data.state.minute,a.deadline)
	assert_false(ProfileService.main_occupied())
	assert_eq(ProfileService.initialize(),OK)
	h.draw_page()
	tap("Table")
	assert_true(h.sheet.has_node("Sign"))
	assert_true(h.state.billing.entries.has(a.id))


func test_training_checkpoint_cancels_stale_confirmation_but_keeps_contract() -> void:
	_sign()
	var store := ProfileService.slots.store
	assert_eq(ProfileService.change(["train","A08"],store.token()),OK)
	h.draw_page()
	tap("Table")
	tap("Drop")
	var stale: Button = h.sheet.get_node("Confirm")
	var id: String = store.data.state.goods.session.id
	for elapsed in [31000,900000]:
		ProfileService.Economy.starts[id] -= elapsed
		boot._process(1.0)
		assert_eq(h.offers.token,store.token())
		assert_true(h.sheet.has_node("Drop"))
		assert_false(h.sheet.has_node("Confirm"))
	stale.pressed.emit()
	assert_true(store.data.state.board.has("active"))
	if h.sheet.has_node("Drop"):
		tap("Drop")
		tap("Confirm")
		assert_false(h.state.board.has("active"))


func test_busy_m1_dialog_explains_signed_contract() -> void:
	_sign()
	tap("Mail")
	tap("Offers")
	tap("Castle")
	boot._open_plan(true)
	for locale in ["pl","en"]:
		TranslationServer.set_locale(locale)
		boot._visit({},false,1)
		var dialog := boot.get_child(-1) as AcceptDialog
		assert_not_null(dialog)
		if dialog == null:
			return
		assert_ne(tr("PB_BUSY"),"PB_BUSY")
		assert_eq(dialog.dialog_text,tr("PB_BUSY"))
		dialog.hide()
