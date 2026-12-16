extends Control

## Tylko wzornik. Nie odczytuje ani nie zmienia sesji gracza.
signal closed

const Actor = preload("res://ui/castle/actor.gd")
const Motion = preload("res://ui/castle/motion.gd")
const Icons = preload("icons.gd")
const Card = preload("action_card.gd")
const Plaque = preload("res://ui/plaque.gd")
const TITLE := preload("res://assets/fonts/alegreya/Alegreya.ttf")
const PAGES := ["BAG", "CHECK", "RUN", "LOSS", "STATES", "ACTIONS", "TOOLS", "SIGNS", "MOTION", "CASTLE"]
const COPPER := Color("efbb73")
const PAPER := Color("edd7b2")
const MUTED := Color("a6c2b9")
const ALERT := Color("ffa18a")

var page := 0
var _actors: Array[Actor] = []
var _elapsed := 0.0
var icons := Icons.new(true)
var sheet := Control.new()
var _body := Control.new()
var _back := Button.new()
var _prev := Button.new()
var _next := Button.new()


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	theme = Theme.new()
	theme.default_font = preload("res://assets/fonts/body.tres")
	var background := TextureRect.new()
	background.texture = preload("res://assets/art/sample/hideout.png")
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.modulate = Color("534945")
	add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(sheet)
	sheet.size = Vector2(1280, 720)
	sheet.add_child(_body)
	_body.size = sheet.size
	_nav(_back, "Back", "ART_CLOSE", closed.emit)
	_nav(_prev, "Previous", "ART_PREV", _turn.bind(-1))
	_nav(_next, "Next", "ART_NEXT", _turn.bind(1))
	resized.connect(_resize)
	_resize()
	_show_page()


func _nav(button: Button, id: String, key: String, action: Callable) -> void:
	button.name = id
	button.text = key
	button.add_theme_font_override("font", TITLE)
	button.add_theme_font_size_override("font_size", 28)
	for state in ["normal", "hover", "pressed"]:
		var fill := Color("161e23") if button != _next else Color("69281f")
		var color := fill if state == "normal" else fill.lightened(0.13)
		button.add_theme_stylebox_override(state, Plaque.frame(color, button == _next, 6))
		button.add_theme_color_override("font_" + ("" if state == "normal" else state + "_") + "color", PAPER)
	button.pressed.connect(action)
	sheet.add_child(button)


func _resize() -> void:
	var area := Rect2(Vector2.ZERO, size)
	var transform := get_viewport().get_final_transform()
	var dp := 1.0 if DisplayServer.get_name() == "headless" else transform.get_scale().x
	if OS.get_name() == "Android":
		var safe := area.intersection(transform.affine_inverse() * Rect2(DisplayServer.get_display_safe_area()))
		if safe.has_area():
			area = safe
		dp /= DisplayServer.screen_get_scale()
	layout_in(area, dp)


func layout_in(area: Rect2, dp: float) -> void:
	var ratio := minf(area.size.x / sheet.size.x, area.size.y / sheet.size.y)
	if ratio <= 0:
		return
	sheet.scale = Vector2.ONE * ratio
	sheet.position = area.get_center() - sheet.size * ratio / 2
	var height := maxf(96, ceilf(48 / (ratio * dp)))
	var gap := maxf(24, ceilf(8 / (ratio * dp)))
	_back.size = Vector2(210, height)
	_prev.size = _back.size
	_next.size = _back.size
	_back.position = Vector2(48, 706 - height)
	_next.position = Vector2(1022, 706 - height)
	_prev.position = _next.position - Vector2(210 + gap, 0)


func _notification(what: int) -> void:
	if not is_node_ready() or not is_visible_in_tree():
		return
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		closed.emit()
	elif what == NOTIFICATION_TRANSLATION_CHANGED:
		_show_page.call_deferred()


func _turn(direction: int) -> void:
	page = posmod(page + direction, PAGES.size())
	_show_page()


func _show_page() -> void:
	_actors.clear()
	_elapsed = 0.0
	set_process(PAGES[page] == "MOTION")
	for child in _body.get_children():
		_body.remove_child(child)
		child.queue_free()
	_label(Rect2(48, 12, 1184, 30), tr("ART_PREVIEW"), 18, COPPER)
	_label(Rect2(48, 40, 1184, 68), tr("ART_" + PAGES[page]), 44, PAPER, true)
	_panel(Rect2(48, 112, 1184, 450), Color("10181bf2"))
	_label(Rect2(295, 602, 420, 96), "◆   %02d   /   %02d" % [page + 1, PAGES.size()], 24, COPPER)
	match PAGES[page]:
		"BAG": _bag()
		"CHECK": _check()
		"RUN": _clock()
		"LOSS": _loss()
		"STATES": _states()
		"ACTIONS": _catalog("A", 1, 14)
		"TOOLS": _catalog("U", 1, 12)
		"SIGNS": _catalog("U", 13, 12)
		"MOTION": _motion()
		"CASTLE": _castle()


func _panel(box: Rect2, fill: Color, rim := Color("92643d")) -> void:
	var node := Panel.new()
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.set_border_width_all(2)
	style.border_color = rim
	style.set_corner_radius_all(8)
	node.add_theme_stylebox_override("panel", style)
	node.position = box.position
	node.size = box.size
	_body.add_child(node)


func _label(box: Rect2, caption: String, height: int, color := PAPER, serif := false) -> void:
	var label := Label.new()
	label.text = caption
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if serif:
		label.add_theme_font_override("font", TITLE)
	label.add_theme_font_size_override("font_size", height)
	label.add_theme_color_override("font_color", color)
	label.position = box.position
	label.size = box.size
	_body.add_child(label)


