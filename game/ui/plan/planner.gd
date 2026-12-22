extends CanvasLayer

signal closed
signal revision_requested(id: String, step: int)
var log_panel := preload("report_panel.gd").new()
signal draft_changed(draft: Dictionary)
signal visit_requested(draft: Dictionary, dry: bool, operation_id: int)

const World = preload("res://sim/time/world_time.gd")
const Editor = preload("res://sim/plan/plan_editor.gd")
const View = preload("res://sim/recon/knowledge_view.gd")
const Board = preload("castle_board.gd")
const Art = preload("card_art.gd")
const Icons = preload("res://ui/art/icons.gd")
const Card = preload("res://ui/art/action_card.gd")
const Route = preload("res://ui/castle/route_preview.gd")
const PAGE := 6
const DARK := Color("161e23")
const GOLD := Color("efbb73")
const PAPER := Color("edd7b2")
const GREEN := Color("294b42")
const RED := Color("723832")

const Bag = preload("res://sim/plan/loadout.gd")
var packing := preload("loadout_panel.gd").new()
var tools := preload("planner_tools.gd").new()
const Forecast = preload("res://sim/plan/forecast.gd")
const ForecastPanel = preload("forecast_panel.gd")
var forecast := preload("res://core/plan_forecast.gd").new()
var _memory_trial := false
var practice := false
const VisitAudio = preload("res://ui/audio/visit_audio.gd")
var sound: VisitAudio
var backup_panel := preload("backup_panel.gd").new()
var deck := preload("deck.gd").new()
var icons := {}
var frame := Control.new()
var _origin := Vector2.ZERO
var _offset := Vector2.ZERO
var _dragging := false
var board := Board.new()
var editor: Editor
var target: String
var page := 0
var delay := 10
var pending_delay := 10
var waiting := false
var _report := {}
var _next_operation := 1
var _copy := {}
var _first_row := 0
var _route_open := false
var _generation := 0
var _last_draft := {}


func setup(view: View) -> void:
	var atlas := Icons.new(true)
	for i in range(1, 15):
		var id := "A%02d" % i
		icons[id] = atlas.get_icon(id)
	icons.merge({"wait": atlas.get_icon("A01"), "take": atlas.get_icon("A13"), "exit": atlas.get_icon("A14")})
	for verb: String in Art.ICONS:
		icons[verb] = Art.texture(verb)
	icons.run = icons.move
	board.view = view
	editor = Editor.new(view)
	target = view.objects.ledger
	board.size = Vector2(1280, 720)
	add_child(frame)
	frame.clip_contents = true
	frame.add_child(board)
	board.theme = Theme.new()
	board.theme.default_font = Board.BODY
	board.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func draft() -> Dictionary:
	var value := {"entry": editor.entry, "start_min": editor.start, "steps": editor.steps.duplicate(true),
		"selected": editor.selected, "target": target, "page": page, "delay": delay}
	if board.view.rules.has("cards"):
		value.merge({"deck_open": tools.deck_open, "deck_page": deck.page, "large": tools.large})
		value["backup"] = editor.backup.duplicate(true)
	if board.view.rules.has("patrol"):
		value["bag"] = Bag.suggest(value, board.view.rules.gold, board.view) if packing.choice.is_empty() else packing.choice.duplicate()
		value["auto_pack"] = packing.choice.is_empty()
	return value


func restore(saved: Dictionary, report: Dictionary) -> void:
	if saved.is_empty():
		return
	if saved.has("bag") and not saved.get("auto_pack", false):
		packing.choice = saved.bag.duplicate()
	editor.edit_copy(saved)
	_select(saved.selected)
	target = saved.get("target", target)
	page = saved.get("page", page)
	delay = saved.get("delay", delay)
	tools.deck_open = saved.get("deck_open", false)
	tools.large = saved.get("large", false)
	deck.page = clampi(saved.get("deck_page", 0), 0, 5)
	_last_draft = draft()
	if not report.is_empty():
		show_report(report, saved)


func _ready() -> void:
	get_viewport().size_changed.connect(_resize)
	_resize()
	_refresh()


func _exit_tree() -> void:
	forecast.close()


