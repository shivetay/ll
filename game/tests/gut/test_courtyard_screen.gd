extends GutTest

const Boot = preload("res://ui/boot/boot.tscn")
var original: String
var language: String


func before_each() -> void:
	language = TranslationServer.get_locale()
	original = SaveService.directory
	SaveService.directory = "user://yard_ui_%s_%s" % [OS.get_process_id(), Time.get_ticks_usec()]


func after_each() -> void:
	SaveService.directory = original
	TranslationServer.set_locale(language)


func test_wind_only_after_scout_and_selected_minute_changes_direction() -> void:
	var boot := Boot.instantiate()
	add_child_autofree(boot)
	boot._open_recon()
	var sheet: Control = boot.notebook.sheet
	for id in ["Variant", "Confirm", "Plan"]:
		sheet.get_node(id).pressed.emit()
		await get_tree().process_frame
	assert_eq(boot.screen.board.get_node("Wind").text, tr("PLAN_WIND_UNKNOWN"))
	boot.screen._back()
	await get_tree().process_frame
	for id in ["SCOUT", "Review", "Confirm", "Plan"]:
		sheet.get_node(id).pressed.emit()
		await get_tree().process_frame
	var board: Control = boot.screen.board
	assert_eq(board.get_node("Wind").text, tr("PLAN_WIND_EAST"))
	for id in ["Time", "MinutePlus", "ApplyTime"]:
		board.get_node(id).pressed.emit()
		await get_tree().process_frame
	assert_eq(board.get_node("Wind").text, tr("PLAN_WIND_WEST"))
	assert_false(board.has_node("A21"))
