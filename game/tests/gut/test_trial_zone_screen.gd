extends GutTest

const Reports = preload("res://solver/trial_reports.gd")

const Boot = preload("res://ui/boot/boot.tscn")
var old: String
var lang: String
var hub: Control


func before_each() -> void:
	old = SaveService.directory
	lang = TranslationServer.get_locale()
	SaveService.directory = "user://zones_%s_%s" % [OS.get_process_id(),Time.get_ticks_usec()]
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


func _layout() -> void:
	var boxes := []
	for child in hub.sheet.get_children():
		if child is Panel:
			continue
		assert_true(Rect2(0,0,1280,720).encloses(child.get_rect()),child.name)
		for box: Rect2 in boxes:
			assert_false(box.intersects(child.get_rect()),child.name)
		boxes.append(child.get_rect())
		if child is Label or child is Button:
			assert_false(child.text.is_empty() or child.text.contains("DEMO_"))
		if child is Button:
			assert_gte(child.size.y,110.0)
	var map: Control = hub.sheet.get_node("Sketch")
	for pin: Button in map.get_children():
		assert_true(Rect2(Vector2.ZERO,map.size).encloses(pin.get_rect()))
		assert_true(pin.size.x >= 110 and pin.size.y >= 110)
		var center := pin.get_rect().get_center()
		for other: Button in map.get_children():
			assert_eq(other.call("_has_point",center-other.position),pin == other)


func test_each_offer_in_pl_and_en_has_isolated_draft_and_no_profile_writes() -> void:
	var store := ProfileService.slots.store
	var token := store.token()
	var before := store.snapshot()
	var board: RefCounted = hub.sample_board
	for locale in ["pl","en"]:
		TranslationServer.set_locale(locale)
		_tap("SampleBoard")
		for sample: Dictionary in board.packs:
			for i in sample.cards.size():
				var card: Dictionary = sample.cards[i]
				var market: bool = card.family == "market"
				_tap("Offer%d" % i)
				_tap("Scout")
				if locale == "pl":
					_tap("Advance")
				assert_eq(board.recon.stage,1)
				_tap("Plan")
				var map: Control = hub.sheet.get_node("Sketch")
				assert_eq(map.get_child_count(),card.recon.entries.size()+1)
				if locale == "pl":
					assert_true(map.chosen.is_empty())
					var pin: Button = map.get_child(-1)
					pin.pressed.emit()
					_tap("quiet" if market else "key")
				else:
					assert_eq(map.chosen,card.recon.gate)
				assert_eq(hub.sheet.get_node("Status").text,board.text("DRAFT"))
				var special := "distract" if market else "force"
				assert_true(hub.sheet.get_node(special).disabled)
				await get_tree().process_frame
				_layout()
				_tap("Check")
				assert_eq(hub.page,"SampleReport")
				assert_false(hub.sheet.has_node("Sketch"))
				var expected: Dictionary = card.reports.back()["quiet" if market else "key"]
				var verdict := "BLOCKED" if expected.has("blocked") else ("PASS" if expected.passed else "BELOW")
				assert_eq(hub.sheet.get_node("Verdict").text,board.text(verdict))
				await get_tree().process_frame
				for child in hub.sheet.get_children():
					assert_true(Rect2(0,0,1280,720).encloses(child.get_rect()))
					if child is Label:
						assert_false(child.text.is_empty())
						assert_lte(child.get_line_count(),child.get_visible_line_count(),child.text)
				hub._notification(NOTIFICATION_WM_GO_BACK_REQUEST)
				assert_eq(hub.page,"SamplePlan")
				_tap("Gear")
				_tap(special)
				_tap("Check")
				assert_eq(hub.page,"SampleReport")
				_tap("Back")
				assert_eq(hub.page,"SamplePlan")
				await get_tree().process_frame
				_layout()
				_tap("Undo")
				_tap("Undo")
				hub._notification(NOTIFICATION_WM_GO_BACK_REQUEST)
				assert_eq(hub.page,"SampleRecon")
				_tap("Back")
				assert_eq(board.selected,i)
			_tap("NextSet")
		_tap("Back")
		assert_eq(board.planner.drafts.size(),15)
		assert_eq(store.token(),token)
		assert_eq_deep(store.snapshot(),before)
		assert_null(ProfileService.recon)
	await get_tree().process_frame


func test_no_shortcut_hidden_pin_or_undo_after_expiry() -> void:
	hub._go("SampleReport")
	assert_eq(hub.page,"Home")
	hub._go("SamplePlan")
	assert_eq(hub.page,"Home")
	_tap("SampleBoard")
	_tap("Scout")
	hub.running = true
	hub._go("SamplePlan")
	assert_eq(hub.page,"SampleRecon")
	hub.running = false
	_tap("Plan")
	assert_false(hub.sheet.has_node("Sketch/GateB3"))
	_tap("Back")
	_tap("Advance")
	_tap("Plan")
	_tap("Sketch/GateB3")
	_tap("key")
	_tap("Back")
	_tap("Advance")
	_tap("Plan")
	assert_eq(hub.sheet.get_node("Status").text,hub.sample_board.text("LATE"))
	_tap("Back")
	_tap("Advance")
	_tap("Plan")
	assert_false(hub.sheet.has_node("Sketch/GateB3"))
	assert_true(hub.sheet.get_node("Undo").disabled)
	assert_false(hub.sheet.get_node("Step0").text.contains("B3"))
	_tap("Clear")
	assert_true(hub.sheet.get_node("Sketch").chosen.is_empty())
	await get_tree().process_frame