func _process(_delta: float) -> void:
	if visible and _route_open and log_panel.playing_view:
		log_panel.advance(self, _delta)
	if not visible or not _report.is_empty() or not board.view.rules.has("patrol"):
		return
	if editor.sync_knowledge():
		_refresh()
	if not forecast.poll(Time.get_ticks_msec()):
		return
	if tools.panel == "forecast":
		ForecastPanel.redraw(self)
	elif board.has_node("Forecast"):
		var button: Button = board.get_node("Forecast")
		button.text = ForecastPanel.caption(self)
		button.accessibility_name = button.text


func _pin() -> void:
	forecast.pin(Time.get_ticks_msec())


func _resize() -> void:
	var area := get_viewport().get_visible_rect()
	if OS.get_name() == "Android":
		var safe := Rect2(DisplayServer.get_display_safe_area())
		var visible_area := area.intersection(get_viewport().get_final_transform().affine_inverse() * safe)
		if visible_area.has_area():
			area = visible_area
	var dp_per_unit := 1.0
	if OS.get_name() == "Android":
		dp_per_unit = get_viewport().get_final_transform().get_scale().x / DisplayServer.screen_get_scale()
	layout_in(area, dp_per_unit)


## 96 jednostek na dotyk, 16 na odstęp. Przy małym obszarze pozwól przewijać.
func layout_in(area: Rect2, dp_per_unit: float) -> void:
	frame.position = area.position
	frame.size = area.size
	var fit := minf(area.size.x / board.size.x, area.size.y / board.size.y)
	var ratio := maxf(fit, 0.5 / dp_per_unit)
	board.scale = Vector2.ONE * ratio
	board.position = (area.size - board.size * ratio) / 2
	var wide := board.side_width >= 180
	board.side_width = ceilf(maxf(0, board.position.x / ratio))
	if wide != (board.side_width >= 180) and is_node_ready():
		_refresh.call_deferred()
	board.queue_redraw()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventScreenTouch and event.index == 0 and event.pressed:
		_origin = event.position
		_offset = board.position
		_dragging = false
	elif event is InputEventScreenTouch and event.index == 0 and not event.pressed:
		if _dragging:
			_swipe(event.position)
			set_deferred("_dragging", false)
	elif event is InputEventScreenDrag and event.index == 0:
		var delta: Vector2 = event.position - _origin
		var margin := frame.size - board.size * board.scale
		var next := (_offset + delta).clamp(margin.min(Vector2.ZERO), Vector2.ZERO)
		if margin.x >= 0:
			next.x = margin.x / 2
		if margin.y >= 0:
			next.y = margin.y / 2
		if _dragging or delta.length() > 12 * board.scale.x:
			_dragging = true
			board.position = next


func _swipe(end: Vector2) -> void:
	var delta := (end - _origin) / board.scale
	if frame.size.x < board.size.x * board.scale.x or absf(delta.x) < maxf(64, absf(delta.y)):
		return
	var y := (_origin.y - frame.position.y - _offset.y) / board.scale.y
	var key := "Next" if delta.x < 0 else "Prev"
	if tools.panel == "list":
		key = "List" + key
	elif y >= 616:
		key = "Deck" + key
	elif y < 504 or y > 600:
		return
	if board.has_node(key):
		_swipe_button.call_deferred(key, _generation)


func _swipe_button(key: String, generation: int) -> void:
	if generation == _generation and board.has_node(key):
		_dragging = false
		board.get_node(key).pressed.emit()


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT] and _route_open:
		log_panel.pause(self)
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_refresh.call_deferred()
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and visible and is_inside_tree():
		_back()


func _back() -> void:
	if tools.panel == "confirm_launch":
		tools.open_bag()
		_refresh()
	elif tools.panel != "":
		tools.close()
		_refresh()
	elif backup_panel.opened:
		backup_panel.opened = false
		_refresh()
	elif deck.selected != "":
		deck.close()
		_refresh()
	elif _route_open:
		_show_route(false)
		_refresh()
	elif _finished():
		closed.emit()
	elif not _report.is_empty():
		_edit_copy()
		_refresh()
	elif waiting:
		waiting = false
		_refresh()
	else:
		closed.emit()


func _text(key: String) -> String:
	if board.view != null and board.view.rules.has("k4") and key in ["use","desk","A13","ledger","E_use","E_A13"]:
		return tr("K4_"+key.to_upper())
	return tr("PLAN_" + key)


