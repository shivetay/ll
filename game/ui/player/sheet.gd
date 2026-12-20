extends ColorRect

const Frame = preload("res://ui/plaque.gd")
const TITLE := preload("res://assets/fonts/alegreya/Alegreya.ttf")
const BODY := preload("res://assets/fonts/body.tres")
const GOLD := Color("efbb73")
const PAPER := Color("f5e6ca")
const MUTED := Color("bac8c5")
const RED := Color("762f22")
const TEAL := Color("254941")
const INK := Color("19242a")
const TINT := [Color.WHITE, Color("a6e5cb"), Color("ffa49b")]
var sheet := Control.new()
var frames := {}


func mount() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	color = Color("090e12")
	var room := TextureRect.new()
	room.texture = preload("res://assets/art/sample/hideout.png")
	room.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	room.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	room.modulate = Color("68696b")
	room.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(room)
	sheet.size = Vector2(1280,720)
	add_child(sheet)
	resized.connect(_layout)
	_layout()


func _layout() -> void:
	var area := Rect2(Vector2.ZERO, size)
	if OS.get_name() == "Android":
		var safe := get_viewport().get_final_transform().affine_inverse() * Rect2(DisplayServer.get_display_safe_area())
		if safe.intersects(area):
			area = area.intersection(safe)
	var ratio := minf(area.size.x / sheet.size.x, area.size.y / sheet.size.y)
	sheet.scale = Vector2.ONE * ratio
	sheet.position = area.get_center() - sheet.size * ratio / 2


func frame(fill: Color) -> StyleBox:
	if not frames.has(fill):
		frames[fill] = Frame.frame(fill, fill in [RED, TEAL], 4)
	return frames[fill]


func panel(box: Rect2, fill: Color) -> void:
	var bg := Panel.new()
	bg.position = box.position
	bg.size = box.size
	bg.add_theme_stylebox_override("panel", frame(fill))
	sheet.add_child(bg)


func label(box: Rect2, value: String, points := 25, ink := PAPER, heading := false) -> Label:
	var line := Label.new()
	line.position = box.position
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.add_theme_font_override("font", TITLE if heading else BODY)
	line.add_theme_font_size_override("font_size", points)
	line.add_theme_color_override("font_color", ink)
	line.text = value
	line.size = box.size
	line.mouse_filter = MOUSE_FILTER_IGNORE
	sheet.add_child(line)
	return line


func button(id: String, box: Rect2, text: String, action: Callable, fill := INK, points := 25) -> Button:
	var btn := Button.new()
	btn.name = id
	btn.position = box.position
	btn.size = box.size
	btn.text = text
	btn.accessibility_name = text
	btn.add_theme_font_override("font", TITLE)
	btn.add_theme_font_size_override("font_size", points)
	for state in ["normal","hover","pressed","disabled"]:
		var shade := fill
		if state == "hover":
			shade = fill.lightened(0.08)
		if state == "pressed":
			shade = fill.darkened(0.25)
		if state == "disabled":
			shade = Color("12191c")
		btn.add_theme_stylebox_override(state, frame(shade))
		btn.add_theme_color_override("font_" + ("" if state == "normal" else state + "_") + "color",
			MUTED if state == "disabled" else PAPER)
	btn.pressed.connect(action)
	sheet.add_child(btn)
	return btn


func portrait(look: int) -> void:
	var image := TextureRect.new()
	image.texture = preload("res://assets/art/sample/hero.png")
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.position = Vector2(48,126)
	image.size = Vector2(316,306)
	image.modulate = TINT[look]
	sheet.add_child(image)
