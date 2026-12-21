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


func test_map_and_service_targets_in_both_languages() -> void:
	for code in ["pl","en"]:
		TranslationServer.set_locale(code)
		h.draw_page()
		for place in ["alley","inn","shop","hall","market","masters","library","private","calendar"]:
			assert_true(h.sheet.has_node(place),place)
			if not h.sheet.has_node(place):
				return
			tap(place)
			for node in h.sheet.get_children():
				if node is Label or node is Button:
					assert_false(node.text.contains("CITY_"),node.text)
					assert_true(Rect2(0,0,1280,720).encloses(node.get_rect()),node.text)
				if node is Button:
					assert_gte(node.size.y,96.0)
			tap("Back")
			assert_eq(h.page,"City")


func test_confirm_cancel_stale_token_and_reload() -> void:
	tap("shop")
	tap("pick")
	tap("Back")
	assert_eq(ProfileService.snapshot().gold,90)
	tap("pick")
	var store := ProfileService.slots.store
	assert_eq(ProfileService.change(["city","meal"],store.token()),OK)
	tap("Accept")
	assert_eq(ProfileService.snapshot().gold,80)
	tap("pick")
	var token := store.token()
	tap("Accept")
	assert_ne(ProfileService.change(["city","pick"],token),OK)
	assert_eq(ProfileService.initialize(),OK)
	assert_eq(ProfileService.snapshot().gold,68)
	assert_eq(ProfileService.slots.store.data.state.hero.kit.picks,4)


func test_information_rechecks_heat_and_debits_only_scenario() -> void:
	assert_eq(ProfileService.open_recon(),OK)
	var run := ProfileService.recon
	var offer := run.offer("FILE")
	var store := ProfileService.slots.store
	var next := store.snapshot()
	next.state.profile.heat = 50
	assert_eq(store.commit(3,{"test":"heat"},next,{}),OK)
	assert_ne(run.confirm(offer),OK)
	assert_eq(run.offer("FILE").price,28)
	h.draw_page()
	tap("inn")
	tap("FILE")
	tap("Accept")
	assert_eq(run.panel().gold,92)
	assert_eq(ProfileService.snapshot().gold,90)
	assert_false(run.offer("FILE").allowed)


func test_single_visit_consumes_meal_once_across_restart() -> void:
	var store := ProfileService.slots.store
	assert_eq(ProfileService.change(["city","meal"],store.token()),OK)
	assert_eq(ProfileService.open_recon(),OK)
	var run := ProfileService.recon
	var plan: Dictionary = run.journey.scenario.plan.duplicate(true)
	plan.selected = 0
	assert_eq(ProfileService.visit(plan,false,true),OK)
	assert_ne(ProfileService.change(["city","room"],store.token()),OK)
	assert_eq(Fake.complete(run.journey),OK)
	assert_eq(ProfileService.collect(),OK)
	assert_eq(store.data.state.minute,2400)
	assert_eq(store.data.state.city.closed,1)
	assert_false(store.data.state.city.meal)
	assert_eq(ProfileService.initialize(),OK)
	assert_eq(ProfileService.open_recon(),OK)
	assert_eq(ProfileService.slots.store.data.state.minute,2400)


func test_lost_reply_and_rejected_write_cannot_duplicate_trade() -> void:
	var store := ProfileService.slots.store
	var token := store.token()
	store.cut = "manifest"
	assert_ne(ProfileService.change(["city","pick"],token),OK)
	assert_eq(ProfileService.snapshot().gold,90)
	store.cut = "response"
	assert_eq(ProfileService.change(["city","pick"],token),OK)
	assert_ne(ProfileService.change(["city","pick"],token),OK)
	assert_eq(ProfileService.initialize(),OK)
	assert_eq(ProfileService.snapshot().gold,78)
	assert_eq(ProfileService.slots.store.data.state.hero.kit.picks,4)


func test_public_schedule_and_separate_deadline_survive_city_wait() -> void:
	assert_eq(ProfileService.open_recon(),OK)
	var run := ProfileService.recon
	var before := run.panel()
	h.draw_page()
	tap("calendar")
	assert_true(h.sheet.has_node("Schedule"))
	if not h.sheet.has_node("Schedule"):
		return
	tap("Schedule")
	assert_true(h.sheet.get_node("Deadline").text.contains("M1"))
	for who: String in ProfileService.Player.City.Data.SHIFTS:
		assert_true(h.sheet.has_node(who))
	tap("Back")
	tap("Wait0")
	tap("Accept")
	assert_eq(h.state.minute,1440)
	assert_eq_deep(run.panel(),before)


func test_city_landmarks_use_separate_touch_targets_on_one_map() -> void:
	for code in ["pl","en"]:
		TranslationServer.set_locale(code)
		h.draw_page()
		var map: Node = h.sheet.get_node_or_null("Ravengrad")
		assert_true(map is TextureRect)
		if not map is TextureRect:
			return
		assert_not_null(map.texture)
		var targets: Array[Rect2] = []
		assert_false(map.get_rect().intersects(h.sheet.get_node("calendar").get_rect()))
		for place: String in ProfileService.Player.City.Data.PLACES:
			var btn: Button = h.sheet.get_node(place)
			var box := btn.get_rect()
			assert_true(map.get_rect().encloses(box),place)
			assert_gte(box.size.y,96.0)
			assert_false(btn.accessibility_name.is_empty())
			for previous in targets:
				assert_false(box.intersects(previous),place)
			targets.append(box)
		assert_eq(targets.size(),8)
