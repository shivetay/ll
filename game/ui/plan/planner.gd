extends CanvasLayer

signal closed

const Editor = preload("res://sim/plan/plan_editor.gd")
const View = preload("res://sim/recon/knowledge_view.gd")
const Board = preload("castle_board.gd")
const Art = preload("card_art.gd")
const PAGE := 6
const DARK := Color("242031")
const GOLD := Color("efb94d")
const PAPER := Color("ffe6ac")
const GREEN := Color("235442")
const RED := Color("882e31")

var icons := {}
var board := Board.new()
var editor: Editor
var target: String
var page := 0
var delay := 10
var waiting := false


func setup(view: View) -> void:
	for verb: String in Art.ICONS:
		icons[verb] = Art.texture(verb)
	board.view = view
	editor = Editor.new(view)
	target = view.objects.ledger
	board.size = Vector2(1280, 720)
	add_child(board)


func _ready() -> void:
	get_viewport().size_changed.connect(_resize)
	_resize()
	_refresh()


func _resize() -> void:
	var area := get_viewport().get_visible_rect()
	if OS.get_name() == "Android":
		var safe := Rect2(DisplayServer.get_display_safe_area())
		var visible_area := area.intersection(get_viewport().get_final_transform().affine_inverse() * safe)
		if visible_area.has_area():
			area = visible_area
	var ratio := minf(area.size.x / board.size.x, area.size.y / board.size.y)
	board.scale = Vector2.ONE * ratio
	board.position = area.position + (area.size - board.size * ratio) / 2


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_refresh.call_deferred()
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and visible and is_inside_tree():
		_back()


func _back() -> void:
	if waiting:
		waiting = false
		_refresh()
	else:
		closed.emit()


func _text(key: String) -> String:
	return tr("PLAN_" + key)


func _label(box: Rect2, caption: String, font_size := 21, ink := PAPER) -> void:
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


func _button(id: String, box: Rect2, caption: String, action: Callable,
		fill := DARK, font_size := 21) -> void:
	var button := Button.new()
	button.name = id
	button.text = caption
	if icons.has(id):
		button.icon = icons[id]
		button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.position = box.position
	button.size = box.size
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", font_size)
	var ink := Board.INK if fill == PAPER or fill == GOLD else PAPER
	for state in ["normal", "hover", "pressed"]:
		var style := StyleBoxFlat.new()
		style.bg_color = fill if state == "normal" else fill.lightened(0.17)
		style.set_border_width_all(3)
		style.border_color = GOLD if fill != GOLD else PAPER
		style.shadow_color = Color("100c19")
		style.shadow_offset = Vector2(0, 4)
		style.shadow_size = 1
		button.add_theme_stylebox_override(state, style)
		button.add_theme_color_override("font_" + ("" if state == "normal" else state + "_") + "color", ink)
	button.pressed.connect(_activate.bind(action), CONNECT_DEFERRED)
	board.add_child(button)


func _activate(action: Callable) -> void:
	action.call()
	if visible:
		_refresh()


func _refresh() -> void:
	if not is_inside_tree():
		return
	for node in board.get_children():
		board.remove_child(node)
		node.queue_free()
	board.trial = editor.result.trial
	board.selected = editor.selected
	board.queue_redraw()
	_header()
	_map()
	_timeline()
	_deck()
	if waiting:
		_wait_dialog()


func _header() -> void:
	_button("Back", Rect2(12, 6, 112, 62), _text("BACK"), _back)
	_label(Rect2(130, 6, 270, 62), _text("TITLE"), 24)
	var alt := "south" if editor.entry == "west" else "west"
	_button("Entry", Rect2(406, 6, 210, 62), _text("ENTRY") + " · " + _text(editor.entry),
		editor.choose.bind(alt, editor.start), GREEN, 19)
	var late := editor.start == 961
	_button("Time", Rect2(626, 6, 118, 62), "21:01" if late else "21:00",
		editor.choose.bind(editor.entry, 960 if late else 961), RED if late else DARK, 24)
	_button("Auto", Rect2(754, 6, 182, 62), _text("AUTO"), editor.auto_route, GREEN)
	_button("Clear", Rect2(946, 6, 154, 62), _text("CLEAR"), editor.clear_steps)
	_button("Undo", Rect2(1110, 6, 158, 62), _text("UNDO"), editor.undo)


