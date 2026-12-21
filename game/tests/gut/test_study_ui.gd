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


func test_six_tabs_accessible_in_polish_and_english() -> void:
	assert_eq(ProfileService.open_recon(),OK)
	for locale in ["pl","en"]:
		TranslationServer.set_locale(locale)
		for key in ["RESEARCH","BOOKS","SCRIPTS","MAPS","RECIPES","BUILD"]:
			tap(key)
			var boxes: Array[Rect2] = []
			for node in h.sheet.get_children():
				if node is Label or node is Button:
					assert_false(node.text.contains("ST_"),node.text)
					assert_true(Rect2(0,0,1280,720).encloses(node.get_rect()),node.text)
				if node is Button:
					assert_gte(node.size.y,96.0)
					for box in boxes:
						assert_false(box.intersects(node.get_rect()),node.text)
					boxes.append(node.get_rect())
	tap("Back")
	assert_eq(h.page,"Home")


func test_book_note_research_and_stale_price() -> void:
	tap("BUILD")
	tap("build-1")
	tap("BOOKS")
	var before: int = h.state.profile.gold
	assert_eq(ProfileService.change(["city","meal"],ProfileService.slots.store.token()),OK)
	tap("buy-1")
	assert_eq(h.state.profile.gold,before-10)
	tap("buy-1")
	tap("read-1")
	tap("RESEARCH")
	tap("research-1")
	assert_eq(h.state.profile.gold,before-510)
	assert_false(h.sheet.has_node("research-1"))


func test_translation_and_symbols_exclude_each_other() -> void:
	tap("BUILD")
	tap("build-1")
	tap("SCRIPTS")
	var before: int = h.state.profile.gold
	tap("solve0")
	assert_eq(h.state.profile.gold,before)
	assert_eq(h.sheet.get_node("Notice").text,tr("ST_WRONG"))
	tap("solve2")
	assert_false(h.sheet.has_node("translate-1"))
	tap("Item1")
	tap("translate-1")
	assert_eq(h.state.profile.gold,before-200)
	assert_false(h.sheet.has_node("solve0"))
	tap("Item3")
	assert_false(h.sheet.has_node("translate-1"))
