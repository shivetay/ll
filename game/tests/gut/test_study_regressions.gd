extends GutTest

const Boot = preload("res://ui/boot/boot.tscn")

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
	ProfileService.Player.reward(next.state,200000,1600,30000)
	assert_eq(store.commit(2,{"test":"trained"},next,{}),OK)
	boot._services()
	h = boot.hub
	tap("Study")


func after_each() -> void:
	TranslationServer.set_locale(lang)
	SaveService.directory = old


func tap(key: String) -> void:
	var btn: Button = h.sheet.get_node(key)
	assert_false(btn.disabled,key)
	btn.pressed.emit()


func test_m0_intent_resumes_after_late_book_purchase() -> void:
	for i in 2:
		assert_eq(ProfileService.change(["city","room"],ProfileService.slots.store.token()),OK)
	tap("BOOKS")
	tap("buy-1")
	var before: int = h.state.minute
	assert_eq(before,2880)
	var plan: Dictionary = ProfileService.journey.scenario.plan.duplicate(true)
	plan.selected = 2
	assert_eq(ProfileService.journey.prepare(plan,false),OK)
	assert_eq(ProfileService.initialize(),OK)
	var data := ProfileService.slots.store.data
	assert_eq(data.visits.phase,"revealed")
	assert_eq(data.state.minute,before)
	assert_eq(data.state.study.books["0"],before)
	assert_eq(ProfileService.initialize(),OK)
	assert_eq(ProfileService.slots.store.data.visits.history.size(),1)


func test_source_tap_cannot_buy_the_most_expensive_book() -> void:
	tap("Item7")
	var box: Rect2 = h.sheet.get_node("Source").get_rect()
	var initial: int = h.state.profile.gold
	tap("Source")
	var buy: Button = h.sheet.get_node("buy-1")
	assert_false(box.intersects(buy.get_rect()))
	if buy.get_rect().has_point(box.get_center()):
		buy.pressed.emit()
	assert_eq(h.state.profile.gold,initial)


func test_challenged_north_rumour_does_not_inherit_south_proof() -> void:
	assert_eq(ProfileService.open_recon(),OK)
	var run := ProfileService.recon
	assert_eq(run.confirm(run.offer("FILE")),OK)
	tap("MAPS")
	tap("Item1")
	assert_true(h.sheet.get_node("Item1").text.contains(tr("REC_CHALLENGED")))
	assert_false(h.sheet.get_node("Detail").text.contains(tr("REC_PROOF")))
	assert_true(h.sheet.get_node("Item2").text.contains(tr("REC_PROOF")))


func test_notebook_returns_to_selected_library_note() -> void:
	assert_eq(ProfileService.open_recon(),OK)
	tap("MAPS")
	tap("Item1")
	tap("Notebook")
	boot._close_recon()
	h = boot.hub
	assert_eq(h.page,"Study")
	assert_eq(h.study.tab,3)
	assert_eq(h.study.index,1)
	if h.page == "Study":
		tap("Back")
		assert_eq(h.page,"Home")


func test_archive_duration_in_both_purchase_screens_matches_receipt() -> void:
	var store := ProfileService.slots.store
	var next := store.snapshot()
	for i in range(1,6):
		assert_true(ProfileService.Player.Study.apply(next.state,"build",i))
		for j in ProfileService.Player.Study.Data.STEPS[i]:
			ProfileService.Player.Study.advance(next.state,"DONE")
	assert_eq(store.commit(3,{"test":"archive"},next,{}),OK)
	assert_eq(ProfileService.open_recon(),OK)
	tap("Back")
	tap("City")
	tap("alley")
	tap("RUMOUR")
	assert_true(h.sheet.get_children().any(func(n): return n is Label and n.text.contains("48 h")))
	tap("Back")
	tap("Back")
	tap("Back")
	tap("Info")
	var notebook: Control = boot.notebook
	var run := ProfileService.recon
	notebook._ask(run.offer("RUMOUR"))
	notebook.refresh()
	assert_true(notebook.sheet.get_children().any(func(n): return n is Label and n.text.contains("48 h")))
	assert_eq(run.confirm(run.offer("RUMOUR")),OK)
	assert_eq(run.panel().notes.back().until-run.panel().now,2880)


func test_partial_day_left_caps_rumour_at_contract_deadline() -> void:
	var rules = preload("res://sim/recon/recon.gd")
	for pair in [[0,720],[2,720],[3,2160],[4,2160],[5,2880]]:
		var bonus: int = rules.library_bonus(pair[0])
		assert_eq(rules.rumour_until(960,3840,bonus)-960,pair[1])
		assert_eq(rules.rumour_until(3540,3840,bonus),3840)