func _map() -> void:
	for id: String in board.view.points:
		var p := Board.center(board.view.points[id])
		var color := GOLD if id == target else (GREEN if id == editor.entry else DARK)
		var caption := _text(id)
		for i in board.trial.size():
			var step: Dictionary = board.trial[i]
			if step.action == "move" and step.target == id:
				caption = "%d · %s" % [i + 1, caption]
				break
		_button(id, Rect2(p - Vector2(66, 32), Vector2(132, 64)), caption,
			func() -> void: target = id, color, 19)
	for note: Dictionary in board.view.notes.entries(board.view.minute):
		if note.status == "rumour" and note.target == "bell":
			_label(Rect2(36, 100, 320, 58), _text("bell") + " · " + _text("RUMOUR"), 21, GOLD)
		if note.status == "confirmed" and note.target == "desk":
			_label(Rect2(560, 100, 300, 58), _text("seal") + " · " + _text("CONFIRMED"), 21)
	_label(Rect2(890, 312, 370, 54), _text("RETURN") + "   " +
		("D2  21:00" if editor.start == 960 else "D2  21:01"), 22)


func _select(index: int) -> void:
	editor.selected = index
	page = maxi(0, index) / PAGE


func _step_name(step: Array) -> String:
	if step[0] == "move":
		return _text("move") + " · " + _text(step[1])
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
		var issue: Dictionary = editor.result.errors[0]
		status = _text(issue.code)
		fill = RED
		if issue.path.begins_with("/plan/steps/"):
			error = issue.path.split("/")[3].to_int()
			status = _text("STEP") % (error + 1) + " · " + status
	elif editor.result.forecast.warning != "":
		status = _text(editor.result.forecast.warning)
		fill = RED
	else:
		status = _text("OK") + "   %d / 180 s" % editor.result.forecast.end_s
	if error >= 0:
		_button("Error", Rect2(12, 402, 412, 72), status, _select.bind(error), fill, 19)
	else:
		_label(Rect2(12, 402, 412, 72), status, 21, GOLD if fill == GREEN else Color("ff9c84"))
	_button("Start", Rect2(434, 402, 166, 72), _text("FIRST"), _select.bind(-1))
	if editor.selected >= 0:
		_button("Earlier", Rect2(610, 402, 200, 72), _text("EARLIER"), _shift.bind(-1))
		_button("Later", Rect2(820, 402, 200, 72), _text("LATER"), _shift.bind(1))
		_button("Delete", Rect2(1030, 402, 238, 72), _text("DELETE"), _remove, RED)
	else:
		_label(Rect2(610, 402, 650, 72), _text("HINT"), 21)
	if page > 0:
		_button("Prev", Rect2(8, 490, 68, 98), "<", _page.bind(-1))
	if page < last:
		_button("Next", Rect2(1204, 490, 68, 98), ">", _page.bind(1))
	for i in range(page * PAGE, mini(editor.steps.size(), (page + 1) * PAGE)):
		var timing := "—"
		if i < board.trial.size():
			timing = "%d–%d s" % [board.trial[i].start_s, board.trial[i].end_s]
		var color := GOLD if i == editor.selected else (RED if i == error else DARK)
		_button("Step%d" % i, Rect2(86 + (i % PAGE) * 186, 490, 176, 98),
			"%d. %s\n%s" % [i + 1, _step_name(editor.steps[i]), timing], _select.bind(i), color, 18)


func _page(delta: int) -> void:
	page += delta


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
	var where := _text("BEFORE") if editor.selected < 0 else _text("AFTER") % (editor.selected + 1)
	_label(Rect2(4, 620, 232, 84), where, 19, GOLD)
	var cards := [["move", target], ["wait", delay], ["use", "desk"], ["take", "ledger"], ["exit", board.view.exit_id]]
	for i in cards.size():
		var card: Array = cards[i]
		var name_key: String = card[0]
		var action := _ask_wait if name_key == "wait" else _add.bind(card)
		_button(name_key, Rect2(238 + i * 208, 620, 196, 84), _step_name(card), action, PAPER, 18)


func _ask_wait() -> void:
	waiting = true


func _cancel_wait() -> void:
	waiting = false


func _adjust(delta: int) -> void:
	delay = clampi(delay + delta, 1, 179)


func _wait_dialog() -> void:
	var shade := ColorRect.new()
	shade.color = Color("ed111325")
	shade.size = board.size
	board.add_child(shade)
	_label(Rect2(240, 150, 800, 88), _text("wait") + "   %d s" % delay, 38)
	for i in 4:
		var delta: int = [-10, -1, 1, 10][i]
		_button("Adjust%d" % i, Rect2(244 + i * 202, 260, 186, 98), "%+d" % delta, _adjust.bind(delta), PAPER, 30)
	_button("Cancel", Rect2(244, 394, 388, 88), _text("CANCEL"), _cancel_wait)
	_button("Add", Rect2(648, 394, 388, 88), _text("ADD"), _add.bind(["wait", delay]), GREEN)
