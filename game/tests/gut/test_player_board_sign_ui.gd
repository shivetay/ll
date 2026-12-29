extends GutTest

const Boot = preload("res://ui/boot/boot.tscn")
var old: String
var lang: String
var boot: Control
var h: Control


func before_each() -> void:
	old = SaveService.directory
	lang = TranslationServer.get_locale()
	SaveService.directory = "user://sign_ui_%s_%s" % [OS.get_process_id(),Time.get_ticks_usec()]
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


func _train(high := false) -> void:
	var store := ProfileService.slots.store
	var next := store.snapshot()
	next.state.trained = true
	if high:
		ProfileService.Player.reward(next.state,200000,3000,3000)
		next.state.office_ii = true
		next.state.hero.trust.Maurycy = 80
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


func test_confirm_separate_targets_restart_and_lost_responses() -> void:
	_train()
	for locale in ["pl","en"]:
		TranslationServer.set_locale(locale)
		var sign: Rect2 = h.sheet.get_node("Sign").get_rect()
		tap("Sign")
		_check_layout()
		assert_false(sign.intersects(h.sheet.get_node("Confirm").get_rect()))
		tap("Cancel")
		assert_false(h.state.board.has("active"))
	tap("Sign")
	var stale: Button = h.sheet.get_node("Confirm")
	ProfileService.slots.store.cut = "response"
	tap("Confirm")
	stale.pressed.emit()
	assert_true(h.sheet.has_node("Drop"))
	if not h.sheet.has_node("Drop"):
		return
	var a: Dictionary = h.state.board.active
	assert_eq(h.state.board.accepted,1)
	assert_false(h.sheet.has_node("Refresh"))
	tap("Back")
	assert_eq(ProfileService.initialize(),OK)
	h.draw_page()
	tap("Table")
	assert_eq_deep(h.state.board.active,a)
	assert_true(ProfileService.main_occupied())
	assert_eq(ProfileService.open_recon(),OK)
	assert_eq(ProfileService.visit({},false,true),ERR_ALREADY_IN_USE)
	for locale in ["pl","en"]:
		TranslationServer.set_locale(locale)
		h.draw_page()
		_check_layout()
		var drop: Rect2 = h.sheet.get_node("Drop").get_rect()
		tap("Drop")
		_check_layout()
		assert_false(drop.intersects(h.sheet.get_node("Confirm").get_rect()))
		tap("Cancel")
	tap("Drop")
	ProfileService.slots.store.cut = "response"
	tap("Confirm")
	assert_false(h.state.board.has("active"))
	assert_true(h.sheet.has_node("Sign"))
	assert_eq(h.state.board.generation,"1")
	assert_eq(h.state.board.accepted,1)
	assert_eq(h.state.profile.gold,90)
	assert_eq(h.state.billing.entries.size(),1)
	assert_false(ProfileService.main_occupied())


func test_training_gate_and_old_confirmation() -> void:
	h._go("PlayerBoard")
	assert_eq(h.page,"Home")
	_train()
	tap("Sign")
	var confirm: Button = h.sheet.get_node("Confirm")
	tap("Back")
	confirm.pressed.emit()
	assert_false(h.state.board.has("active"))
	tap("Table")
	tap("Sign")
	var store := ProfileService.slots.store
	var next := store.snapshot()
	next.state.profile.gold += 1
	assert_eq(store.commit(next.ledger.seq+1,{"reward":1},next,{}),OK)
	tap("Confirm")
	assert_false(store.data.state.board.has("active"))
	assert_eq(store.data.state.board.accepted,0)
