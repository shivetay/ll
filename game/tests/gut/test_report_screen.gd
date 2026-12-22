extends GutTest

const Boot = preload("res://ui/boot/boot.tscn")
var original: String
var lang: String
var boot: Control


func before_each() -> void:
	original = SaveService.directory
	lang = TranslationServer.get_locale()
	SaveService.directory = "user://timer_%s_%s" % [OS.get_process_id(), Time.get_ticks_usec()]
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


const Fake = preload("countdown_clock.gd")


func _launch() -> void:
	await _tap("Execute")
	await _tap("Launch")
	await _tap("CancelLaunch")
	assert_eq(boot.notebook.run.slots.store.data.visits.phase, "draft")
	await _tap("Launch")
	var button: Button = boot.screen.board.get_node("ConfirmLaunch")
	button.pressed.emit()
	button.pressed.emit()
	await get_tree().process_frame
	assert_not_null(boot.countdown)
	assert_null(boot.screen)


func _reveal() -> void:
	await _launch()
	Fake.elapse(boot.notebook.run.journey)
	boot._process(0.0)


func test_report_playback_and_archive_do_not_write() -> void:
	await _reveal()
	var store: RefCounted = boot.notebook.run.slots.store
	var snapshot: Dictionary = store.snapshot()
	var board: Control = boot.screen.board
	assert_true(board.has_node("Balance"))
	if not board.has_node("Balance"):
		return
	await _tap("Balance")
	await _tap("Timeline")
	await _tap("Route")
	assert_eq(board.get_node("Playback")._time, 0.0)
	await _tap("NextEvent")
	assert_gt(board.get_node("Playback")._time, 0.0)
	await _tap("Speed")
	await _tap("Play")
	await _tap("Play")
	board.get_node("Seek").value = 40
	assert_eq(board.get_node("Playback")._time, 40.0)
	await _tap("Summary")
	await _tap("Route")
	assert_eq(board.get_node("Playback")._time, 40.0)
	await _tap("Summary")
	await _tap("Notebook")
	for id in ["Archive", "Entry0"]:
		boot.notebook.sheet.get_node(id).pressed.emit()
		await get_tree().process_frame
	assert_eq(boot.screen._report.visit_id, store.data.visits.id)
	assert_eq_deep(store.snapshot(), snapshot)


func test_revision_returns_to_editor_without_launch() -> void:
	boot._close_plan()
	var run: RefCounted = boot.notebook.run
	assert_eq(run.apply(run.variant()), OK)
	boot._open_plan(true)
	await _reveal()
	assert_true(boot.screen.board.has_node("Revise"))
	if boot.screen.board.has_node("Revise"):
		await _tap("Revise")
		assert_eq(run.slots.store.data.visits.phase, "draft")
		assert_eq(boot.screen.editor.start, 2400)
		assert_eq(run.slots.store.data.visits.attempt, 1)
		assert_true(boot.screen.board.has_node("Execute"))


func test_plan_and_replay_stay_in_bounds_in_both_languages() -> void:
	await _reveal()
	for locale in ["pl", "en"]:
		TranslationServer.set_locale(locale)
		await get_tree().process_frame
		for id in ["Result", "Balance", "Timeline", "ReportNext", "ReportPrev", "Route", "Summary"]:
			await _tap(id)
			for node in boot.screen.board.get_children():
				if node is Button or node is Label:
					assert_false(node.text.contains("LOG_") or node.text.contains("PLAN_"), node.text)
					assert_true(Rect2(0, 0, 1280, 720).encloses(node.get_rect()), node.text)


func test_profile_balance_is_localized_and_read_only() -> void:
	boot._close_plan()
	assert_eq(ProfileService.change(["create","Runa",0,0],ProfileService.slots.store.token()),OK)
	boot._open_plan(true)
	await _reveal()
	var snapshot := ProfileService.slots.store.snapshot()
	for locale in ["pl","en"]:
		TranslationServer.set_locale(locale)
		await get_tree().process_frame
		await _tap("Balance")
		var found := false
		for node in boot.screen.board.get_children():
			if node is Label:
				assert_false(node.text.contains("BILL_"),node.text)
				if node.text.contains("55 → 127"):
					found = true
					assert_true(node.text.contains("Grzywna" if locale == "pl" else "Fine"))
				assert_true(Rect2(0,0,1280,720).encloses(node.get_rect()),node.text)
		assert_true(found)
		await _tap("Result")
	assert_eq_deep(ProfileService.slots.store.snapshot(),snapshot)
