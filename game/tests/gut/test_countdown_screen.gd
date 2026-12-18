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


func test_navigation_keeps_single_visit_and_hides_report() -> void:
	await _launch()
	var run: RefCounted = boot.notebook.run
	var pending: Dictionary = run.slots.store.data.visits.pending
	assert_eq(ProfileService.visit({}, false), ERR_BUSY)
	boot.countdown._notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await get_tree().process_frame
	assert_true(boot.notebook.sheet.get_node("SCOUT").disabled)
	assert_true(boot.notebook.sheet.has_node("Plan/Progress"))
	assert_false(boot.notebook.sheet.has_node("Variant"))
	boot._close_recon()
	assert_true(boot.has_node("Content/Plan/Progress"))
	boot._open_plan()
	assert_eq(run.journey.report(), {})
	assert_eq(boot.countdown._time.text, boot.get_node("Content/Plan").text.right(5))
	Fake.elapse(run.journey)
	boot._process(0.0)
	assert_null(boot.countdown)
	assert_false(boot.has_node("Content/Plan/Progress"))
	assert_eq_deep(boot.screen._report, pending.report)
	assert_eq(run.slots.store.data.visits.history, [pending])


func test_cold_boot_opens_saved_report() -> void:
	await _launch()
	var visit: Dictionary = boot.notebook.run.slots.store.data.visits
	Fake.Clock._starts.erase(visit.id)
	remove_child(boot)
	boot = Boot.instantiate()
	add_child_autofree(boot)
	assert_null(boot.countdown)
	assert_not_null(boot.screen)
	assert_eq_deep(boot.screen._report, visit.pending.report)


func test_lost_response_at_zero_reopens_saved_result() -> void:
	await _launch()
	var run: RefCounted = boot.notebook.run
	var pending: Dictionary = run.slots.store.data.visits.pending
	run.slots.store.cut = "response"
	Fake.elapse(run.journey)
	boot._process(0.0)
	assert_not_null(boot.screen)
	if boot.screen != null:
		assert_eq_deep(boot.screen._report, pending.report)
		assert_eq(boot.notebook.run.slots.store.data.visits.history, [pending])
