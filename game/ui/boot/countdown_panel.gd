extends Control

signal back

const Clock = preload("res://core/offline/countdown.gd")
const Plaque = preload("res://ui/plaque.gd")
const Icons = preload("res://ui/art/icons.gd")
const TITLE := preload("res://assets/fonts/alegreya/Alegreya.ttf")
const BODY := preload("res://assets/fonts/body.tres")
const PAPER := Color("f6e2bb")
const GOLD := Color("efbb73")
var _sheet := Control.new()
var _time: Label
var _fill: ColorRect


## Pasek używa istniejącego pola dotyku w siedzibie i notatniku.
static func bar(button: Button, left: int, total: int) -> void:
	var line := button.get_node_or_null("Progress") as ColorRect
	if line == null:
		line = ColorRect.new()
		line.name = "Progress"
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		line.color = GOLD
		button.add_child(line)
	line.position = Vector2(26, button.size.y - 25)
	line.size = Vector2((button.size.x - 52) * (total - left) / total, 5)
	button.text = button.tr("TIMER_BAR") % Clock.label(left)
	button.accessibility_name = button.text


func _label(key: String, y: int, height: int, font: Font, points: int, color: Color) -> Label:
	var label := Label.new()
	label.text = key
	label.position = Vector2(580, y)
	label.size = Vector2(600, height)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", points)
	label.add_theme_color_override("font_color", color)
	_sheet.add_child(label)
	return label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var room := TextureRect.new()
	room.texture = preload("res://assets/art/sample/hideout.png")
	room.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	room.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	room.modulate = Color("908478")
	add_child(room)
	room.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_sheet)
	_sheet.size = Vector2(1280, 720)
	var panel := Panel.new()
	panel.position = Vector2(556, 56)
	panel.size = Vector2(648, 608)
	panel.add_theme_stylebox_override("panel", Plaque.frame(Color("111a20"), true))
	_sheet.add_child(panel)
	var glass := TextureRect.new()
	glass.texture = Icons.new(true).get_icon("A01")
	glass.position = Vector2(848, 96)
	_sheet.add_child(glass)
	_label("TIMER_TITLE", 166, 68, TITLE, 48, GOLD)
	_time = _label("", 220, 142, TITLE, 106, PAPER)
	var track := ColorRect.new()
	track.color = Color("474038")
	track.position = Vector2(622, 374)
	track.size = Vector2(516, 10)
	_sheet.add_child(track)
	_fill = ColorRect.new()
	_fill.color = GOLD
	track.add_child(_fill)
	_label("TIMER_HINT", 402, 88, BODY, 23, PAPER)
	var button := Button.new()
	button.name = "Return"
	button.position = Vector2(622, 514)
	button.size = Vector2(516, 104)
	button.text = "REC_TITLE"
	button.add_theme_font_override("font", TITLE)
	button.add_theme_font_size_override("font_size", 32)
	button.add_theme_stylebox_override("normal", Plaque.frame(Color("193e38"), true))
	button.pressed.connect(back.emit, CONNECT_DEFERRED)
	_sheet.add_child(button)
	resized.connect(_layout)
	_layout()


func _layout() -> void:
	var area := Rect2(Vector2.ZERO, size)
	if OS.get_name() == "Android":
		var safe := get_viewport().get_final_transform().affine_inverse() * Rect2(DisplayServer.get_display_safe_area())
		if area.intersects(safe):
			area = area.intersection(safe)
	_sheet.scale = Vector2.ONE * minf(area.size.x / 1280, area.size.y / 720)
	_sheet.position = area.position + (area.size - _sheet.size * _sheet.scale) / 2


func display(left: int, total: int) -> void:
	_time.text = Clock.label(left)
	_fill.size = Vector2(516.0 * (total - left) / total, 10)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_visible_in_tree():
		back.emit.call_deferred()
