extends GutTest

const Boot = preload("res://ui/boot/boot.tscn")
var old: String
var lang: String
var boot: Control
var h: Control


func before_each() -> void:
	old = SaveService.directory
	lang = TranslationServer.get_locale()
	SaveService.directory = "user://board_ui_%s_%s" % [OS.get_process_id(),Time.get_ticks_usec()]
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


func test_gate_fixed_offers_and_no_signing() -> void:
	tap("Table")
	assert_eq(h.page,"Offers")
	assert_false(h.state.has("board"))
	tap("Back")
	_train(true)
	for locale in ["pl","en"]:
		TranslationServer.set_locale(locale)
		for i in 6:
			tap("Card%d" % i)
			assert_false(h.sheet.has_node("Accept"))
			for node in h.sheet.get_children():
				if node is Label or node is Button:
					assert_false(node.text.contains("PB_"),node.text)
					assert_true(Rect2(0,0,1280,720).encloses(node.get_rect()),node.text)
	tap("Keep")
	var last: String = h.state.board.cards[5].signature
	tap("Refresh")
	tap("Pay")
	assert_eq(h.state.board.cards[5].signature,last)
	assert_eq(h.state.profile.gold,2490)
	tap("Offers")
	assert_true(h.sheet.has_node("K4"))
	assert_true(h.sheet.has_node("Castle"))
	tap("Back")
	assert_eq(h.page,"PlayerBoard")
	tap("Back")
	assert_eq(h.page,"Home")


func test_confirm_cancel_double_tap_and_lost_response() -> void:
	_train()
	tap("Refresh")
	var stale: Button = h.sheet.get_node("Pay")
	tap("Cancel")
	stale.pressed.emit()
	assert_eq(h.state.profile.gold,90)
	tap("Refresh")
	var pay: Button = h.sheet.get_node("Pay")
	ProfileService.slots.store.cut = "response"
	tap("Pay")
	pay.pressed.emit()
	assert_eq(h.state.profile.gold,70)
	assert_eq(h.state.board.used,1)
	assert_eq(h.state.board.accepted,0)
	assert_false(h.state.board.has("active"))


func test_second_tap_on_refresh_cannot_confirm_fee() -> void:
	_train()
	for locale in ["pl","en"]:
		TranslationServer.set_locale(locale)
		h.draw_page()
		var refresh: Rect2 = h.sheet.get_node("Refresh").get_rect()
		tap("Refresh")
		var pay: Rect2 = h.sheet.get_node("Pay").get_rect()
		assert_false(refresh.intersects(pay))
		assert_true(Rect2(0,0,1280,720).encloses(pay))
		assert_false(pay.intersects(h.sheet.get_node("Cancel").get_rect()))
		tap("Cancel")
	assert_eq(h.state.profile.gold,90)
	assert_eq(h.state.board.used,0)


func test_leaving_board_dismisses_payment_and_reloads_profile() -> void:
	_train()
	tap("Refresh")
	tap("Offers")
	tap("Back")
	assert_false(h.sheet.has_node("Pay"))
	tap("Offers")
	var store := ProfileService.slots.store
	var next := store.snapshot()
	next.state.profile.gold = 10
	assert_eq(store.commit(next.ledger.seq+1,{"expense":true},next,{}),OK)
	tap("Back")
	assert_eq(h.page,"PlayerBoard")
	assert_eq(h.offers.token,store.token())
	assert_eq(h.state.board.cards[0].price.wallet,10)
	assert_true(h.sheet.has_node("Refresh") and h.sheet.get_node("Refresh").disabled)


func test_back_from_accepted_k4_skips_obsolete_board() -> void:
	_train(true)
	tap("Offers")
	tap("K4")
	tap("Accept")
	tap("Back")
	tap("Back")
	assert_eq(h.page,"Home")
	if h.page == "Home":
		tap("Table")
		assert_eq(h.page,"Contract")


func test_idle_m1_recon_does_not_take_over_table() -> void:
	_train()
	var original: Dictionary = h.state.board.duplicate(true)
	for variant in ["Castle","Yard"]:
		tap("Offers")
		tap(variant)
		boot._close_recon()
		h = boot.hub
		assert_false(ProfileService.main_occupied())
		tap("Table")
		assert_not_null(boot.hub)
		if boot.hub == null:
			return
		assert_eq(h.page,"PlayerBoard")
		assert_eq_deep(h.state.board,original)
