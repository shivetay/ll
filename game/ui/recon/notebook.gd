extends Control

signal closed
signal archived(id: String)
var _archive_page := -1
signal plan

const Run = preload("res://core/offline/recon_run.gd")
const Rules = preload("res://sim/recon/recon.gd")
const World = preload("res://sim/time/world_time.gd")
const Sketch = preload("sketch.gd")
const Icons = preload("res://ui/art/icons.gd")
const Plaque = preload("res://ui/plaque.gd")
const TITLE := preload("res://assets/fonts/alegreya/Alegreya.ttf")
const PAPER := Color("f6e2bb")
const GOLD := Color("efbb73")
const GREEN := Color("9cdaca")
const RED := Color("ffac93")
const TABS := ["NOTES", "SOURCES", "SCOUT"]
var run: Run
var sheet := Control.new()
var _frame := Control.new()
var _origin := Vector2.ZERO
var _offset := Vector2.ZERO
var _dragging := false
var _uncertain := false
var _icons := Icons.new(true)
var _frames := {}
var _tab := 0
var _page := 0
var _focus := ""
var _order := ["south"]
var _wait := 0
var _duration := 60
var _pending := {}
var _feedback := ""
var _data := {}
var _generation := 0
var _replay := -1
var _elapsed := 0.0
var _speed := 8
var _paused := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = Theme.new()
	theme.default_font = preload("res://assets/fonts/body.tres")
	var background := TextureRect.new()
	background.texture = preload("res://assets/art/sample/hideout.png")
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.modulate = Color("373338")
	add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_frame.clip_contents = true
	add_child(_frame)
	_frame.add_child(sheet)
	sheet.size = Vector2(1280, 720)
	resized.connect(_resize)
	_resize()
	refresh()


func _resize() -> void:
	var area := Rect2(Vector2.ZERO, size)
	if OS.get_name() == "Android":
		var safe := get_viewport().get_final_transform().affine_inverse() * Rect2(DisplayServer.get_display_safe_area())
		if area.intersects(safe):
			area = area.intersection(safe)
	var density := 1.0
	if OS.get_name() == "Android":
		density = get_viewport().get_final_transform().get_scale().x / DisplayServer.screen_get_scale()
	layout_in(area, density)


func layout_in(area: Rect2, dp_per_unit: float) -> void:
	_frame.position = area.position
	_frame.size = area.size
	var fit := minf(area.size.x / sheet.size.x, area.size.y / sheet.size.y)
	sheet.scale = Vector2.ONE * maxf(fit, 0.44 / dp_per_unit)
	sheet.position = (area.size - sheet.size * sheet.scale) / 2


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventScreenTouch and event.index == 0 and event.pressed:
		_origin = event.position
		_offset = sheet.position
		_dragging = false
	elif event is InputEventScreenDrag and event.index == 0:
		var margin := _frame.size - sheet.size * sheet.scale
		var delta: Vector2 = event.position - _origin
		if (margin.x < 0 or margin.y < 0) and delta.length() > 12 * sheet.scale.x:
			_dragging = true
		if _dragging:
			var centered := margin.max(Vector2.ZERO) / 2
			sheet.position = (_offset + delta).clamp(margin.min(centered), centered)


func _notification(what: int) -> void:
	if not is_node_ready() or not is_visible_in_tree():
		return
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_back.call_deferred()
	elif what == NOTIFICATION_TRANSLATION_CHANGED:
		refresh.call_deferred()


func _back() -> void:
	if _archive_page >= 0:
		_archive_page = -1
		refresh()
		return
	if _pending.is_empty() and _replay < 0:
		closed.emit()
	else:
		_pending = {}
		_replay = -1
		refresh()


func _t(key: String) -> String:
	return tr("REC_" + key)


func _date(minute: int) -> String:
	var stamp := World.at(minute)
	return "D%d  %02d:%02d" % [stamp.day, stamp.clock / 60, stamp.clock % 60]


func _label(box: Rect2, caption: String, height := 22, color := PAPER, title := false) -> Label:
	var label := Label.new()
	label.position = box.position
	label.size = box.size
	label.text = caption
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", height)
	label.add_theme_color_override("font_color", color)
	if title:
		label.add_theme_font_override("font", TITLE)
	label.mouse_filter = MOUSE_FILTER_IGNORE
	sheet.add_child(label)
	return label


