extends GutTest

const Boot = preload("res://ui/boot/boot.tscn")
const Fake = preload("countdown_clock.gd")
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
	assert_eq(store.commit(2,{"test":"trained"},next,{}),OK)
	boot._services()
	h = boot.hub
	tap("City")


func after_each() -> void:
	TranslationServer.set_locale(lang)
	SaveService.directory = old


func tap(key: String) -> void:
	var btn: Button = h.sheet.get_node(key)
	assert_false(btn.disabled,key)
	btn.pressed.emit()


func test_public_catalogue_and_private_gate_in_both_languages() -> void:
	for code in ["pl","en"]:
		TranslationServer.set_locale(code)
		tap("library")
		tap("chronicle")
		assert_false(h.sheet.get_node("Detail").text.contains("LIB_"))
		tap("Back")
		tap("history")
		if code == "pl":
			tap("Accept")
		assert_false(h.sheet.has_node("Accept"))
		assert_eq(h.state.profile.gold,75)
		tap("Back")
		tap("Back")
		tap("private")
		assert_true(h.sheet.get_node("job").disabled)
		tap("Back")


func test_plan_bills_only_current_m1_once() -> void:
	assert_eq(ProfileService.open_recon(),OK)
	var run := ProfileService.recon
	h.draw_page()
	tap("library")
	tap("MAP")
	tap("Accept")
	assert_eq(h.state.profile.gold,90)
	assert_eq(run.panel().gold,99)
	assert_false(run.offer("MAP").allowed)
	assert_eq(run.panel().notes.filter(func(n): return n.source == "ARCHIVE").size(),3)
	tap("MAP")
	assert_false(h.sheet.has_node("Accept"))


func test_bath_contract_survives_rank_loss_and_is_on_calendar() -> void:
	var store := ProfileService.slots.store
	var next := store.snapshot()
	ProfileService.Player.reward(next.state,0,100)
	assert_eq(store.commit(3,{"test":"rank"},next,{}),OK)
	h.draw_page()
	tap("private")
	tap("Site")
	tap("job")
	assert_false(h.state.has("library"))
	tap("Accept")
	assert_true(h.state.library.job.yard)
	next = store.snapshot()
	ProfileService.Player.reward(next.state,0,-100)
	assert_eq(store.commit(5,{"test":"loss"},next,{}),OK)
	tap("Back")
	tap("brief")
	assert_true(h.sheet.has_node("Board"))
	tap("Board")
	assert_true(h.sheet.get_node("Hugo").text.contains(tr("LOG_YARD")))
	tap("Back")
	tap("Back")
	tap("Dates")
	assert_true(h.sheet.get_node("Terms").text.contains(tr("LOG_YARD")))
	tap("Back")
	assert_eq(h.page,"Catalogue")


func test_yard_plan_rechecks_scenario_and_profile_before_debit() -> void:
	assert_eq(ProfileService.open_recon(),OK)
	var run := ProfileService.recon
	assert_eq(run.apply(run.variant()),OK)
	h.draw_page()
	tap("library")
	tap("MAP")
	assert_eq(run.apply(run.variant()),OK)
	tap("Accept")
	assert_eq(run.panel().gold,120)
	assert_false(h.sheet.has_node("Accept"))
	tap("Back")
	tap("Site")
	tap("MAP")
	assert_eq(ProfileService.change(["city","meal"],ProfileService.slots.store.token()),OK)
	tap("Accept")
	assert_eq(run.panel().gold,120)


func test_echo_opens_historical_site_without_access_to_new_purse() -> void:
	assert_eq(ProfileService.open_recon(),OK)
	var run := ProfileService.recon
	var plan: Dictionary = run.journey.scenario.plan.duplicate(true)
	plan.selected = 0
	assert_eq(ProfileService.visit(plan,false,true),OK)
	assert_eq(Fake.complete(run.journey),OK)
	assert_eq(ProfileService.collect(),OK)
	assert_eq(run.restart(),OK)
	assert_eq(run.apply(run.variant()),OK)
	h.draw_page()
	tap("market")
	tap("echoes")
	tap("Library")
	assert_false(h.library.yard)
	assert_true(h.sheet.get_node("Site").disabled)
	tap("MAP")
	assert_false(h.sheet.has_node("Accept"))
	tap("Back")
	tap("Back")
	assert_eq(h.page,"Echoes")


func check_layout() -> void:
	for node in h.sheet.get_children():
		if node is Label or node is Button:
			assert_false(node.text.contains("LIB_"),node.text)
			assert_true(Rect2(0,0,1280,720).encloses(node.get_rect()),node.text)
		if node is Button:
			assert_gte(node.size.y,96.0)
			assert_false(node.accessibility_name.is_empty())


func test_catalogue_cards_fit_in_both_languages() -> void:
	var store := ProfileService.slots.store
	var next := store.snapshot()
	ProfileService.Player.reward(next.state,0,100,200)
	next.state.hero.trust.Helena = 60
	assert_eq(store.commit(3,{"test":"contact"},next,{}),OK)
	for code in ["pl","en"]:
		TranslationServer.set_locale(code)
		h.draw_page()
		tap("library")
		check_layout()
		for key in ["chronicle","history","recipes","loan","archive","MAP","Dates"]:
			tap(key)
			check_layout()
			tap("Back")
		tap("Back")
		tap("private")
		for key in ["rumour","job"]:
			tap(key)
			check_layout()
			tap("Back")
		tap("Back")