func _label(box: Rect2, caption: String, font_size := 21, ink := PAPER) -> Label:
	var label := Label.new()
	label.text = caption
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", ink)
	label.position = box.position
	label.size = box.size
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.add_child(label)
	return label


func _card(id: String, box: Rect2, caption: String, action: Callable,
		state: int, font_size: int, selected := false) -> void:
	var card := Card.new()
	card.name = id
	card.accessibility_name = caption + (" · " + tr("ART_CONFLICT") if state == Card.CONFLICT else "")
	card.position = box.position
	card.size = box.size
	card.add_theme_font_size_override("font_size", font_size)
	card.present(caption, icons.get(id), state, "", selected)
	card.pressed.connect(_queue_action.bind(action))
	board.add_child(card)


func _button(id: String, box: Rect2, caption: String, action: Callable,
		fill := DARK, font_size := 21) -> void:
	var button := Button.new()
	button.name = id
	button.text = caption
	button.position = box.position
	button.size = box.size
	button.focus_mode = Control.FOCUS_ALL
	button.accessibility_name = caption
	match id:
		"DeckPrev": button.accessibility_name = _text("PREV_DECK")
		"DeckNext": button.accessibility_name = _text("NEXT_DECK")
		"Prev": button.accessibility_name = _text("PREV")
		"Next": button.accessibility_name = _text("MORE")
		"Time": button.accessibility_name = _text("DATE") + " " + caption
	button.add_theme_font_size_override("font_size", font_size)
	var ink := Board.INK if fill == PAPER or fill == GOLD else PAPER
	for state in ["normal", "hover", "pressed"]:
		var style := StyleBoxFlat.new()
		style.bg_color = fill if state == "normal" else fill.lightened(0.17)
		style.set_border_width_all(3)
		style.border_color = Color("b07c4a") if fill == DARK else GOLD
		style.shadow_color = Color("100c19")
		style.shadow_offset = Vector2(0, 4)
		style.shadow_size = 1
		button.add_theme_stylebox_override(state, style)
		button.add_theme_color_override("font_" + ("" if state == "normal" else state + "_") + "color", ink)
	button.pressed.connect(_queue_action.bind(action))
	board.add_child(button)


func _queue_action(action: Callable) -> void:
	if not _dragging:
		_activate.call_deferred(action, _generation)


func _activate(action: Callable, generation: int) -> void:
	## Po przebudowie odrzuć oczekujące dotknięcia poprzednich kontrolek.
	if generation != _generation or not visible:
		return
	var editing := sound != null and _report.is_empty()
	var previous := editor.steps.duplicate(true) if editing else []
	var was_clear := editing and editor.conflicts.is_empty()
	action.call()
	if editing and visible and _report.is_empty():
		var conflict := was_clear and not editor.conflicts.is_empty()
		if conflict or previous != editor.steps:
			sound.pulse(conflict)
			sound.play("S04" if conflict else "S01")
	if visible:
		_refresh()


func _refresh() -> void:
	if not is_inside_tree():
		return
	_generation += 1
	for node in board.get_children():
		if node == board.layers:
			continue
		board.remove_child(node)
		node.queue_free()
	var current := draft()
	if board.view.rules.has("patrol") and _report.is_empty():
		editor.preview_bag(current)
	board.trial = _report.planned if _route_open else editor.result.trial
	board.comparing = _route_open
	board.selected = -1 if _route_open else editor.selected
	board.queue_redraw()
	if not _report.is_empty():
		if _route_open:
			_draw_route()
		else:
			_draw_report()
		return
	if board.view.rules.has("patrol"):
		var valid: bool = editor.result.errors.is_empty() and editor.bag_valid
		forecast.update(board.view, current, valid, Time.get_ticks_msec())
	if current != _last_draft:
		_last_draft = current
		draft_changed.emit(current)
	if tools.panel != "":
		tools.draw(self)
		return
	if backup_panel.opened:
		backup_panel.draw(self)
		return
	if deck.selected != "":
		deck.draw(self)
		return
	_header()
	_map()
	_timeline()
	_deck()
	if waiting:
		_wait_dialog()


