extends GutTest

const Boot = preload("res://ui/boot/boot.tscn")
var old: String
var lang: String
var hub: Control


func before_each() -> void:
	old = SaveService.directory
	lang = TranslationServer.get_locale()
	SaveService.directory = "user://playback_%s_%s" % [OS.get_process_id(),Time.get_ticks_usec()]
	var boot := Boot.instantiate()
	add_child_autofree(boot)
	boot.get_node("Content/Services").pressed.emit()
	hub = boot.hub


func after_each() -> void:
	TranslationServer.set_locale(lang)
	ProfileService.slots.disk.purge(SaveService.directory)
	SaveService.directory = old


func _tap(id: String) -> void:
	var btn: Button = hub.sheet.get_node(id)
	assert_false(btn.disabled,id)
	btn.pressed.emit()


func _start(market: bool, special: bool) -> void:
	_tap("SampleBoard")
	_tap("Offer2" if market else "Offer0")
	_tap("Scout")
	if hub.sample_board.recon.stage == 0:
		_tap("Advance")
	_tap("Plan")
	_tap("Sketch/GateA1")
	if special:
		_tap("Gear")
		_tap("distract" if market else "force")
	else:
		_tap("quiet" if market else "key")
	_tap("Check")
	_tap("Execute")


func _layout() -> void:
	var boxes := []
	for child in hub.sheet.get_children():
		if child is Panel:
			continue
		assert_true(Rect2(0,0,1280,720).encloses(child.get_rect()),child.name)
		for box: Rect2 in boxes:
			assert_false(box.intersects(child.get_rect()),child.name)
		boxes.append(child.get_rect())
		assert_false(child.text.is_empty() or child.text.contains("DEMO_"))
		if child is Label:
			assert_lte(child.get_line_count(),child.get_visible_line_count(),child.text)
		if child is Button:
			assert_gte(child.size.y,110.0)


func test_replay_edit_back_and_profile_isolation_in_both_languages() -> void:
	var store := ProfileService.slots.store
	var token := store.token()
	var before := store.snapshot()
	var board: RefCounted = hub.sample_board
	for locale in ["pl","en"]:
		TranslationServer.set_locale(locale)
		for method in ["key","force","quiet","distract"]:
			_start(method in ["quiet","distract"],method in ["force","distract"])
			assert_eq(hub.page,"SampleRun")
			var run: Dictionary = board.current().reports[0][method].run
			for i in run.steps.size():
				if i > 0:
					_tap("Continue")
				assert_eq(hub.sheet.get_node("Action%d" % i).text,board.text(run.steps[i][0]))
				assert_false(hub.sheet.has_node("Action%d" % (i+1)))
				assert_eq(hub.sheet.has_node("Effects"),i == run.steps.size()-1)
				await get_tree().process_frame
				_layout()
			assert_eq(hub.sheet.get_node("Outcome").text,board.text("RUN_SUCCESS"))
			var details: String = hub.sheet.get_node("Effects").text
			assert_string_contains(details,board.text("RUN_ESCAPED"))
			assert_string_contains(details,board.text("RUN_TAKEN"))
			if method == "key":
				assert_string_contains(details,board.text("RUN_RETURNED"))
			if run.spent:
				assert_string_contains(details,board.text("RUN_TOOL" if method == "force" else "RUN_LURE"))
			_tap("Continue")
			assert_false(hub.sheet.has_node("Action1"))
			hub._notification(NOTIFICATION_WM_GO_BACK_REQUEST)
			assert_eq(hub.page,"SampleReport")
			_tap("Execute")
			_tap("Edit")
			assert_eq(hub.page,"SamplePlan")
			assert_eq(hub.sheet.get_node("Sketch").chosen,[-1.0,0.0])
			_tap("Clear")
			_tap("Back")
			_tap("Back")
			_tap("Back")
			assert_eq(hub.page,"Home")
			assert_eq(store.token(),token)
			assert_eq_deep(store.snapshot(),before)
			assert_null(ProfileService.recon)


