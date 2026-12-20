extends GutTest

const Boot = preload("res://ui/boot/boot.tscn")
var lang: String
var original: String
var boot: Control
var book: Control


func before_each() -> void:
	lang = TranslationServer.get_locale()
	original = SaveService.directory
	SaveService.directory = "user://creator_%s_%s" % [OS.get_process_id(), Time.get_ticks_usec()]
	boot = Boot.instantiate()
	add_child_autofree(boot)
	boot.get_node("Content/Profile").pressed.emit()
	book = boot.get_node("PlayerBook")


func after_each() -> void:
	await get_tree().process_frame
	TranslationServer.set_locale(lang)
	SaveService.directory = original


func tap(key: String) -> void:
	var button: Button = book.sheet.get_node(key)
	assert_false(button.disabled, key)
	button.pressed.emit()


func test_back_selection_final_confirmation_and_resume() -> void:
	var field: LineEdit = book.sheet.get_node("Name")
	field.text = " Runa "
	field.text_changed.emit(field.text)
	tap("Card1")
	tap("Next")
	tap("Look2")
	tap("Back")
	tap("Back")
	assert_eq(book.sheet.get_node("Name").text, " Runa ")
	tap("Card2")
	tap("Next")
	tap("Next")
	assert_eq(ProfileService.snapshot().gold, 0)
	tap("Next")
	assert_eq(ProfileService.snapshot().gold, 90)
	tap("Back")
	await get_tree().process_frame
	assert_true(boot.get_node("Content").visible)
	assert_eq(ProfileService.initialize(), OK)
	assert_eq(ProfileService.slots.store.data.state.hero.look, 2)
	boot.get_node("Content/Profile").pressed.emit()
	book = boot.get_node("PlayerBook")
	tap("Next")
	tap("Card5")
	assert_true(book.sheet.get_node("Next").disabled)
	assert_eq(ProfileService.snapshot().gold, 90)


func test_localized_creator_and_skill_catalog() -> void:
	for lang_id in ["pl", "en"]:
		TranslationServer.set_locale(lang_id)
		book.draw_page()
		for i in 9:
			tap("Card%d" % i)
			for prefix in ["ORIGIN","TRAIT","GIFT","PATH","TASK","SKILLS"]:
				var key := "HERO_%s%d" % [prefix,i]
				assert_ne(tr(key), key)
			assert_eq(tr("HERO_SKILLS%d" % i).split("|").size(), 6)
			assert_eq(tr("HERO_TASK%d" % i).split("|").size(), 4)
		for child in book.sheet.get_children():
			if child is Button:
				assert_true(Rect2(0,0,1280,720).encloses(child.get_rect()), child.name)
				assert_gte(child.size.y, 96.0)


func test_trial_requires_correct_plan_and_separate_purchase() -> void:
	book.title = "Anna"
	book.draw_page()
	for i in 3:
		tap("Next")
	var store := ProfileService.slots.store
	var next := store.snapshot()
	book.Player.reward(next.state, 28204, 0)
	assert_eq(store.commit(next.ledger.seq + 1, {"test": 3}, next, {}), OK)
	tap("Back")
	await get_tree().process_frame
	boot.get_node("Content/Profile").pressed.emit()
	book = boot.get_node("PlayerBook")
	tap("Next")
	tap("Card1")
	for i in 5:
		tap("Next")
	tap("Next")
	for i in [3,0,1,2]:
		tap("Step%d" % i)
	tap("Next")
	assert_false(store.data.state.hero.mastered[1])
	for i in 4:
		tap("Step%d" % i)
	tap("Next")
	assert_eq(store.data.state.ranks[1], 5)
	assert_true(store.data.state.hero.mastered[1])
	tap("Next")
	assert_eq(store.data.state.ranks[1], 6)
	tap("Back")
	tap("Next")
	tap("Next")
	assert_eq(store.data.state.ranks[1], 0)
	assert_true(store.data.state.hero.mastered[1])


func test_all_details_and_stats_in_both_languages() -> void:
	book.title = "Anna"
	book.draw_page()
	for i in 3:
		tap("Next")
	for locale in ["pl","en"]:
		TranslationServer.set_locale(locale)
		tap("Stats")
		tap("Back")
		tap("Next")
		for i in 9:
			tap("Card%d" % i)
			tap("Effects")
			for child in book.sheet.get_children():
				if child is Label:
					assert_false(child.text.begins_with("HERO_"))
					assert_lte(child.get_rect().end.y, 720.0)
			tap("Back")
			tap("Back")
			await get_tree().process_frame
		tap("Back")
