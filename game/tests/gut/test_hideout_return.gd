extends GutTest

const Boot = preload("res://ui/boot/boot.tscn")
const Fake = preload("countdown_clock.gd")
var old: String
var boot: Control


func before_each() -> void:
	old = SaveService.directory
	SaveService.directory = "user://hub_return_%s_%s" % [OS.get_process_id(), Time.get_ticks_usec()]
	boot = Boot.instantiate()
	add_child_autofree(boot)


func after_each() -> void:
	SaveService.directory = old


func _first_visit() -> void:
	boot._open_recon()
	var run := ProfileService.recon
	assert_eq(run.apply(run.variant()), OK)
	boot._open_plan(true)
	boot._visit({}, false, 1)
	Fake.elapse(run.journey)
	boot._process(0.0)
	assert_eq(run.journey.report().contract, "ACTIVE")


func test_revision_only_marks_the_readers_slot() -> void:
	_first_visit()
	var run := ProfileService.recon
	var id: String = run.journey.report().visit_id
	boot._revise(id, 0)
	assert_eq(run.unread(), 0)
	boot._close_plan()
	boot._close_recon()
	assert_eq(ProfileService.initialize(false, 1), OK)
	assert_eq(ProfileService.open_recon(), OK)
	assert_eq(ProfileService.recon.unread(), 1)
	assert_eq(ProfileService.initialize(), OK)
	assert_eq(ProfileService.open_recon(), OK)
	assert_eq(ProfileService.recon.unread(), 0)


func test_lost_revision_response_keeps_profile_and_earlier_receipts() -> void:
	boot._open_recon()
	boot._open_plan(true)
	boot._visit({}, false, 1)
	Fake.elapse(ProfileService.recon.journey)
	boot._process(0.0)
	boot._close_plan()
	assert_eq(ProfileService.recon.restart(), OK)
	boot._close_recon()
	_first_visit()
	var run := ProfileService.recon
	assert_eq(run.unread(), 1)
	run.slots.store.cut = "response"
	assert_eq(run.revise(run.journey.report().visit_id, 0), OK)
	assert_same(run.journey.owner, ProfileService.slots.store)
	assert_true(run.journey.archive()[1].read)


func test_trained_profile_starts_in_hideout_without_hiding_resumed_visit() -> void:
	var store := ProfileService.slots.store
	var next := store.snapshot()
	next.state.trained = true
	assert_eq(store.commit(1, {"trained": true}, next, {}), OK)
	boot._start()
	assert_not_null(boot.hub)
	if boot.hub != null:
		boot.hub._back()
	boot._open_recon()
	boot._open_plan(true)
	boot._visit({}, false, 1)
	boot.queue_free()
	await get_tree().process_frame
	boot = Boot.instantiate()
	add_child_autofree(boot)
	assert_null(boot.hub)
	assert_not_null(boot.countdown)
	boot._leave_countdown()
	boot._close_recon()
	assert_not_null(boot.hub)


func test_back_returns_to_mail_from_offers_and_avoids_stock_loop() -> void:
	assert_eq(ProfileService.change(["create", "Runa", 0, 0], ProfileService.slots.store.token()), OK)
	boot._services()
	var hub: Control = boot.hub
	hub.sheet.get_node("Mail").pressed.emit()
	hub.sheet.get_node("Offers").pressed.emit()
	hub._notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	assert_eq(hub.page, "Mail")
	if hub.page == "Mail":
		hub._back()
	hub.sheet.get_node("Chest").pressed.emit()
	hub.sheet.get_node("Workshop").pressed.emit()
	hub.sheet.get_node("Chest").pressed.emit()
	hub._back()
	assert_eq(hub.page, "Home")


func test_cancel_then_confirm_recovery_from_table_returns_to_hideout() -> void:
	assert_eq(ProfileService.open_recon(), OK)
	var run := ProfileService.recon
	assert_eq(run.apply(run.variant()), OK)
	var path := run.slots.store.path + "/current.json"
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string("{}")
	file.close()
	boot._start()
	assert_true(ProfileService.recon_can_restore)
	boot._services()
	boot.hub.sheet.get_node("Table").pressed.emit()
	assert_false(boot.hub.sheet.has_node("Yard"))
	assert_eq(boot.hub._summary(), tr("SCENARIO_INVALID"))
	boot.hub.sheet.get_node("Restore").pressed.emit()
	var canceled := boot.get_child(-1) as ConfirmationDialog
	canceled.hide()
	canceled.canceled.emit()
	assert_not_null(boot.hub)
	assert_eq(FileAccess.get_file_as_string(path), "{}")
	boot.hub.sheet.get_node("Table").pressed.emit()
	boot.hub.sheet.get_node("Restore").pressed.emit()
	var dialog := boot.get_child(-1) as ConfirmationDialog
	assert_not_null(dialog)
	assert_eq(FileAccess.get_file_as_string(path), "{}")
	dialog.hide()
	dialog.confirmed.emit()
	assert_not_null(boot.notebook)
	boot._close_recon()
	assert_not_null(boot.hub)