func _button(id: String, box: Rect2, caption: String, action: Callable, style := 0,
		height := 24, icon := "") -> Button:
	var button := Button.new()
	button.name = id
	button.position = box.position
	button.size = box.size
	button.text = caption
	button.add_theme_font_override("font", TITLE)
	button.add_theme_font_size_override("font_size", height)
	button.focus_mode = Control.FOCUS_NONE
	if icon != "":
		button.icon = _icons.get_icon(icon)
		button.add_theme_constant_override("h_separation", 14)
	var fill: Color = [Color("192127"), Color("62442b"), Color("722f25"), Color("193e38")][style]
	for state: String in ["normal", "hover", "pressed", "disabled"]:
		var key := str(style) + state
		if not _frames.has(key):
			var color := fill.lightened(0.08) if state == "hover" else fill
			if state in ["pressed", "disabled"]:
				color = fill.darkened(0.3)
			_frames[key] = Plaque.frame(color, style > 0, 0)
			_frames[key].set_content_margin_all(12)
		button.add_theme_stylebox_override(state, _frames[key])
		var prefix := "" if state == "normal" else state + "_"
		button.add_theme_color_override("font_" + prefix + "color", PAPER if state != "disabled" else Color("bba98d"))
	button.pressed.connect(_invoke.bind(_generation, action), CONNECT_DEFERRED)
	sheet.add_child(button)
	return button


func _invoke(generation: int, action: Callable) -> void:
	if _dragging or generation != _generation or not is_visible_in_tree():
		return
	_feedback = ""
	action.call()
	if is_visible_in_tree():
		refresh()


func _tab_to(index: int) -> void:
	_tab = index
	_page = 0
	_focus = ""
	_replay = -1


func refresh() -> void:
	_generation += 1
	for child in sheet.get_children():
		sheet.remove_child(child)
		child.queue_free()
	_data = run.panel()
	if _data.report or run.journey.counting():
		_tab = 0
	if _replay >= 0:
		_focus = _data.trace[_replay].site
	set_process(_replay >= 0)
	if _archive_page >= 0:
		_archive()
		return
	if not run.journey.counting() and _pending.is_empty() and _replay < 0 and not run.journey.archive().is_empty():
		_button("Archive", Rect2(367, 0, 192, 110), tr("LOG_ARCHIVE"), _archive_to.bind(0), 0, 21)
	if run.slots.store.data.state.has("storm"):
		_label(Rect2(24,12,330,72),tr("STORM_TITLE"),32,GOLD,true)
	else:
		_label(Rect2(36, 12, 380, 72), _t("TITLE"), 45, GOLD, true)
	var stats := [_date(_data.now), str(_data.gold), "%d / 100" % _data.fatigue]
	for i in 3:
		var x := 585 + i * 225
		var art := TextureRect.new()
		art.texture = _icons.get_icon(["U03", "U04", "U07"][i])
		art.position = Vector2(x, 0)
		sheet.add_child(art)
		_label(Rect2(x + 70, 4, 152, 55), stats[i], 24)
	var map := Sketch.new()
	map.position = Vector2(34, 102)
	map.rows = _data.rows
	map.highlight = _focus
	if _tab == 2:
		map.picks = _order
		map.route = Rules.itinerary(_order, _wait, _duration)
	sheet.add_child(map)
	var arrival: int = maxi(_data.start, _data.now + (720 if _tab == 2 else 0)) + 1440
	_label(Rect2(42, 551, 560, 44), _t("RETURN") % [_date(arrival), _date(_data.deadline)]
		if not _data.complete else _t("FINISHED"), 19, RED if arrival > _data.deadline and not _data.complete else GOLD)
	var panel := ColorRect.new()
	panel.position = Vector2(620, 66)
	panel.size = Vector2(630, 523)
	panel.color = Color("121a20ed")
	sheet.add_child(panel)
	if _uncertain:
		_label(Rect2(650, 200, 580, 110), tr("SAVE_UNKNOWN"), 22, RED)
		_button("Back", Rect2(34, 604, 200, 110), _t("BACK"), _back)
		return
	if not _pending.is_empty():
		_confirm_view()
		return
	if _replay >= 0:
		_playback()
		return
	for i in 3:
		var tab := _button(TABS[i], Rect2(628 + i * 210, 70, 190, 110), _t(TABS[i]),
			_tab_to.bind(i), 1 if _tab == i else 0)
		tab.disabled = (_data.report or run.journey.counting() or run.slots.store.data.state.has("parent_visit")) and i != 0
	match _tab:
		0: _notes()
		1: _offers()
		2: _scout()
	_button("Back", Rect2(34, 604, 200, 110), _t("BACK"), _back)
	var action := _button("Plan", Rect2(928, 604, 322, 110), _t("REPORT" if _data.report else "PLAN"), plan.emit, 2, 27)
	if run.journey.counting():
		preload("res://ui/boot/countdown_panel.gd").bar(action, run.journey.remaining(), run.slots.store.data.visits.duration_s)


