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


func test_unacknowledged_intent_blocks_m0_until_reconciled() -> void:
	var store: RefCounted = boot.notebook.run.slots.store
	store.cut = "response"
	await _tap("Execute")
	await _tap("Launch")
	await _tap("ConfirmLaunch")
	boot._close_plan()
	boot._close_recon()
	boot._open_plan()
	assert_eq(ProfileService.visit(boot.screen.draft(), false), ERR_BUSY)
	assert_eq(ProfileService.journey.store.data.visits.phase, "draft")
	boot._close_plan()
	boot._open_recon()
	var run: RefCounted = boot.notebook.run
	assert_true(run.journey.counting())
	assert_eq(Fake.complete(run.journey), OK)
	assert_eq(run.slots.store.data.visits.history.size(), 1)


func test_retry_after_write_failure_at_zero_reuses_pending_report() -> void:
	await _launch()
	var run: RefCounted = boot.notebook.run
	var pending: Dictionary = run.slots.store.data.visits.pending
	run.slots.store.cut = "before"
	Fake.elapse(run.journey)
	boot._process(0.0)
	assert_eq(run.journey.report(), {})
	assert_eq(run.slots.store.data.visits.attempt, 0)
	run.slots.store.cut = ""
	boot._leave_countdown()
	boot._close_recon()
	boot._open_plan()
	assert_not_null(boot.screen)
	assert_eq(run.slots.store.data.visits.history, [pending])
	assert_eq(run.slots.store.data.visits.traces, [pending.trace])


func test_home_tap_at_expiry_opens_same_m1_report() -> void:
	await _launch()
	var run: RefCounted = boot.notebook.run
	var pending: Dictionary = run.slots.store.data.visits.pending
	boot._leave_countdown()
	boot._close_recon()
	boot.get_node("Content/Plan").pressed.emit()
	Fake.elapse(run.journey)
	boot._process(0.0)
	await get_tree().process_frame
	assert_not_null(boot.screen)
	if boot.screen != null:
		assert_true(boot.screen.practice)
		assert_eq_deep(boot.screen._report, pending.report)


func test_broken_m0_index_does_not_hide_cold_m1_report() -> void:
	await _launch()
	var visit: Dictionary = boot.notebook.run.slots.store.data.visits
	Fake.Clock._starts.erase(visit.id)
	var file := FileAccess.open(ProfileService.slots.root + "/index.json", FileAccess.WRITE)
	file.store_string("invalid")
	file.close()
	remove_child(boot)
	boot = Boot.instantiate()
	add_child_autofree(boot)
	assert_false(ProfileService.is_ready)
	assert_not_null(boot.screen)
	if boot.screen != null:
		assert_eq_deep(boot.screen._report, visit.pending.report)
		boot._close_plan()
		boot._close_recon()
		assert_true(boot.get_node("Content/Plan").disabled)


func test_retry_button_after_transient_failure_reveals_once() -> void:
	await _launch()
	var run: RefCounted = boot.notebook.run
	var pending: Dictionary = run.slots.store.data.visits.pending
	run.slots.store.cut = "before"
	Fake.elapse(run.journey)
	boot._process(0.0)
	var dialog: ConfirmationDialog = boot.get_node("RetryReveal")
	run.slots.store.cut = ""
	await get_tree().process_frame
	assert_null(boot.screen)
	dialog.hide()
	dialog.confirmed.emit()
	await get_tree().process_frame
	assert_eq_deep(boot.screen._report, pending.report)
	assert_eq(run.slots.store.data.visits.history, [pending])


func test_live_timer_bar_works_even_with_unavailable_m0() -> void:
	await _launch()
	var file := FileAccess.open(ProfileService.slots.root + "/index.json", FileAccess.WRITE)
	file.store_string("invalid")
	file.close()
	remove_child(boot)
	boot = Boot.instantiate()
	add_child_autofree(boot)
	assert_not_null(boot.countdown)
	boot._leave_countdown()
	boot._close_recon()
	assert_false(boot.get_node("Content/Plan").disabled)
	Fake.elapse(ProfileService.recon.journey)
	boot._process(0.0)
	assert_true(boot.get_node("Content/Plan").disabled)
	assert_true(ProfileService.recon.complete())


func test_profile_failure_keeps_result_hidden_until_retry_pays_once() -> void:
	boot._close_plan()
	assert_eq(ProfileService.change(["create","Runa",0,0],ProfileService.slots.store.token()),OK)
	boot._open_plan(true)
	await _launch()
	var run := ProfileService.recon
	var pending: Dictionary = run.slots.store.data.visits.pending
	ProfileService.slots.store.cut = "manifest"
	Fake.elapse(run.journey)
	boot._process(0.0)
	assert_eq(ProfileService.snapshot().gold,55)
	assert_null(boot.screen)
	assert_true(run.journey.report().is_empty())
	assert_eq(run.unread(),0)
	assert_true(boot.has_node("RetryReveal"))
	if not boot.has_node("RetryReveal"):
		return
	ProfileService.slots.store.cut = ""
	var dialog: ConfirmationDialog = boot.get_node("RetryReveal")
	dialog.hide()
	dialog.confirmed.emit()
	await get_tree().process_frame
	assert_eq_deep(boot.screen._report,pending.report)
	assert_eq(run.slots.store.data.visits.traces,[pending.trace])
	assert_eq(ProfileService.snapshot().gold,127)
	assert_eq(ProfileService.initialize(),OK)
	assert_eq(ProfileService.open_recon(),OK)
	assert_eq(ProfileService.snapshot().gold,127)
	assert_eq(ProfileService.slots.store.data.state.billing.entries.size(),1)