func _header() -> void:
	_button("Back", Rect2(12, 6, 112, 96), _text("BACK"), _back)
	if editor.result.errors.is_empty():
		var prepare := board.view.rules.has("patrol")
		if not prepare or editor.bag_valid:
			_button("Trial", Rect2(140, 6, 104, 96), _text("TRIAL"), _request.bind(true, _next_operation), DARK, 19)
		if not editor.result.forecast.get("failure_step", 0):
			var action := tools.open_bag if prepare else _request.bind(false, _next_operation)
			_button("Execute", Rect2(260, 6, 110, 96), _text("BAG_NEXT" if prepare else "RUN"), action, GREEN, 19)
	else:
		_label(Rect2(130, 6, 250, 96), _text("TITLE"), 24)
	var alt := "south" if editor.entry == "west" else "west"
	_button("Entry", Rect2(386, 6, 210, 96), _text("ENTRY") + " · " + _text(editor.entry),
		editor.choose.bind(alt, editor.start), GREEN, 19)
	if board.view.rules.has("cards"):
		_button("Time", Rect2(612, 6, 118, 96), _clock(editor.start), tools.open_time.bind(editor.start), DARK, 24)
		_button("Auto", Rect2(746, 6, 132, 96), _text("AUTO"), editor.auto_route, GREEN, 19)
		_button("Clear", Rect2(894, 6, 118, 96), _text("CLEAR"), editor.clear_steps, DARK, 19)
		_button("Undo", Rect2(1028, 6, 112, 96), _text("UNDO"), _undo, DARK, 19)
		_button("Redo", Rect2(1156, 6, 112, 96), _text("REDO"), _redo, DARK, 19)
		return
	var late := editor.start != board.view.minute
	_button("Time", Rect2(612, 6, 118, 96), _clock(editor.start),
		editor.choose.bind(editor.entry, board.view.minute + (0 if late else 1)), RED if editor.start + 1440 > board.view.deadline else DARK, 24)
	_button("Auto", Rect2(746, 6, 180, 96), _text("AUTO"), editor.auto_route, GREEN)
	_button("Clear", Rect2(942, 6, 152, 96), _text("CLEAR"), editor.clear_steps)
	_button("Undo", Rect2(1110, 6, 158, 96), _text("UNDO"), _undo)


static func _clock(minute: int) -> String:
	var time: int = World.at(minute).clock
	return "%02d:%02d" % [time / 60, time % 60]


func _point(id: String) -> void:
	target = id
	deck.page = 0
	tools.deck_open = board.view.rules.has("cards")


func _collapse() -> void:
	tools.deck_open = false


func _map() -> void:
	var tick := 0
	if editor.selected >= 0 and editor.selected < board.trial.size():
		tick = board.trial[editor.selected].end_s
	if editor.conflicts.has(editor.selected):
		tick = editor.conflicts[editor.selected].tick
	if board.side_width >= 180 and board.view.rules.has("observed"):
		tools.side_panel(self, tick)
	var patrol := editor.patrol_at(tick)
	if board.view.rules.has("patrol"):
		var message := _text("NO_PATROL" if board.view.rules.has("observed") else "UNKNOWN_ROUTE")
		if patrol != "":
			message = _text("PATROL") + " · " + _text(patrol)
		_label(Rect2(380, 284, 350, 78), "%d s · %s" % [tick, message], 19, GOLD).name = "Patrol"
	for id: String in board.view.points:
		var p := Board.center(board.view.points[id])
		var color := GOLD if id == target else (GREEN if id == editor.entry else DARK)
		var caption := _text(id)
		for i in board.trial.size():
			var step: Dictionary = board.trial[i]
			if not step.get("retreat", false) and step.action in ["move", "run", "A03"] \
					and step.target == id and step.get("dest", id) == id:
				caption = "%d · %s" % [i + 1, caption]
				break
		_button(id, Rect2(p - Vector2(66, 48), Vector2(132, 96)), caption,
			_point.bind(id), RED if patrol == id else color, 19)
	if practice:
		_wire_summary()
		if board.view.rules.has("courtyard"):
			var wind := "WIND_UNKNOWN"
			if board.view.rules.has("wind_known"):
				var direction := preload("res://data/courtyard.gd").wind(editor.start, 0)
				wind = "WIND_EAST" if direction == Vector2i.RIGHT else "WIND_WEST"
			_label(Rect2(886, 108, 368, 54), _text(wind), 20, Color("9cdaca")).name = "Wind"
	for note: Dictionary in board.view.notes.entries(board.view.minute):
		if note.status == "rumour" and note.target == "bell":
			_label(Rect2(36, 108, 320, 54), _text("bell") + " · " + _text("RUMOUR"), 21, GOLD)
		if note.status == "confirmed" and note.target == "desk":
			_label(Rect2(560, 108, 300, 54), _text("seal") + " · " + _text("CONFIRMED"), 21)
	var back := board.view.return_minute(editor.start)
	_label(Rect2(890, 284, 370, 42), _text("RETURN") + "   " +
		("D%d  %s" % [World.at(back).day, _clock(back)]), 22)
	for issue: Dictionary in editor.result.errors:
		if issue.code == "DEADLINE":
			var warning := _label(Rect2(890, 326, 370, 42), _text("DEADLINE"), 20, Color("ff9c84"))
			warning.name = "Deadline"


