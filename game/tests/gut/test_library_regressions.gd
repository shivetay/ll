extends GutTest

const Boot = preload("res://ui/boot/boot.tscn")
const Library = preload("res://meta/city_library.gd")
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


func seed_profile() -> void:
	var store := ProfileService.slots.store
	var next := store.snapshot()
	ProfileService.Player.reward(next.state,0,100,200)
	assert_eq(store.commit(3,{"test":"contact"},next,{}),OK)
	assert_eq(ProfileService.open_recon(),OK)
	h.draw_page()


func heat(value: int) -> void:
	var store := ProfileService.slots.store
	var next := store.snapshot()
	next.state.profile.heat = value
	assert_eq(store.commit(next.ledger.seq+1,{"test":"heat"},next,{}),OK)


func test_samuel_and_informant_have_separate_heat_multipliers() -> void:
	seed_profile()
	for pair in [[0,21],[25,24],[49,24],[50,26],[75,28]]:
		heat(pair[0])
		assert_eq(h.run.offer("MAP").price,pair[1])
		if pair[0] >= 50:
			assert_eq(h.run.offer("FILE").price,28)


func test_stale_price_displays_new_total_before_retry() -> void:
	seed_profile()
	tap("library")
	tap("MAP")
	assert_true(h.sheet.get_node("Terms").text.contains("-21"))
	heat(50)
	tap("Accept")
	assert_eq(h.run.panel().gold,120)
	var terms: String = h.sheet.get_node("Terms").text
	assert_true(terms.contains("-26") and terms.contains("94"),terms)
	assert_true(terms.contains(h.city._time(h.run.panel().deadline)))
	tap("Accept")
	assert_eq(h.run.panel().gold,94)


func test_second_tap_on_borrow_cannot_return_the_book() -> void:
	seed_profile()
	tap("library")
	tap("loan")
	var box: Rect2 = h.sheet.get_node("Accept").get_rect()
	tap("Accept")
	var refund: Button = h.sheet.get_node("Accept")
	assert_false(box.intersects(refund.get_rect()))
	assert_eq(Library.status(h.state,"loan"),"active")
	assert_eq(h.state.profile.gold,190)
	tap("Accept")
	assert_eq(Library.status(h.state,"loan"),"returned")
	assert_eq(h.state.profile.gold,290)


func test_failed_job_displays_dawn_and_next_shift_in_card_and_calendar() -> void:
	seed_profile()
	tap("private")
	tap("job")
	tap("Accept")
	var store := ProfileService.slots.store
	var next := store.snapshot()
	Library.settle(next.state,{"contract":"DONE","courtyard":false,"outcome":"PARTIAL"})
	assert_eq(store.commit(next.ledger.seq+1,{"test":"failed"},next,{}),OK)
	tap("Back")
	tap("job")
	assert_false(h.sheet.has_node("Accept"))
	for page in ["Entry","Dates"]:
		assert_eq(h.page,page)
		for locale in ["pl","en"]:
			TranslationServer.set_locale(locale)
			h.draw_page()
			var text: String = h.sheet.get_node("Terms").text
			assert_true(text.contains(h.city._time(1440)),text)
			assert_true(text.contains(h.city._time(2160)),text)
			assert_false(text.contains("LIB_"))
		if page == "Entry":
			tap("Back")
			tap("Dates")
	var s: Dictionary = h.state.duplicate(true)
	for minute in [1259,1440,2159]:
		s.minute = minute
		assert_true(Library.quote(s,"job",false).is_empty())
	s.minute = 2160
	assert_false(Library.quote(s,"job",false).is_empty())
