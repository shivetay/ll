extends Node

signal triggered(id: String)

const FOLDER := "res://assets/audio/"
const CHANNELS := ["signal", "ui", "action", "ambience"]
const VARIANTS := ["S01", "S09", "S10", "S11", "S12"]
const LIMIT := 8
var options := {"music": 55, "effects": 80, "mute": false, "text": true, "vibe": true}
var path: String
var _saved := {}
var save_failed := false
var track := ""
var counting := false
var _voices: Array[AudioStreamPlayer] = []
var _music := AudioStreamPlayer.new()
var _takes := {}
var _duck: Tween
var _paused := false
var _unfocused := false


func _ready() -> void:
	path = SaveService.directory.path_join("sound.cfg")
	var file := ConfigFile.new()
	if FileAccess.file_exists(path) and file.load(path) == OK:
		for key: String in options:
			var value: Variant = file.get_value("sound", key, options[key])
			if typeof(value) == typeof(options[key]):
				options[key] = clampi(value, 0, 100) if value is int else value
	_saved = options.duplicate()
	add_child(_music)
	_music.bus = "Music"
	for i in LIMIT:
		var voice := AudioStreamPlayer.new()
		voice.volume_db = -14
		add_child(voice)
		_voices.append(voice)
	apply_levels()


func save() -> Error:
	var file := ConfigFile.new()
	for key: String in options:
		file.set_value("sound", key, options[key])
	var result := DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	if result == OK:
		result = file.save(path)
	save_failed = result != OK
	if not save_failed:
		_saved = options.duplicate()
	return result


func discard_changes() -> void:
	options = _saved.duplicate()
	save_failed = false
	apply_levels()


func apply_levels() -> void:
	for key: String in ["music", "effects"]:
		var bus := AudioServer.get_bus_index(key.capitalize())
		var level: int = options[key]
		AudioServer.set_bus_volume_db(bus, linear_to_db(maxi(1, level) / 100.0))
		AudioServer.set_bus_mute(bus, options.mute or level == 0)
	if options.mute or options.effects == 0:
		stop_effects()


func theme(id: String) -> void:
	if track == id:
		return
	track = id
	_music.stream = load(FOLDER + id + ".ogg")
	if AudioServer.get_driver_name() != "Dummy":
		_music.play()
	_music.stream_paused = _paused or _unfocused


func stop_effects() -> void:
	for voice in _voices:
		voice.stop()
	if _duck != null:
		_duck.kill()
	_music.volume_db = 0


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED: _paused = true
		NOTIFICATION_APPLICATION_RESUMED: _paused = false
		NOTIFICATION_APPLICATION_FOCUS_OUT: _unfocused = true
		NOTIFICATION_APPLICATION_FOCUS_IN: _unfocused = false
		_: return
	if is_node_ready():
		_music.stream_paused = _paused or _unfocused
		if _paused or _unfocused:
			stop_effects()
			if not save_failed:
				save()


func pulse(conflict: bool) -> void:
	if not counting and not _paused and not _unfocused and options.vibe and OS.get_name() == "Android":
		Input.vibrate_handheld(45 if conflict else 18)


static func channel(id: String) -> String:
	match id.left(3):
		"S04", "S25", "S29": return "signal"
		"S01", "S06", "S20": return "ui"
		"S17", "S31": return "ambience"
	return "action"


## Kolejność tablicy rozstrzyga remis na korzyść nowszego głosu.
func _available(priority: int) -> AudioStreamPlayer:
	var victim: AudioStreamPlayer
	for voice in _voices:
		if not voice.playing:
			return voice
		var rank := CHANNELS.find(voice.bus)
		if rank >= priority and (victim == null or rank > CHANNELS.find(victim.bus)):
			victim = voice
	return victim


func play(id: String) -> void:
	if counting or _paused or _unfocused or options.mute or options.effects == 0:
		return
	var bus := channel(id)
	var voice := _available(CHANNELS.find(bus))
	if voice == null:
		return
	_voices.erase(voice)
	_voices.append(voice)
	var suffix := ""
	if id in VARIANTS:
		var take: int = _takes.get(id, 0)
		suffix = ["", "_b", "_c"][take]
		_takes[id] = (take + 1) % 3
	voice.bus = bus
	voice.stream = load(FOLDER + id + suffix + ".wav")
	triggered.emit(id)
	if AudioServer.get_driver_name() != "Dummy":
		voice.play()
	if bus == "signal":
		if _duck != null:
			_duck.kill()
		_music.volume_db = -4
		_duck = create_tween()
		_duck.tween_interval(0.25)
		_duck.tween_property(_music, "volume_db", 0.0, 0.35)


func _exit_tree() -> void:
	stop_effects()
	_music.stop()
	_music.stream = null