func _wire_summary() -> void:
	var facts := board.view.notes.entries(editor.start)
	var status := preload("res://sim/recon/recon.gd").status(
		{"notes": facts.filter(func(f: Dictionary) -> bool: return f.get("topic") == "wire")}, "wire", editor.start)
	var title := tr("REC_WIRE")
	for fact: Dictionary in facts:
		if fact.get("topic") == "wire" and fact.status != "expired" and (status != "PROOF" or fact.proof):
			if status != "DISPUTE":
				title = tr("REC_" + fact.value)
			break
	_label(Rect2(36, 108, 500, 54), title + " · " + tr("REC_" + status), 21, GOLD)


func _select(index: int) -> void:
	editor.selected = index
	page = maxi(0, index) / PAGE


func _pick(index: int) -> void:
	if board.view.rules.has("cards") and index == editor.selected:
		deck.edit(self, editor.steps[index])
	else:
		_select(index)
		deck.page = 0


func _step_name(step: Array) -> String:
	if step[0] in ["move", "run", "A03"]:
		return _text(step[0]) + " · " + _text(step[1])
	if step[0] in ["A08", "A14"] and step[1] in ["key", "force", "pick", "gate", "canal", "vertical"]:
		return _text(step[1])
	if step[0] == "A01" and step[1] is int:
		return _text("wait") + " " + _clock(step[1])
	if step[0] == "wait":
		return _text("wait") + " %d s" % step[1]
	return _text(step[0])


func _timeline() -> void:
	var last := maxi(0, editor.steps.size() - 1) / PAGE
	page = clampi(page, 0, last)
	var error := -1
	var status: String
	var fill := GREEN
	if not editor.result.errors.is_empty():
		fill = RED
		for issue: Dictionary in editor.result.errors:
			if issue.code == "DEADLINE":
				continue
			status = _text(issue.code)
			if issue.path.begins_with("/plan/steps/"):
				error = issue.path.split("/")[3].to_int()
				status = _text("STEP") % (error + 1) + " · " + status
				break
	elif editor.result.forecast.warning != "":
		status = _text(editor.result.forecast.warning)
		if editor.result.forecast.warning in ["RETREAT", "B_FORCED"]:
			status += " · %d s" % editor.result.forecast.end_s
		error = editor.result.forecast.get("failure_step", 0) - 1
		if error >= 0:
			status = _text("STEP") % (error + 1) + " · " + status
		fill = RED
	else:
		status = _text("OK") + "   %d / %d s" % [editor.result.forecast.end_s, board.view.window[1]]
	if fill == GREEN and not editor.conflicts.is_empty():
		error = editor.conflicts.keys()[0]
		status = _text("STEP") % (error + 1) + " · " + _text("MEETING")
		fill = RED
	if error >= 0:
		_button("Error", Rect2(12, 392, 406, 96), status, _select.bind(error), fill, 19)
	else:
		_label(Rect2(12, 392, 406, 96), status, 21, GOLD if fill == GREEN else Color("ff9c84"))
	_button("Start", Rect2(434, 392, 160, 96), _text("FIRST"), _select.bind(-1))
	if board.view.rules.has("cards") and not editor.steps.is_empty():
		_button("PlanB", Rect2(1096, 392, 172, 96), "%s %d/%d" % [_text("B"), editor.backup.rules.size(), board.view.rules.get("slots", 1)], backup_panel.open.bind(self), GOLD, 19)
	if editor.selected >= 0:
		_button("Earlier", Rect2(610, 392, 146, 96), _text("EARLIER"), _shift.bind(-1))
		_button("Later", Rect2(772, 392, 146, 96), _text("LATER"), _shift.bind(1))
		_button("Delete", Rect2(934, 392, 146, 96), _text("DELETE"), _remove, RED)
	else:
		_label(Rect2(610, 392, 470 if board.view.rules.has("cards") else 650, 96), _text("B_PICK" if board.view.rules.has("cards") else "HINT"), 19)
	if page > 0:
		_button("Prev", Rect2(8, 504, 96, 96), "<", _page.bind(-1))
	if page < last:
		_button("Next", Rect2(1176, 504, 96, 96), ">", _page.bind(1))
	for i in range(page * PAGE, mini(editor.steps.size(), (page + 1) * PAGE)):
		var timing := "—"
		if i < board.trial.size() and not board.trial[i].get("retreat", false):
			timing = "%d–%d s" % [board.trial[i].start_s, board.trial[i].end_s]
		for rule: Dictionary in editor.backup.rules:
			if rule.step == i:
				timing = "B · " + timing
				break
		var state := Card.READY if editor.result.errors.is_empty() else Card.NORMAL
		if i == editor.selected:
			state = Card.SELECTED
		if i == error or tools.warning(self, i) != "":
			state = Card.CONFLICT
		_card("Step%d" % i, Rect2(120 + (i % PAGE) * 176, 504, 160, 96),
			"%d. %s\n%s" % [i + 1, _step_name(editor.steps[i]), timing], _pick.bind(i), state, 16, i == editor.selected)