func _click_map(point: Vector2) -> void:
	var map: Control = hub.sheet.get_node("Sketch")
	var pos := map.get_global_transform_with_canvas()*point
	for down in [true,false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = pos
		event.global_position = pos
		event.pressed = down
		map.get_viewport().push_input(event,true)
		await get_tree().process_frame


func test_overlapping_gates_use_nearest_visible_center() -> void:
	const Scout = preload("res://solver/trial_scout.gd")
	var board: RefCounted = hub.sample_board
	var sample: Dictionary = board.packs[1]
	_tap("SampleBoard")
	_tap("NextSet")
	for i in 2:
		var card: Dictionary = sample.cards[i]
		var layout := Scout.World.Maps.new().build(card.family,5,13-i)
		card.recon = Scout.project(Scout.World.populate(layout,2),960,1680)
		card.source_id = JSON.stringify(["test",layout.signature]).sha256_text()
		card.reports = Reports.generate(Scout.World.populate(layout,2),{"start_min":1680,"fatigue":0},
			card.recon,3840,card.source_id)
		sample.checksum = board.checksum(1,sample)
		assert_true(board.available())
		_tap("Offer%d" % i)
		_tap("Scout")
		_tap("Advance")
		_tap("Plan")
		await get_tree().process_frame
		_layout()
		var left: Rect2 = hub.sheet.get_node("Sketch/GateD3").get_rect()
		var right: Rect2 = hub.sheet.get_node("Sketch/GateE2").get_rect()
		var middle := left.intersection(right).get_center()
		for delta in [Vector2(-8,8),Vector2(8,-8),Vector2.ZERO]:
			await _click_map(middle+delta)
			assert_string_contains(hub.sheet.get_node("Step0").text,"E2" if delta.x > 0 else "D3")
		_tap("Back")
		_tap("Back")
	await get_tree().process_frame


func test_changed_offer_with_same_id_discards_draft_and_history() -> void:
	_tap("SampleBoard")
	_tap("Scout")
	_tap("Advance")
	_tap("Plan")
	_tap("Sketch/GateB3")
	_tap("key")
	_tap("Back")
	_tap("Back")
	var board: RefCounted = hub.sample_board
	var sample: Dictionary = board.packs[0]
	sample.cards[0].recon.work[0] += 1
	sample.checksum = board.checksum(0,sample)
	_tap("Scout")
	assert_eq(board.recon.stage,0)
	_tap("Plan")
	assert_true(hub.sheet.get_node("Sketch").chosen.is_empty())
	assert_true(hub.sheet.get_node("Undo").disabled)
	assert_false(hub.sheet.has_node("Sketch/GateB3"))
	await get_tree().process_frame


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


func test_touch_no_route_then_edit_gate_and_retry() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 129
	add_child_autofree(layer)
	hub.reparent(layer,false)
	_tap("SampleBoard")
	_tap("Scout")
	_tap("Advance")
	_tap("Plan")
	assert_true(hub.sheet.get_node("Check").disabled)
	hub._go("SampleReport")
	assert_eq(hub.page,"SamplePlan")
	await get_tree().process_frame
	await _touch("Sketch/GateE2")
	await _touch("key")
	await _touch("Check")
	assert_eq(hub.page,"SampleReport")
	if hub.page != "SampleReport":
		return
	assert_true(hub.sheet.has_node("Cause"))
	assert_false(hub.sheet.has_node("HITS"))
	await _touch("Back")
	await _touch("Sketch/GateA1")
	await _touch("Check")
	assert_false(hub.sheet.has_node("Cause"))
	assert_eq(hub.sheet.get_node("HITS").text,"32 / 32")


func test_simulated_failures_are_distinct_from_no_route_in_both_languages() -> void:
	var board: RefCounted = hub.sample_board
	var pack: Dictionary = board.packs[0]
	_tap("SampleBoard")
	for locale in ["pl","en"]:
		TranslationServer.set_locale(locale)
		for case in [[25,300,"PASS"],[22,300,"BELOW"],[32,299,"BELOW"],[0,-1,"BELOW"],[-1,0,"BLOCKED"]]:
			var hits: int = case[0]
			var report: Dictionary = pack.cards[0].reports[0].key
			if hits >= 0:
				report.merge({"hits":hits,"passed":case[2] == "PASS","margin":case[1],
					"fast":100 if hits else 0,"slow":120 if hits else 0,
					"failures":{"KEY_LATE":32-hits} if hits < 32 else {}},true)
				pack.checksum = board.checksum(0,pack)
			_tap("Scout")
			_tap("Advance")
			_tap("Plan")
			_tap("Sketch/GateE2" if hits < 0 else "Sketch/GateA1")
			_tap("key")
			_tap("Check")
			assert_eq(hub.sheet.get_node("Verdict").text,board.text(case[2]))
			assert_eq(hub.sheet.has_node("HITS"),hits >= 0)
			assert_eq(hub.sheet.has_node("Cause"),hits < 32)
			if hits >= 0:
				assert_eq(hub.sheet.get_node("HITS").text,"%d / 32" % hits)
				assert_eq(hub.sheet.get_node("DURATION").text,"1:40 – 2:00" if hits else "—")
				if hits < 32:
					assert_eq(hub.sheet.get_node("Cause").text,"%s × %d" % [board.text("WHY_KEY_LATE"),32-hits])
			_tap("Back")
			_tap("Clear")
			_tap("Back")
			_tap("Back")
			await get_tree().process_frame
