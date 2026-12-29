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