func _redo() -> void:
	editor.redo()
	_select(editor.selected)


func _undo() -> void:
	editor.undo()
	_select(editor.selected)


func _page(delta: int) -> void:
	page += delta
	_select(mini(page * PAGE, editor.steps.size() - 1))


func _shift(delta: int) -> void:
	editor.shift(delta)
	_select(editor.selected)


func _remove() -> void:
	editor.remove_step()
	_select(editor.selected)


func _add(step: Array) -> void:
	editor.insert_step(step)
	_select(editor.selected)
	waiting = false


func _deck() -> void:
	if board.view.rules.has("cards"):
		if tools.deck_open:
			deck.draw(self)
		else:
			tools.footer(self)
		return
	var where := _text("BEFORE") if editor.selected < 0 else _text("AFTER") % (editor.selected + 1)
	_label(Rect2(4, 616, 220, 96), where, 19, GOLD)
	var cards := [["move", target], ["wait", delay], ["use", "desk"], ["take", "ledger"], ["exit", board.view.exit_id]]
	for i in cards.size():
		var card: Array = cards[i]
		var name_key: String = card[0]
		var action := _ask_wait if name_key == "wait" else _add.bind(card)
		_card(name_key, Rect2(232 + i * 210, 616, 194, 96), _step_name(card), action, Card.NORMAL, 18)


func _ask_wait() -> void:
	pending_delay = delay
	waiting = true


func _cancel_wait() -> void:
	waiting = false


func _adjust(delta: int) -> void:
	pending_delay = clampi(pending_delay + delta, 1, 179)


func _confirm_wait() -> void:
	delay = pending_delay
	_add(["wait", delay])


func _wait_dialog() -> void:
	var shade := ColorRect.new()
	shade.name = "Shade"
	shade.color = Color("101321d9")
	shade.size = board.size
	board.add_child(shade)
	var panel := ColorRect.new()
	panel.name = "WaitPanel"
	panel.color = DARK
	panel.position = Vector2(210, 128)
	panel.size = Vector2(860, 414)
	board.add_child(panel)
	_label(Rect2(240, 150, 800, 88), _text("wait") + "   %d s" % pending_delay, 38)
	for i in 4:
		var delta: int = [-10, -1, 1, 10][i]
		_button("Adjust%d" % i, Rect2(244 + i * 202, 260, 186, 98), "%+d" % delta, _adjust.bind(delta), PAPER, 30)
	_button("Cancel", Rect2(244, 394, 388, 96), _text("CANCEL"), _cancel_wait)
	_button("Add", Rect2(648, 394, 388, 96), _text("ADD"), _confirm_wait, GREEN)


func _request(dry: bool, operation_id: int) -> void:
	## Oba przyciski tego samego szkicu mają wspólny numer przed odroczeniem.
	if operation_id != _next_operation or not _report.is_empty():
		return
	_next_operation += 1
	if dry and board.view.rules.has("patrol"):
		_memory_trial = true
		_report = Forecast.sample(board.view.snapshot(), draft(), 0, true)
		if _report.is_empty():
			_report = {"code": "INVALID"}
		_first_row = 0
		return
	tools.close()
	visit_requested.emit(draft(), dry, operation_id)