func test_no_shortcut_no_route_and_no_run_during_countdown() -> void:
	hub._go("SampleRun")
	assert_eq(hub.page,"Home")
	_start(false,false)
	_tap("Back")
	hub.running = true
	hub._go("SampleRun")
	assert_eq(hub.page,"SampleReport")
	hub.running = false
	_tap("Back")
	_tap("Sketch/GateE2")
	_tap("Check")
	assert_true(hub.sheet.get_node("Execute").disabled)
	hub._go("SampleRun")
	assert_eq(hub.page,"SampleReport")


func test_interrupted_return_shows_only_completed_effects() -> void:
	var board: RefCounted = hub.sample_board
	var pack: Dictionary = board.packs[0]
	var run: Dictionary = pack.cards[0].reports[0].key.run
	run.code = "KEY_LATE"
	run.interrupted_at = 1200
	run.steps.resize(4)
	run.steps.append(["STOP",run.steps.back()[2],1201])
	pack.checksum = board.checksum(0,pack)
	_start(false,false)
	for i in 4:
		_tap("Continue")
	await get_tree().process_frame
	_layout()
	assert_eq(hub.sheet.get_node("Outcome").text,board.text("RUN_FAILURE"))
	assert_eq(hub.sheet.get_node("Reason").text,board.text("WHY_KEY_LATE"))
	var effects: String = hub.sheet.get_node("Effects").text
	for key in ["RUN_TAKEN","RUN_HELD","RUN_NO_ESCAPE"]:
		assert_string_contains(effects,board.text(key))
	_tap("Continue")
	assert_false(hub.sheet.has_node("Effects"))


func _touch(id: String) -> void:
	var btn: Button = hub.sheet.get_node(id)
	var point := get_viewport().get_final_transform()*btn.get_global_transform_with_canvas()*(btn.size/2)
	for down in [true,false]:
		var event := InputEventScreenTouch.new()
		event.position = point
		event.pressed = down
		event.window_id = get_window().get_window_id()
		Input.parse_input_event(event)
		await get_tree().process_frame
		await get_tree().process_frame


func test_touch_navigation_and_old_button_cannot_advance_changed_plan() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 129
	add_child_autofree(layer)
	hub.reparent(layer,false)
	_start(false,false)
	_tap("Back")
	await get_tree().process_frame
	await _touch("Execute")
	assert_eq(hub.page,"SampleRun")
	await _touch("Continue")
	assert_true(hub.sheet.has_node("Action1"))
	await _touch("Edit")
	assert_eq(hub.page,"SamplePlan")
	_tap("Check")
	_tap("Execute")
	var old_button: Button = hub.sheet.get_node("Continue")
	_tap("Edit")
	_tap("Gear")
	_tap("force")
	_tap("Check")
	_tap("Execute")
	old_button.pressed.emit()
	assert_false(hub.sheet.has_node("Action1"))
	_tap("Continue")
	assert_eq(hub.sheet.get_node("Action1").text,hub.sample_board.text("FORCE"))


func test_all_old_controls_are_inert_after_reopening_identical_run() -> void:
	_start(false,false)
	var controls: Control = hub.sheet
	_tap("Back")
	var report: Control = hub.sheet
	_tap("Execute")
	for id in ["Continue","Edit","Back"]:
		controls.get_node(id).pressed.emit()
		assert_eq(hub.page,"SampleRun",id)
		assert_eq(hub.sample_board.playback.cursor,0,id)
		if hub.page != "SampleRun":
			return
	_tap("Back")
	report.get_node("Execute").pressed.emit()
	assert_eq(hub.page,"SampleReport")


func test_previous_loop_cannot_advance_replay() -> void:
	_start(false,false)
	var stale: Button = hub.sheet.get_node("Continue")
	for i in 6:
		_tap("Continue")
	assert_eq(hub.sample_board.playback.cursor,0)
	stale.pressed.emit()
	assert_eq(hub.sample_board.playback.cursor,0)
