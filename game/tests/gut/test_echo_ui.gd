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
	SaveService.directory = "user://echo_ui_%s_%s" % [OS.get_process_id(),Time.get_ticks_usec()]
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


func test_stock_hold_cancel_and_fee_preview_in_both_languages() -> void:
	for code in ["pl","en"]:
		TranslationServer.set_locale(code)
		tap("alley")
		assert_true(h.sheet.has_node("delivery"))
		if not h.sheet.has_node("delivery"):
			return
		tap("delivery")
		tap("Hold0")
		var before := ProfileService.snapshot()
		tap("Back")
		assert_eq_deep(ProfileService.snapshot(),before)
		tap("Hold0")
		tap("Approve")
		assert_lt(ProfileService.snapshot().gold,before.gold)
		tap("CancelHold")
		tap("Approve")
		assert_eq(h.state.delivery.held,"")
		tap("Back")
		tap("Back")


func test_echo_projection_navigation_and_memory() -> void:
	assert_eq(ProfileService.open_recon(),OK)
	var run := ProfileService.recon
	var plan: Dictionary = run.journey.scenario.plan.duplicate(true)
	plan.selected = 0
	assert_eq(ProfileService.visit(plan,false,true),OK)
	assert_eq(Fake.complete(run.journey),OK)
	assert_eq(ProfileService.collect(),OK)
	h.draw_page()
	tap("market")
	assert_true(h.sheet.has_node("echoes"))
	if not h.sheet.has_node("echoes"):
		return
	tap("echoes")
	var before := ProfileService.slots.store.token()
	tap("NextDay")
	tap("Forecast")
	assert_eq(ProfileService.slots.store.token(),before)
	tap("Contacts")
	tap("Borys")
	assert_true(h.state.echoes[run.journey.report().visit_id].people.has("Borys"))
	tap("Back")
	tap("Chances")
	for code in ["pl","en"]:
		TranslationServer.set_locale(code)
		h.draw_page()
		for node in h.sheet.get_children():
			if node is Label or node is Button:
				assert_false(node.text.contains("ECHO_"))
				assert_true(Rect2(0,0,1280,720).encloses(node.get_rect()))
	tap("Back")
	tap("Back")
	assert_eq(h.page,"District")


func test_report_forecast_does_not_cover_controls_or_change_state() -> void:
	assert_eq(ProfileService.open_recon(),OK)
	var run := ProfileService.recon
	var plan: Dictionary = run.journey.scenario.plan.duplicate(true)
	plan.selected = 0
	assert_eq(ProfileService.visit(plan,false,true),OK)
	assert_eq(Fake.complete(run.journey),OK)
	assert_eq(ProfileService.collect(),OK)
	h._route("Table")
	var board: Control = boot.screen.board
	var before := ProfileService.slots.store.token()
	board.get_node("Echo").pressed.emit()
	await get_tree().process_frame
	for code in ["en","pl"]:
		TranslationServer.set_locale(code)
		await get_tree().process_frame
		var right: Control = board.get_node("MoreDays")
		for line in board.get_children():
			if line is Label and line.text.contains("H "):
				assert_false(line.get_rect().intersects(right.get_rect()),line.text)
		right.pressed.emit()
		await get_tree().process_frame
	assert_eq(boot.screen.log_panel.echo_days,3)
	assert_eq(ProfileService.slots.store.token(),before)


func test_archived_castle_cannot_buy_information_for_new_yard() -> void:
	assert_eq(ProfileService.open_recon(),OK)
	var run := ProfileService.recon
	var plan: Dictionary = run.journey.scenario.plan.duplicate(true)
	plan.selected = 0
	assert_eq(ProfileService.visit(plan,false,true),OK)
	assert_eq(Fake.complete(run.journey),OK)
	assert_eq(ProfileService.collect(),OK)
	var id: String = run.journey.report().visit_id
	assert_eq(run.restart(),OK)
	assert_eq(run.apply(run.variant()),OK)
	h.draw_page()
	tap("market")
	tap("echoes")
	tap("Chances")
	assert_false(h.state.echoes[id].yard)
	assert_true(run.panel().courtyard)
	var request := run.offer("FILE")
	assert_true(request.allowed)
	request.echo_id = id
	assert_eq(run.confirm(request),ERR_INVALID_DATA)
	var news: Button = h.sheet.get_node("News")
	assert_true(news.disabled)
	news.pressed.emit()
	if h.sheet.has_node("Accept"):
		tap("Accept")
	assert_eq(run.panel().gold,120)
	assert_ne(run.panel().wire,"PROOF")
