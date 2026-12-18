extends GutTest

const Boot = preload("res://ui/boot/boot.tscn")
const Fake = preload("countdown_clock.gd")
var original: String
var boot: Control
var heard := []


func before_each() -> void:
	original = SaveService.directory
	SaveService.directory = "user://audio_%s_%s" % [OS.get_process_id(), Time.get_ticks_usec()]
	boot = Boot.instantiate()
	add_child_autofree(boot)
	heard.clear()
	boot.sound.triggered.connect(heard.append)


func after_each() -> void:
	SaveService.directory = original
	for key in ["Music", "Effects"]:
		var bus := AudioServer.get_bus_index(key)
		AudioServer.set_bus_mute(bus, false)
		AudioServer.set_bus_volume_db(bus, 0)


func _tap(id: String) -> void:
	boot.screen.board.get_node(id).pressed.emit()
	await get_tree().process_frame


func test_independent_levels_and_mute_survive_restart() -> void:
	boot._settings()
	var panel: Control = boot.get_node("SoundSettings")
	panel.sheet.get_node("music").value = 0
	panel.sheet.get_node("effects").value = 66
	assert_true(AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")))
	assert_false(AudioServer.is_bus_mute(AudioServer.get_bus_index("Effects")))
	for key in ["text", "mute", "vibe"]:
		var button: Button = panel.sheet.get_node(key)
		button.button_pressed = not button.button_pressed
	assert_true(AudioServer.is_bus_mute(AudioServer.get_bus_index("Effects")))
	panel._close()
	var other := Boot.instantiate()
	add_child_autofree(other)
	assert_eq(other.sound.options, {"music": 0, "effects": 66, "mute": true, "vibe": false, "text": false})
	assert_eq(other.sound.track, "M10")
	assert_true(boot.get_node("Content").visible)


func test_loops_and_all_takes_import() -> void:
	for key: String in ["M07", "M08", "M10"]:
		boot.sound.theme(key)
		var clip: AudioStreamOggVorbis = boot.sound._music.stream
		assert_true(clip.loop)
		assert_almost_eq(clip.get_length(), 144.0 if key == "M08" else 192.0, 0.01)
	for key: String in boot.sound.VARIANTS:
		for i in 3:
			boot.sound.play(key)
	assert_eq(heard.size(), 15)
	assert_eq(boot.sound._voices.size(), 8)


func test_silence_and_background_drop_pending_effects() -> void:
	boot.sound.options.effects = 0
	boot.sound.apply_levels()
	boot.sound.play("S01")
	boot.sound.options.effects = 30
	boot.sound.apply_levels()
	boot.sound._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	boot.sound.play("S29")
	boot.sound._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	assert_true(heard.is_empty())
	boot.sound.play("S01")
	assert_eq(heard, ["S01"])


func test_castle_is_silent_until_replay_and_mute_keeps_history() -> void:
	boot._open_recon()
	boot._open_plan(true)
	await _visit(false)


func test_courtyard_replay_with_captions_only() -> void:
	boot._open_recon()
	var run: RefCounted = boot.notebook.run
	assert_eq(run.apply(run.variant()), OK)
	boot._open_plan(true)
	await _visit(true)


func _visit(muted: bool) -> void:
	assert_eq(boot.sound.track, "M07")
	for key in ["Execute", "Launch", "ConfirmLaunch"]:
		await _tap(key)
	assert_true(boot.sound.counting)
	boot.sound.play("S29_alarm")
	assert_true(heard.is_empty())
	var run: RefCounted = boot.notebook.run
	Fake.elapse(run.journey)
	boot._process(0)
	assert_false(boot.sound.counting)
	assert_true(heard.is_empty())
	var history: Dictionary = run.slots.store.data.duplicate(true)
	boot.sound.options.mute = muted
	boot.sound.apply_levels()
	await _tap("Route")
	assert_eq(boot.sound.track, "M08")
	var panel: RefCounted = boot.screen.log_panel
	panel.cursor.toggle()
	panel.advance(boot.screen, 0.2)
	assert_false(boot.screen.board.get_node("Captions").text.is_empty())
	assert_eq(heard.is_empty(), muted)
	heard.clear()
	panel._seek(5, boot.screen)
	assert_true(boot.screen.board.get_node("Captions").text.is_empty())
	assert_true(heard.is_empty())
	boot.sound.options.text = false
	panel.cursor.toggle()
	panel.advance(boot.screen, 40)
	assert_true(boot.screen.board.get_node("Captions").text.is_empty())
	assert_eq(heard.is_empty(), muted)
	assert_eq(run.slots.store.data, history)


func test_same_plan_and_seed_with_and_without_sound() -> void:
	for yard in [false, true]:
		var expected := _execute(yard, false)
		var silent := _execute(yard, true)
		assert_eq(silent.trace, expected.trace)
		## Dwa niezależne profile mają własne identyfikatory wizyt.
		expected.report.erase("visit_id")
		silent.report.erase("visit_id")
		assert_eq(silent.report, expected.report)


func _execute(yard: bool, mute: bool) -> Dictionary:
	boot.sound.options.mute = mute
	boot.sound.apply_levels()
	boot.sound.play("S01")
	var source := preload("res://core/save_service.gd").new()
	source.directory = SaveService.directory.path_join("%s_%s" % [yard, mute])
	var run := preload("res://core/offline/recon_run.gd").new()
	assert_eq(run.open(source), OK)
	if yard:
		assert_eq(run.apply(run.variant()), OK)
	var draft: Dictionary = run.journey.scenario.plan.duplicate(true)
	draft.selected = 0
	assert_eq(run.journey.prepare(draft, false), OK)
	assert_eq(run.journey.resume(), OK)
	assert_eq(Fake.complete(run.journey), OK)
	source.free()
	return run.slots.store.data.visits.history.back().duplicate(true)


func test_write_error_still_allows_return_to_menu() -> void:
	boot._settings()
	var panel: Control = boot.get_node("SoundSettings")
	boot.sound.path = SaveService.directory
	panel._close()
	assert_false(boot.get_node("Content").visible)
	assert_eq(panel.sheet.get_node("done").text, "SOUND_LEAVE")
	panel._close()
	assert_true(boot.get_node("Content").visible)


func test_leave_without_saving_after_transient_error_discards_live_changes() -> void:
	var path: String = boot.sound.path
	var saved: Dictionary = boot.sound.options.duplicate()
	assert_eq(boot.sound.save(), OK)
	boot._settings()
	var panel: Control = boot.get_node("SoundSettings")
	panel.sheet.get_node("music").value = 17
	panel.sheet.get_node("mute").button_pressed = true
	boot.sound.path = SaveService.directory
	panel._close()
	boot.sound.path = path
	boot.sound._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	boot.sound._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	assert_true(boot.sound.save_failed)
	panel._close()
	assert_eq(boot.sound.options, saved)
	assert_false(AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")))
	boot.sound._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	var other := Boot.instantiate()
	add_child_autofree(other)
	assert_eq(other.sound.options, saved)


func test_trial_route_plays_known_actions_with_captions_and_restarts() -> void:
	boot._open_recon()
	boot._open_plan(true)
	var p: CanvasLayer = boot.screen
	p.set_process(false)
	var before: Dictionary = boot.notebook.run.slots.store.data.duplicate(true)
	await _tap("Trial")
	await _tap("Route")
	assert_eq(boot.sound.track, "M08")
	assert_true(p.board.has_node("Captions"))
	p._process(0.05)
	assert_eq(heard, ["S09"])
	if p.board.has_node("Captions"):
		assert_string_contains(p.board.get_node("Captions").text, tr("CAP_S09"))
	p._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	p._process(2.0)
	assert_eq(heard, ["S09"])
	await _tap("Replay")
	p._process(0.05)
	assert_eq(heard, ["S09", "S09"])
	await _tap("Summary")
	assert_eq(boot.sound.track, "M07")
	assert_eq(boot.notebook.run.slots.store.data, before)


func test_last_captions_expire_without_advancing_or_replaying() -> void:
	boot._open_recon()
	var run: RefCounted = boot.notebook.run
	assert_eq(run.apply(run.variant()), OK)
	boot._open_plan(true)
	for key in ["Execute", "Launch", "ConfirmLaunch"]:
		await _tap(key)
	Fake.elapse(run.journey)
	boot._process(0)
	await _tap("Route")
	var p: CanvasLayer = boot.screen
	var panel: RefCounted = p.log_panel
	panel.cursor.speed = 8
	panel.cursor.toggle()
	panel.advance(p, 4.0)
	assert_false(panel.cursor.playing)
	var captions: Label = p.board.get_node("Captions")
	assert_false(captions.text.is_empty())
	heard.clear()
	panel.advance(p, 2.0)
	assert_eq(captions.text, "")
	assert_eq(panel.cursor.seconds, float(panel.cursor.end))
	assert_true(heard.is_empty())