func show_report(report: Dictionary, plan: Dictionary) -> void:
	_last_draft = {}
	_report = report if not report.is_empty() else {"code": "INVALID"}
	_copy = plan if not report.is_empty() else {}
	if report.has("outcome"):
		log_panel.setup(self)
	_first_row = 0


func _edit_copy() -> void:
	if _memory_trial:
		_memory_trial = false
		_report = {}
		return
	if not _copy.is_empty():
		editor.edit_copy(_copy)
		_select(-1)
	_copy = {}
	_report = {}


func _turn(offset: int) -> void:
	_first_row += offset


func _finished() -> bool:
	return practice and _report.has("dry") and not _report.dry


## Zachowaj kolejność decyzji i kart o tym samym czasie rozpoczęcia.
static func report_rows(report: Dictionary, trial_playback := false) -> Array:
	var rows := []
	var actions: Array = report.timeline.duplicate()
	if (report.has("outcome") or trial_playback) and report.has("unfinished"):
		for cut: Dictionary in report.get("interruptions", [report.unfinished]):
			var row := cut.duplicate()
			row["interrupted"] = true
			row.end_s = mini(report.tick, row.end_s)
			var pos := 0
			while pos < actions.size() and actions[pos].start_s < row.start_s:
				pos += 1
			actions.insert(pos, row)
	var decisions: Array = report.get("decisions", [])
	var security: Array = report.get("security", [])
	if (report.has("outcome") or trial_playback) and report.has("cause"):
		security = security.duplicate()
		var tick: int = report.cause.observed_at
		var pos := 0
		while pos < security.size() and security[pos].tick < tick:
			pos += 1
		security.insert(pos, {"tick": tick, "kind": "DETECTED", "volume": 0})
	var i := 0
	var j := 0
	var k := 0
	while i < decisions.size() or j < security.size() or k < actions.size():
		var incident: int = security[j].tick if j < security.size() else 2147483647
		var decision: int = decisions[i].tick if i < decisions.size() else 2147483647
		var start: int = actions[k].start_s if k < actions.size() else 2147483647
		if incident <= mini(decision, start):
			rows.append({"incident": security[j]})
			j += 1
		elif decision <= start:
			rows.append({"decision": decisions[i]})
			i += 1
		else:
			rows.append(actions[k])
			k += 1
	if report.has("outcome") and report.code != "SUCCESS" and decisions.is_empty() and not report.has("cause"):
		rows.append({"tick": report.tick, "result": report.code})
	return rows


