extends GutTest

const Boot = preload("res://ui/boot/boot.tscn")
var old: String
var lang: String
var boot: Control


func before_each() -> void:
	old = SaveService.directory
	lang = TranslationServer.get_locale()
	SaveService.directory = "user://storm_ui_%s_%s" % [OS.get_process_id(),Time.get_ticks_usec()]
	boot = Boot.instantiate()
	add_child_autofree(boot)
	var store := ProfileService.slots.store
	assert_eq(ProfileService.change(["create","Runa",0,0],store.token()),OK)
	var next := store.snapshot()
	next.state.billing = {"entries":{},"minutes":0,"losses":5}
	next.state.fatigue = 100
	assert_eq(store.commit(next.ledger.seq+1,{"test":"help"},next,{}),OK)
	boot._services()


func after_each() -> void:
	SaveService.directory = old
	TranslationServer.set_locale(lang)


func tap(id: String) -> void:
	var button: Button = boot.hub.sheet.get_node(id)
	assert_false(button.disabled)
	button.pressed.emit()


func test_storm_is_optional_and_localized() -> void:
	assert_true(boot.hub.sheet.get_node("City").disabled)
	tap("Rest")
	assert_eq(ProfileService.slots.store.data.state.fatigue,0)
	for locale in ["pl","en"]:
		TranslationServer.set_locale(locale)
		tap("Storm")
		await get_tree().process_frame
		var borys := false
		for node in boot.hub.sheet.get_children():
			if node is Label or node is Button:
				assert_false(node.text.contains("STORM_"),node.text)
				assert_true(Rect2(0,0,1280,720).encloses(node.get_rect()),node.text)
				if node.text.contains("Borys"):
					borys = true
		assert_true(borys)
		tap("Back")
	tap("Mail")
	tap("Offers")
	tap("Storm")
	tap("StormYard")
	assert_not_null(boot.notebook)
	assert_true(boot.notebook.run.panel().courtyard)
	boot._close_recon()
	var store := ProfileService.slots.store
	var restored := store.snapshot()
	restored.state.billing.losses = 2
	assert_eq(store.commit(restored.ledger.seq+1,{"test":"restore"},restored,{}),OK)
	boot.hub.draw_page()
	tap("Storm")
	assert_false(boot.hub.sheet.has_node("Continue"))
	tap("DropStorm")
	assert_false(ProfileService.main_occupied())
	assert_eq(ProfileService.snapshot().gold,55)


func test_accept_castle_opens_plan_with_kit() -> void:
	tap("Storm")
	tap("StormCastle")
	boot._open_plan(true)
	assert_true(boot.screen.board.view.rules.storm)
	assert_true(boot.screen.board.view.rules.training_kit)
	assert_eq(boot.screen.board.view.rules.hero.gear.pick,"")
