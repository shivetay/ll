extends Node

const Config = preload("res://core/config.gd")
const Profile = preload("res://core/profile.gd")
var directory: String = Config.SAVE_DIRECTORY
var last_error: Error = OK
var recovered: bool = false


func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		last_error = ERR_FILE_NOT_FOUND
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		last_error = FileAccess.get_open_error()
		return {}
	if file.get_length() > 256 * 1024:
		last_error = ERR_FILE_CORRUPT
		return {}
	var json := JSON.new()
	var parsed := json.parse(file.get_as_text())
	file.close()
	last_error = ERR_FILE_CORRUPT
	if parsed != OK or not json.data is Dictionary:
		return {}
	var document: Dictionary = json.data
	if document.is_empty():
		return {}
	var version: Variant = document.get("schema")
	if not (version is int or version is float):
		return {}
	if version != Config.PROFILE_SCHEMA:
		last_error = ERR_UNAVAILABLE
		return {}
	var profile := Profile.validated(document.get("profile"))
	if profile.is_empty() or document.get("sha256") != JSON.stringify(profile).sha256_text():
		return {}
	last_error = OK
	return profile


func read_slot() -> Dictionary:
	recovered = false
	var profile := _read(directory.path_join("slot_0.json"))
	if last_error != ERR_FILE_NOT_FOUND and last_error != ERR_FILE_CORRUPT:
		return profile
	var primary_error := last_error
	profile = _read(directory.path_join("slot_0.bak"))
	if last_error == ERR_FILE_NOT_FOUND:
		last_error = primary_error
	recovered = last_error == OK
	return profile


func write_slot(data: Dictionary) -> Error:
	var profile := Profile.validated(data)
	if profile.is_empty():
		return ERR_INVALID_DATA
	var error := DirAccess.make_dir_recursive_absolute(directory)
	if error != OK:
		return error
	var current := read_slot()
	if last_error != OK and last_error != ERR_FILE_NOT_FOUND:
		return last_error
	var path := directory.path_join("slot_0.json")
	var temporary := directory.path_join("slot_0.tmp")
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	var document := {
		"schema": Config.PROFILE_SCHEMA, "profile": profile,
		"sha256": JSON.stringify(profile).sha256_text(),
	}
	var written := file.store_string(JSON.stringify(document))
	file.flush()
	error = file.get_error()
	file.close()
	if not written or error != OK or _read(temporary) != profile:
		return ERR_FILE_CANT_WRITE
	# Po odzyskaniu z kopii nie zastępuj jej uszkodzonym plikiem głównym.
	if not current.is_empty() and not recovered:
		error = DirAccess.copy_absolute(path, directory.path_join("slot_0.bak"))
		if error != OK:
			return error
	return DirAccess.rename_absolute(temporary, path)
