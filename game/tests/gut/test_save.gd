extends GutTest

const Profile = preload("res://core/profile.gd")
const Save = preload("res://core/save_service.gd")
var saves: Save


func before_each() -> void:
	saves = Save.new()
	saves.directory = "user://gut_%s_%s" % [OS.get_process_id(), Time.get_ticks_usec()]


func after_each() -> void:
	for file in ["slot_0.json", "slot_0.bak", "slot_0.tmp"]:
		var path := saves.directory.path_join(file)
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(saves.directory)
	saves.free()


func test_invalid_update_preserves_saved_profile() -> void:
	var profile := Profile.initial()
	assert_eq(saves.write_slot(profile), OK)
	var invalid := profile.duplicate()
	invalid.gold = -1
	assert_eq(saves.write_slot(invalid), ERR_INVALID_DATA)
	assert_eq(saves.read_slot(), profile)
