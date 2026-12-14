extends Node

const Profile = preload("res://core/profile.gd")
var _profile: Dictionary = {}
var is_ready: bool:
	get:
		return not _profile.is_empty()


func initialize() -> Error:
	_profile = SaveService.read_slot()
	if SaveService.last_error == ERR_FILE_NOT_FOUND:
		var initial := Profile.initial()
		var result := SaveService.write_slot(initial)
		if result != OK:
			return result
		_profile = initial
	elif SaveService.last_error != OK:
		return SaveService.last_error
	EventBus.profile_loaded.emit()
	return OK


func snapshot() -> Dictionary:
	return _profile.duplicate(true)