func show_offering(yard: bool) -> void:
	if run.complete():
		_ask({"kind": "reset"})
	elif run.panel().courtyard != yard and run.variant().allowed:
		_ask(run.variant())
	refresh()


func _archive_to(page: int) -> void:
	_archive_page = page


func _archive() -> void:
	var all := run.journey.archive()
	var start := _archive_page * 4
	_label(Rect2(36, 8, 1180, 72), tr("LOG_ARCHIVE"), 42, GOLD, true)
	for i in mini(4, all.size() - start):
		var item: Dictionary = all[start + i]
		var place := tr("LOG_UNKNOWN_PLACE") if item.yard == null else tr("LOG_YARD" if item.yard else "LOG_CASTLE")
		var title := "#%d   ·   %s   ·   %s   ·   %s" % [item.attempt, place, _date(item.back),
			tr("LOG_" + item.outcome) if item.outcome in ["SUCCESS", "ESCAPE", "CAUGHT", "PARTIAL"] else tr("PLAN_" + item.outcome)]
		if not item.read:
			title = "◆  " + title
		_button("Entry%d" % i, Rect2(38, 90 + i * 126, 1204, 110), title, archived.emit.bind(item.id), 0, 25)
	_button("Return", Rect2(38, 600, 370, 110), tr("REC_TITLE"), _back)
	if start > 0:
		_button("OlderPrev", Rect2(438, 600, 380, 110), tr("PLAN_PREV"), _archive_to.bind(_archive_page - 1))
	if start + 4 < all.size():
		_button("OlderNext", Rect2(846, 600, 396, 110), tr("PLAN_MORE"), _archive_to.bind(_archive_page + 1))


func _notes() -> void:
	var status: String = _data.wire
	var caption := _t("WIRE") + "  ·  " + _t(status)
	if status == "DISPUTE":
		caption += "  ·  " + _t("VERIFY")
	_label(Rect2(650, 180, 580, 36), _t(_feedback) if _feedback != "" else caption, 22,
		RED if status == "DISPUTE" or _feedback == "ERROR" else GOLD)
	var notes: Array = _data.notes.duplicate()
	notes.reverse()
	var count := ceili(notes.size() / 3.0)
	_page = clampi(_page, 0, count - 1)
	for i in mini(3, notes.size() - _page * 3):
		var note: Dictionary = notes[_page * 3 + i]
		var site: String = "book" if note.topic == "goal" else note.topic
		if note.topic == "tile":
			site = "south"
		if note.topic == "wire":
			site = "south" if note.value == "SOUTH" else "bell"
		var kind := Rules.note_status(_data,note)
		var line := _t(note.value) + "  ·  " + _t(kind)
		line += "\n" + _t(note.source) + "  ·  " + _t("UNTIL") % _date(note.until)
		_button("Fact%d" % i, Rect2(636, 216 + i * 129, 600, 110), line,
			func() -> void: _focus = site, 1 if site == _focus else 0, 21, "U08" if note.proof else "U09")
	if count > 1:
		_button("More", Rect2(254, 604, 160, 110), "%d / %d  ›" % [_page + 1, count],
			func() -> void: _page = (_page + 1) % count)
	if _data.complete or run.storm_retry():
		_button("Reset", Rect2(436, 604, 300, 110), _t("RESET"), _ask.bind({"kind": "reset"}))
	else:
		var variant := run.variant()
		if variant.allowed:
			_button("Variant", Rect2(436, 604, 256, 110), tr("PLAN_COURTYARD_ON" if _data.courtyard else "PLAN_COURTYARD_OFF"),
				_ask.bind(variant), 3 if _data.courtyard else 0, 21)
		if not run.journey.counting() and not _data.trace.is_empty():
			_button("Replay", Rect2(714, 604, 192, 110), _t("REPLAY"), _play, 0, 20)


func _offers() -> void:
	for i in 3:
		var product: String = Rules.OFFERS[i]
		var quote := run.offer(product)
		var price := _t("OWNED") if quote.price == 0 else _t("PRICE") % quote.price
		var caption := _t(product + "_OFFER") + "\n" + price
		var button := _button(product, Rect2(636, 210 + i * 130, 600, 110), caption,
			_ask.bind(quote), 0, 22, ["U09", "U08", "U02"][i])
		button.disabled = not quote.allowed


func _toggle(site: String) -> void:
	if site in _order:
		_order.erase(site)
	else:
		_order.append(site)