func _draw_report() -> void:
	if _report.has("outcome"):
		log_panel.draw(self)
		return
	var paper := ColorRect.new()
	paper.size = board.size
	paper.color = Board.INK
	board.add_child(paper)
	if _finished():
		_button("Notebook", Rect2(880, 568, 300, 96), tr("REC_TITLE"), _back, GREEN, 26)
	else:
		_button("EditCopy", Rect2(880, 568, 300, 96), _text("F_BACK" if _memory_trial else "FIX"), _edit_copy, GREEN, 26)
	if _report.code == "INVALID":
		_label(Rect2(70, 260, 1140, 100), _text("INVALID"), 32)
		return
	if not _report.get("track", []).is_empty():
		_button("Route", Rect2(580, 568, 280, 96), _text("ROUTE"), _show_route.bind(true))
	var title := _text("TRIAL" if _report.dry else "REPORT")
	var heading := "%s #%d    /    %s" % [title, _report.attempt, _text("TITLE")]
	_label(Rect2(60, 16, 1160, 50), _text("F_TRIAL") if _memory_trial else heading, 24, GOLD)
	var outcome := _text(_report.code) + "   ·   %d s" % _report.tick
	var color := Color("8bddad") if _report.code == "SUCCESS" else Color("ffa18a")
	_label(Rect2(60, 68, 1160, 64), outcome, 36, color)
	var info := _text("FREE")
	if _memory_trial and board.view.rules.get("k4") == "signature" and board.view.notes.status("leon",editor.start) != "confirmed":
		info += " · " + _text("F_K4_BLIND")
	if not _report.dry:
		var date := World.at(_report.return_min)
		info = _text("COST") % [date.day, int(date.clock / 60), date.clock % 60, _report.fatigue]
		if _report.has("kit"):
			info = _text("VISIT") % [date.day, date.clock / 60, date.clock % 60, _report.fatigue]
			info += "   ·   " + _text("BAL") % [_report.kit.gold, _report.active]
	_label(Rect2(60, 134, 1160, 40), info, 21)
	if _report.code == "MISSING_STAMP":
		_label(Rect2(60, 177, 1160, 44), _text("TIP"), 24, GOLD)
	elif _report.has("cause"):
		var cause: Dictionary = _report.cause
		_label(Rect2(60, 177, 1160, 44), _text("CAUSE") % [cause.source, cause.observed_at], 24, GOLD)
	elif _report.has("alarm"):
		var summary := _text("ALARM") + " %d" % _report.alarm
		for id: String in _report.discoveries:
			summary += "   ·   " + _text(id.to_upper())
		_label(Rect2(60, 177, 1160, 44), summary, 23, GOLD)
	if _report.get("kit", {}).has("refund"):
		_label(Rect2(48, 212, 1184, 26), _text("BAG_RECEIPT") % [_report.kit.spent, _report.kit.refund], 18, GOLD)
	var rows := report_rows(_report)
	for i in range(_first_row, mini(rows.size(), _first_row + PAGE)):
		var row: Dictionary = rows[i]
		var y := 234 + (i - _first_row) * 51
		_label(Rect2(90, y, 128, 48), "%02d" % (i + 1), 22, GOLD)
		if row.has("incident"):
			var e: Dictionary = row.incident
			var line := "%d s  ·  %s" % [e.tick, _text(e.kind)]
			if e.kind == "ALARM":
				line += " %d" % e.level
			if e.has("cause"):
				line += "  ·  " + _text("DISCOVERED")
			if e.volume > 0:
				line += "  ·  %d/1000" % e.volume
			_label(Rect2(210, y, 980, 48), line, 21, GOLD)
			continue
		if row.has("decision"):
			var d: Dictionary = row.decision
			_label(Rect2(210, y, 980, 48), "%d s  ·  %s  ·  %s  ·  %s" % [d.tick, _text("STEP") % d.step, _text(d.kind), _text(d.reason)], 20, GOLD)
			continue
		var caption := _step_name([row.action, row.target])
		if row.has("roll"):
			caption += "   %d %s %d" % [row.roll, "<" if row.roll < row.chance else "≥", row.chance]
		if row.get("skip", false):
			caption += "  ·  " + _text("SKIP")
		_label(Rect2(230, y, 540, 48), caption, 22)
		_label(Rect2(780, y, 410, 48), "%d–%d s" % [row.start_s, row.end_s], 24)
	if _first_row > 0:
		_button("ReportPrev", Rect2(100, 568, 220, 96), _text("PREV"), _turn.bind(-PAGE))
	if _first_row + PAGE < rows.size():
		_button("ReportNext", Rect2(340, 568, 220, 96), _text("MORE"), _turn.bind(PAGE))


func _show_route(enabled: bool) -> void:
	_route_open = enabled
	if enabled and _memory_trial:
		log_panel.start_trial(self)
	if sound != null and (_memory_trial or _report.has("outcome")):
		sound.stop_effects()
		sound.theme("M08" if enabled else "M07")
	if not enabled:
		log_panel.cursor.playing = false
		log_panel.playing_view = false


func _draw_route() -> void:
	if _report.has("outcome"):
		log_panel.draw_player(self)
		return
	var route := Route.new()
	route.name = "Playback"
	board.add_child(route)
	route.setup(_report, board.view.rules.move)
	if _memory_trial:
		log_panel.draw_trial(self)
	else:
		_label(Rect2(80, 14, 1120, 80), _text("ROUTE"), 36, GOLD)
	_label(Rect2(70, 464, 560, 72), _text("DASHED"), 23, GOLD)
	_label(Rect2(650, 464, 560, 72), _text("DRY_LINE" if _report.dry else "ACTUAL"), 23, Route.LINE)
	_button("Summary", Rect2(168, 572, 400, 108), _text("REPORT"), _show_route.bind(false))
	_button("Replay", Rect2(712, 572, 400, 108), _text("RESTART"), _show_route.bind(true), GREEN)