func _image(box: Rect2, image: Texture2D) -> void:
	var node := TextureRect.new()
	node.texture = image
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	node.position = box.position
	node.size = box.size
	_body.add_child(node)


func _row(y: int, id: String, title: String, detail: String, ink := MUTED, x := 100) -> void:
	_panel(Rect2(x, y, 1180 - x, 94), Color("1d272b"), Color("405056"))
	_image(Rect2(x + 24, y + 15, 64, 64), icons.get_icon(id))
	_label(Rect2(x + 98, y, 340, 94), title, 26)
	_label(Rect2(x + 444, y, 730 - x, 94), detail, 21, ink)


func _bag() -> void:
	_image(Rect2(90, 138, 295, 392), preload("res://assets/art/sample/hero.png"))
	_image(Rect2(426, 150, 64, 64), icons.get_icon("U04"))
	_label(Rect2(492, 150, 270, 64), tr("ART_COINS"), 30, COPPER, true)
	_label(Rect2(765, 150, 400, 64), tr("ART_BAG_INFO") + "   3 / 8 kg", 24)
	_row(260, "A09", tr("ART_ROPE"), tr("ART_KIT_RESERVED"), COPPER, 400)
	_row(384, "A08", tr("ART_LOCK"), tr("ART_AVAILABLE"), MUTED, 400)


func _check() -> void:
	_label(Rect2(90, 133, 1100, 58), tr("ART_CHECK_INFO"), 32, ALERT, true)
	_row(204, "U18", tr("ART_ENTRY"), tr("ART_READY"))
	_row(316, "U15", tr("ART_STEP") % 3, tr("ART_MISSING"), ALERT)
	_row(428, "U18", tr("ART_RETURN"), tr("ART_READY"))


func _clock() -> void:
	_image(Rect2(592, 149, 96, 96), icons.get_icon("A01"))
	_label(Rect2(90, 245, 1100, 56), tr("ART_LEFT"), 26, MUTED)
	_label(Rect2(90, 288, 1100, 136), "01:08", 92)
	_panel(Rect2(240, 460, 800, 18), Color("263239"))
	_panel(Rect2(240, 460, 196, 18), COPPER)


func _loss() -> void:
	_image(Rect2(592, 148, 96, 96), icons.get_icon("U15"))
	_label(Rect2(90, 255, 1100, 54), tr("ART_CAUSE"), 24, ALERT)
	_label(Rect2(90, 318, 1100, 75), tr("ART_LOSS_INFO"), 38, PAPER, true)
	_label(Rect2(90, 420, 1100, 64), tr("ART_REVIEW"), 24, MUTED)


func _states() -> void:
	for i in Card.KEYS.size():
		var origin := Vector2(76 + i % 4 * 286, 144 + i / 4 * 202)
		var card := Card.new()
		card.position = origin
		card.size = Vector2(270, 112)
		card.add_theme_font_size_override("font_size", 18)
		card.present(tr("ART_A13"), icons.get_icon("A13"), i, "ART_FULL")
		card.focus_mode = Control.FOCUS_NONE
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_body.add_child(card)
		_label(Rect2(origin + Vector2(0, 116), Vector2(270, 52)), tr(Card.KEYS[i]), 22, COPPER)


func _catalog(prefix: String, first: int, count: int) -> void:
	var height := 104 if count > 12 else 138
	for i in count:
		var id := "%s%02d" % [prefix, first + i]
		var x := 70 + (i % 4) * 286
		var y := 130 + (i / 4) * height
		_panel(Rect2(x, y, 280, height - 8), Color("1b2529"), Color("405056"))
		_image(Rect2(x + 10, y + (height - 72) / 2, 64, 64), icons.get_icon(id))
		_label(Rect2(x + 80, y + height / 2 - 38, 190, 26), id, 18, COPPER)
		_label(Rect2(x + 74, y + height / 2 - 12, 202, 44), tr("ART_" + id), 16)


func _motion() -> void:
	for i in Motion.CLIPS.size():
		var origin := Vector2(70 + i % 4 * 286, 130 + i / 4 * 138)
		_panel(Rect2(origin, Vector2(280, 130)), Color("222c30"), Color("405056"))
		var actor := Actor.new()
		actor.position = origin + Vector2(56, 114)
		actor.scale = Vector2.ONE
		_body.add_child(actor)
		_actors.append(actor)
		_label(Rect2(origin + Vector2(94, 24), Vector2(176, 82)), tr("ART_" + Motion.CLIPS[i]), 21)


func _process(delta: float) -> void:
	_elapsed = fmod(_elapsed + delta, 8.0)
	for i in _actors.size():
		var actor: Actor = _actors[i]
		var count: int = Motion.COUNT[i]
		var phase := floori(_elapsed * Motion.FPS[i]) % count
		actor.frame = Motion.frame(i, floori(_elapsed / 2), phase)


func _castle() -> void:
	for i in 32:
		var origin := Vector2(80 + i % 8 * 141, 130 + i / 8 * 106)
		var tile := AtlasTexture.new()
		tile.atlas = preload("res://assets/art/m1/f12.png")
		tile.region = Rect2(i % 8 * 16, i / 8 * 16, 16, 16)
		_panel(Rect2(origin, Vector2(132, 98)), Color("222c30"), Color("405056"))
		_image(Rect2(origin + Vector2(34, 4), Vector2(64, 64)), tile)
		_label(Rect2(origin + Vector2(0, 70), Vector2(132, 24)), "%02d" % i, 16, COPPER)
