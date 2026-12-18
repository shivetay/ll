extends GutTest

const Boot = preload("res://ui/boot/boot.tscn")
var original: String
var lang: String
var boot: Control


func before_each() -> void:
	original = SaveService.directory
	lang = TranslationServer.get_locale()
	SaveService.directory = "user://forecast_%s_%s" % [OS.get_process_id(), Time.get_ticks_usec()]
	boot = Boot.instantiate()
	add_child_autofree(boot)
	boot._open_recon()
	boot._open_plan(true)


func after_each() -> void:
	SaveService.directory = original
	TranslationServer.set_locale(lang)


func _tap(id: String) -> void:
	boot.screen.board.get_node(id).pressed.emit()
	await get_tree().process_frame


func test_preparation_does_not_launch_and_bag_survives_close() -> void:
	await _tap("Execute")
	var board: Control = boot.screen.board
	assert_true(board.has_node("Launch"))
	if not board.has_node("Launch"):
		return
	assert_eq(boot.notebook.run.slots.store.data.visits.attempt, 0)
	await _tap("Bag_tool")
	await _tap("Bag_key")
	await _tap("Bag_rope")
	await _tap("Bag_sleep")
	assert_false(board.has_node("Launch"))
	assert_eq(boot.notebook.run.panel().gold, 120)
	await _tap("Pack")
	assert_true(board.has_node("Launch"))
	await _tap("Bag_lure")
	await _tap("GoldPlus")
	await _tap("Back")
	boot.screen._back()
	boot._open_plan(true)
	assert_eq(boot.screen.draft().bag.lure, 1)
	assert_eq(boot.screen.draft().bag.gold, 1)
	await _tap("Execute")
	await _tap("Launch")
	await _tap("ConfirmLaunch")
	assert_not_null(boot.countdown)
	preload("countdown_clock.gd").elapse(boot.notebook.run.journey)
	boot._process(0.0)
	assert_true(boot.notebook.run.complete())
	var report: Dictionary = boot.notebook.run.journey.report()
	assert_eq(report.kit.refund, 1)
	assert_eq(report.kit.gold, 120)


func test_bag_controls_fit_both_languages() -> void:
	await _tap("Execute")
	for locale in ["pl", "en"]:
		TranslationServer.set_locale(locale)
		await get_tree().process_frame
		assert_true(boot.screen.board.has_node("Pack"))
		for child in boot.screen.board.get_children():
			if child is Button or child is Label:
				assert_false(child.text.contains("PLAN_"), child.text)
				assert_true(Rect2(0, 0, 1280, 720).encloses(child.get_rect()), child.text)
				if child is Button:
					assert_gte(child.size.y, 96.0)
