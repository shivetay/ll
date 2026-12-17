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


func test_trial_repeats_without_writing_visit_or_resetting_selection() -> void:
	await _tap("Step1")
	assert_eq(boot._flush(), OK)
	var store = boot.notebook.run.journey.store
	var before: Dictionary = store.snapshot()
	await _tap("Trial")
	var report: Dictionary = boot.screen._report.duplicate(true)
	assert_true(report.dry)
	await _tap("EditCopy")
	assert_eq(boot.screen.editor.selected, 1)
	await _tap("Trial")
	assert_eq_deep(boot.screen._report, report)
	assert_true(store.snapshot() == before)


func test_forecast_does_not_run_on_selection_and_compares_pinned_plan() -> void:
	var p: CanvasLayer = boot.screen
	assert_true(p.board.has_node("Forecast"))
	if not p.board.has_node("Forecast"):
		return
	var version: int = p.forecast.version
	await _tap("Step0")
	assert_eq(p.forecast.version, version)
	await _tap("Forecast")
	await _tap("Pin")
	var back: Button = p.board.get_node("Back")
	var limit := Time.get_ticks_msec() + 12000
	while p.forecast.summary.get("count", 0) < 16 and Time.get_ticks_msec() < limit:
		await get_tree().process_frame
	assert_same(p.board.get_node("Back"), back)
	await _tap("Back")
	for id in ["Time", "MinutePlus", "ApplyTime"]:
		await _tap(id)
	assert_gt(p.forecast.version, version)
	assert_eq(p.forecast.summary, {})
	var end := Time.get_ticks_msec() + 12000
	while p.forecast.summary.get("count", 0) < 16 and Time.get_ticks_msec() < end:
		await get_tree().process_frame
	assert_eq(p.forecast.summary.get("count"), 16)
	assert_eq(p.forecast.baseline.get("count"), 16)
	await _tap("Forecast")
	for locale in ["pl", "en"]:
		TranslationServer.set_locale(locale)
		await get_tree().process_frame
		for child in p.board.get_children():
			if child is Button or child is Label:
				assert_false(child.text.contains("PLAN_"), child.text)
				assert_true(Rect2(0, 0, 1280, 720).encloses(child.get_rect()), child.text)
