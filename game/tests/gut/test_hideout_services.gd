extends GutTest

const Boot = preload("res://ui/boot/boot.tscn")
var original: String
var lang: String
var boot: Control


func before_each() -> void:
	original = SaveService.directory
	lang = TranslationServer.get_locale()
	SaveService.directory = "user://services_%s_%s" % [OS.get_process_id(), Time.get_ticks_usec()]
	boot = Boot.instantiate()
	add_child_autofree(boot)


func after_each() -> void:
	TranslationServer.set_locale(lang)
	SaveService.directory = original


func open() -> bool:
	if boot.hub != null:
		return true
	var start := boot.get_node_or_null("Content/Services")
	assert_not_null(start)
	if start == null:
		return false
	start.pressed.emit()
	return true


func tap(key: String) -> void:
	var btn: Button = boot.hub.sheet.get_node(key)
	assert_false(btn.disabled)
	btn.pressed.emit()


func test_training_gate_including_debug_and_localized_targets() -> void:
	if not open():
		return
	for lang_code in ["en", "pl"]:
		TranslationServer.set_locale(lang_code)
		boot.hub.draw_page()
		for key in ["City", "Equipment"]:
			assert_true(boot.hub.sheet.get_node(key).disabled)
		for child in boot.hub.sheet.get_children():
			if child is Button:
				assert_false(child.text.contains("HUB_"))
				assert_true(Rect2(0,0,1280,720).encloses(child.get_rect()))
				assert_gte(child.size.y, 110.0)
	tap("Back")
	var store := ProfileService.slots.store
	var next := store.snapshot()
	next.state.trained = true
	assert_eq(store.commit(1, {"test": "trained"}, next, {}), OK)
	open()
	for key in ["City", "Equipment"]:
		tap(key)
		assert_eq(boot.hub.page, key)
		tap("Back")
	boot.hub._notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	assert_true(boot.get_node("Content").visible)


func test_profile_gear_trials_and_skills_use_same_slot() -> void:
	var store := ProfileService.slots.store
	assert_eq(ProfileService.change(["create", "Runa", 1, 0], store.token()), OK)
	var next := store.snapshot()
	preload("res://meta/player.gd").reward(next.state, 2332, 0)
	for grade in 5:
		assert_true(preload("res://meta/player.gd").buy(next.state, 0, grade + 1))
	assert_eq(store.commit(next.ledger.seq + 1, {"test": "trial"}, next, {}), OK)
	if not open():
		return
	assert_eq(boot.hub.sheet.get_node("Wallet").text, tr("HERO_CURRENCY") % [55,0,0])
	for key in ["Chest", "Workshop"]:
		tap(key)
		assert_true(boot.hub.sheet.get_node("Stock").text.contains("6"))
		tap("Back")
	tap("Training")
	tap("Trial0")
	var book := boot.get_node("PlayerBook")
	assert_eq(book.page, "trial")
	assert_eq(book.path, 0)
	for i in 5:
		book._back()
	assert_false(book.visible)
	await get_tree().process_frame
	open()
	tap("Skills")
	assert_eq(boot.get_node("PlayerBook").page, "skills")


func test_table_offers_and_return_with_both_variants() -> void:
	if not open():
		return
	tap("Table")
	assert_eq(boot.hub.page, "Offers")
	assert_null(ProfileService.recon)
	tap("Yard")
	assert_true(boot.notebook.sheet.has_node("Confirm"))
	boot.notebook._commit()
	assert_true(ProfileService.recon.panel().courtyard)
	boot._close_recon()
	assert_not_null(boot.hub)
	open()
	tap("Table")
	assert_true(boot.screen.practice)
	boot._close_plan()
	boot._close_recon()
	open()
	tap("Mail")
	tap("Offers")
	tap("Castle")
	boot.notebook._commit()
	assert_false(ProfileService.recon.panel().courtyard)
	boot._close_recon()
	open()
	tap("Info")
	assert_not_null(boot.notebook)
	boot._close_recon()
	if boot.hub != null:
		tap("Back")
	boot._open_plan()
	assert_false(boot.screen.practice)


func test_countdown_and_read_receipt_survive_return_without_paying_again() -> void:
	if not open():
		return
	tap("Back")
	assert_eq(ProfileService.change(["create","Runa",0,1], ProfileService.slots.store.token()), OK)
	boot._open_recon()
	boot._open_plan(true)
	boot._visit({}, false, 1)
	boot._leave_countdown()
	boot._close_recon()
	open()
	assert_true(boot.hub.sheet.has_node("Table/Progress"))
	assert_true(boot.hub.sheet.get_node("Skills").disabled)
	preload("countdown_clock.gd").elapse(ProfileService.recon.journey)
	boot._process(0.0)
	assert_eq(ProfileService.snapshot().gold, 120)
	assert_eq(boot.hub.unread(), 1)
	tap("Mail")
	tap("Reports")
	boot._open_archive(ProfileService.recon.journey.archive()[0].id)
	assert_not_null(boot.screen)
	boot._close_plan()
	boot._close_recon()
	if boot.hub != null:
		tap("Back")
	assert_eq(ProfileService.initialize(), OK)
	assert_eq(ProfileService.open_recon(), OK)
	open()
	assert_eq(boot.hub.unread(), 0)
	assert_eq(ProfileService.snapshot().gold, 120)
	tap("Table")
	assert_eq(boot.hub.page, "Offers")
	assert_true(boot.hub.sheet.has_node("Reset"))
	for child in boot.hub.sheet.get_children():
		if child is Label:
			assert_true(Rect2(0,0,1280,720).encloses(child.get_rect()), child.text)
	tap("Reset")
	assert_true(boot.notebook.sheet.has_node("Confirm"))
	boot.notebook._back()
	assert_true(ProfileService.recon.complete())


func test_offer_descriptions_fit_both_columns() -> void:
	if not open():
		return
	for locale in ["pl","en"]:
		TranslationServer.set_locale(locale)
		boot.hub._go("Offers")
		for child in boot.hub.sheet.get_children():
			if child is Label and child.position.y == 466:
				assert_lte(child.size.x, 356.0)


func test_legacy_window_continues_without_switch_or_reset() -> void:
	assert_eq(ProfileService.open_recon(), OK)
	var store := ProfileService.recon.slots.store
	var next := store.snapshot()
	var data: Dictionary = next.state.scenario
	data.location.erase("patrol_version")
	data.contract.window_s[1] = 180
	data.location.guards[1].shift[1] = 180
	data.plan.steps[3] = ["take", "ledger"]
	data.plan.steps[5] = ["exit", "east"]
	next.state.knowledge = preload("res://sim/map/castle.gd").project(data).snapshot()
	next.state.draft = data.plan.duplicate(true)
	next.state.draft.selected = 2
	assert_eq(store.commit(next.ledger.seq + 1, {"legacy": true}, next, {}), OK)
	assert_eq(ProfileService.open_recon(), OK)
	open()
	tap("Mail")
	tap("Offers")
	assert_false(boot.hub.sheet.has_node("Yard"))
	tap("Continue")
	assert_eq(boot.screen.board.view.window, [0,180])
	assert_eq(ProfileService.recon.slots.store.rev, store.rev)