func _scout() -> void:
	for i in 3:
		var site: String = Rules.SITES[i]
		var position := _order.find(site)
		var prefix := "%d · " % (position + 1) if position >= 0 else ""
		_button(site, Rect2(628 + i * 210, 228, 190, 110), prefix + _t(site), _toggle.bind(site),
			3 if position >= 0 else 0, 21)
	_button("Wait", Rect2(628, 358, 295, 110), _t("WAIT") % _wait,
		func() -> void: _wait = (_wait + 30) % 600, 0, 22)
	_button("Length", Rect2(943, 358, 295, 110), _t("LENGTH") % _duration,
		func() -> void: _duration = 30 if _duration == 180 else _duration + 15, 0, 22)
	var request := run.trip(_order, _wait, _duration)
	var info := _t("BLOCK")
	if not Rules.fits(_data.now, _data.deadline):
		info = _t("LATE")
	elif request.route.is_empty():
		info = _t("INVALID")
	else:
		info += "\n" + _schedule(request.route)
	_label(Rect2(646, 478, 590, 96), info, 20, GOLD if request.allowed else RED)
	_button("Review", Rect2(394, 604, 354, 110), _t("REVIEW"), _ask.bind(request), 3).disabled = not request.allowed


func _schedule(route: Array) -> String:
	var lines := PackedStringArray()
	for step: Dictionary in route:
		var minute: int = World.at(_data.now + step.start).clock
		lines.append("%s %02d:%02d" % [_t(step.site), minute / 60, minute % 60])
	return "   ".join(lines)


func _ask(action: Dictionary) -> void:
	_pending = action


func _confirm_view() -> void:
	var kind: String = _pending.kind
	var caption := _t("RESET_DETAIL")
	var title := _t("RESET")
	if kind == "reset" and run.slots.store.data.state.has("storm"):
		caption = tr("STORM_LEAVE")
	elif kind == "variant":
		title = tr("PLAN_COURTYARD" if _pending.enable else "PLAN_SIMPLE")
		caption = tr("PLAN_YARD_INFO" if _pending.enable else "PLAN_SIMPLE_INFO")
	elif kind == "buy":
		title = _t(_pending.product + "_OFFER")
		caption = _t(_pending.product + "_DETAIL")
		if _pending.product == "RUMOUR":
			caption = caption % _pending.hours
		caption += "\n\n" + _t("BALANCE") % [
			_pending.price, _data.gold - _pending.price]
	elif kind == "scout":
		title = _t("SCOUT")
		caption = _schedule(_pending.route) + "\n" + _t("TRAVEL") + "\n\n" + _t("AFTER") % [
			_date(_data.now + 720), mini(100, _data.fatigue + 6), _date(maxi(_data.start, _data.now + 720) + 1440)]
		if _data.notes.any(func(n: Dictionary) -> bool: return n.until > _data.now and n.until <= _data.now + 720):
			caption += "\n" + _t("EXPIRES")
	_label(Rect2(656, 134, 550, 76), title, 30, GOLD, true)
	var label := _label(Rect2(656, 220, 550, 342), caption, 23)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_button("Cancel", Rect2(34, 604, 220, 110), _t("CANCEL"), _back)
	_button("Confirm", Rect2(888, 604, 360, 110), _t("CONFIRM"), _commit, 2, 27)


func _commit() -> void:
	var result := run.confirm(_pending)
	_uncertain = result == ERR_BUSY
	_feedback = "ERROR" if result != OK else ""
	if result == OK and _pending.kind == "scout" and run.panel().wire != "PROOF":
		_feedback = "MISSED"
	if result == OK and _pending.kind == "reset":
		_order = ["south"]
		_wait = 0
		_duration = 60
	_pending = {}
	_tab_to(0)


func _play() -> void:
	_replay = 0
	_elapsed = 0
	_paused = false


func _process(delta: float) -> void:
	if not is_visible_in_tree() or _paused or _replay < 0 or _replay + 1 >= _data.trace.size():
		return
	_elapsed += delta * _speed
	if _elapsed >= 16:
		_advance()


func _advance() -> void:
	_elapsed = 0
	_replay = (_replay + 1) % _data.trace.size()
	refresh()


func _playback() -> void:
	var step: Dictionary = _data.trace[_replay]
	_label(Rect2(650, 140, 540, 80), _t("REPLAY"), 32, GOLD, true)
	_label(Rect2(650, 242, 570, 120), _date(step.at) + "  ·  " + _t(step.site) + "\n" +
		_t("FOUND") % step.found, 24)
	_button("Pause", Rect2(640, 430, 250, 110), _t("PLAY" if _paused else "PAUSE"),
		func() -> void: _paused = not _paused)
	_button("Speed", Rect2(912, 430, 152, 110), "×%d" % _speed,
		func() -> void: _speed = 4 if _speed == 16 else _speed * 2)
	_button("Next", Rect2(1086, 430, 144, 110), "›", _advance, 0, 38)
	_button("Back", Rect2(34, 604, 250, 110), _t("NOTES"), _back)
