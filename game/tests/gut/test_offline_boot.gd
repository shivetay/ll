extends GutTest

const Boot = preload("res://ui/boot/boot.tscn")
var original: String


func before_each() -> void:
	original = SaveService.directory
	SaveService.directory = "user://boot_%s_%s" % [OS.get_process_id(), Time.get_ticks_usec()]


func after_each() -> void:
	SaveService.directory = original


func test_close_and_reopen_restores_incomplete_draft() -> void:
	var first := Boot.instantiate()
	add_child(first)
	first._open_plan()
	first.screen.board.get_node("Clear").pressed.emit()
	await get_tree().process_frame
	first.screen._back()
	first.free()
	var second := Boot.instantiate()
	add_child_autofree(second)
	second._open_plan()
	assert_eq(second.screen.editor.steps, [])


func test_restart_shows_the_committed_report_then_allows_a_copy() -> void:
	var first := Boot.instantiate()
	add_child(first)
	first._open_plan()
	first.screen.board.get_node("Execute").pressed.emit()
	await get_tree().process_frame
	assert_true(first.screen.board.has_node("Route"))
	first.free()
	var second := Boot.instantiate()
	add_child_autofree(second)
	second._open_plan()
	assert_true(second.screen.board.has_node("Route"))
	if second.screen.board.has_node("Route"):
		second.screen._back()
		assert_true(second.screen.board.has_node("Execute"))


func test_idle_save_and_pause_flush_selection() -> void:
	var boot := Boot.instantiate()
	add_child_autofree(boot)
	boot._open_plan()
	boot.screen.board.get_node("Step1").pressed.emit()
	await get_tree().process_frame
	assert_eq(ProfileService.draft(), {})
	await get_tree().create_timer(2.15).timeout
	assert_eq(ProfileService.draft().get("selected"), 1)
	boot.screen.board.get_node("Step2").pressed.emit()
	await get_tree().process_frame
	boot.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	assert_eq(ProfileService.draft().get("selected"), 2)


func test_recovery_waits_for_explicit_confirmation() -> void:
	var first := Boot.instantiate()
	add_child(first)
	first._open_plan()
	first.screen.board.get_node("Clear").pressed.emit()
	await get_tree().process_frame
	first.screen._back()
	first.free()
	var path: String = ProfileService.slots.store.path + "/current.json"
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string("{}")
	file.close()
	var boot := Boot.instantiate()
	add_child_autofree(boot)
	await get_tree().process_frame
	assert_false(ProfileService.is_ready)
	assert_true(boot.get_node("Content/Plan").disabled)
	assert_eq(FileAccess.get_file_as_string(path), "{}")
	var dialog := boot.get_child(-1) as ConfirmationDialog
	assert_not_null(dialog)
	if dialog != null:
		dialog.confirmed.emit()
		assert_true(ProfileService.is_ready)
		assert_eq(ProfileService.slots.store.rev, 1)
		assert_false(boot.get_node("Content/Plan").disabled)
