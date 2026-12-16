extends Control

const BODY := preload("res://assets/fonts/body.tres")
const TITLE := preload("res://assets/fonts/alegreya/Alegreya.ttf")
const MODES := ["ART_DAY", "ART_NIGHT", "ART_RAIN"]
const COPPER := Color("efbb73")
const PAPER := Color("edd7b2")
const INK := Color("0c1115")

var weather := 0
var room := TextureRect.new()
var shadow := Polygon2D.new()
var hero := Sprite2D.new()
var lighting := ShaderMaterial.new()
var choices: Array[Button] = []
var _time := 0.0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	lighting.shader = preload("room.gdshader")
	room.material = lighting
	room.texture = preload("res://assets/art/sample/hideout.png")
	room.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	room.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(room)
	move_child(room, 0)
	shadow.polygon = PackedVector2Array([Vector2(-13, 0), Vector2(-9, -1), Vector2(9, -1),
		Vector2(13, 0), Vector2(9, 1), Vector2(-9, 1)])
	shadow.color = Color("060709b8")
	room.add_child(shadow)
	hero.texture = preload("res://assets/art/sample/hero.png")
	hero.hframes = 8
	hero.vframes = 4
	hero.offset = Vector2(0, -23)
	room.add_child(hero)
	_caption("Section", "ART_HIDEOUT", BODY, 18, COPPER)
	_caption("Title", "Lockpick Lords", TITLE, 54, PAPER)
	$Status.add_theme_font_override("font", BODY)
	$Status.add_theme_color_override("font_color", PAPER)
	$Status.add_theme_font_size_override("font_size", 22)
	for i in MODES.size():
		var choice := Button.new()
		choice.text = MODES[i]
		choice.pressed.connect(select.bind(i))
		add_child(choice)
		choices.append(choice)
	_style($Plan, true, 32)
	select(0)
	resized.connect(_layout)
	_layout()


func _caption(id: String, key: String, font: Font, height: int, color: Color) -> void:
	var label := Label.new()
	label.name = id
	label.text = key
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", height)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", INK)
	label.add_theme_constant_override("outline_size", 6)
	add_child(label)


func _style(button: Button, active: bool, height: int) -> void:
	button.add_theme_font_override("font", BODY)
	button.add_theme_font_size_override("font_size", height)
	for state: String in ["normal", "hover", "pressed"]:
		var panel := StyleBoxFlat.new()
		panel.bg_color = COPPER if active else Color("161e23")
		if state != "normal":
			panel.bg_color = panel.bg_color.lightened(0.15)
		panel.set_border_width_all(2)
		panel.border_color = PAPER if active else Color("b07c4a")
		panel.border_width_bottom = 6
		panel.set_corner_radius_all(4)
		button.add_theme_stylebox_override(state, panel)
		var prefix := "" if state == "normal" else state + "_"
		button.add_theme_color_override("font_" + prefix + "color", INK if active else PAPER)


func select(mode: int) -> void:
	hero.modulate = [Color.WHITE, Color("b4c3ed"), Color("c2d7d9")][mode]
	weather = mode
	lighting.set_shader_parameter("weather", mode)
	for i in choices.size():
		_style(choices[i], i == mode, 25)
		choices[i].text = ("◆  " if i == mode else "") + tr(MODES[i])


func _layout() -> void:
	room.size = Vector2(1280, 720) * minf(size.x / 1280, size.y / 720)
	room.position = (size - room.size) / 2
	var area := Rect2(room.position, room.size)
	if OS.get_name() == "Android":
		var safe := Rect2(DisplayServer.get_display_safe_area())
		var clipped := area.intersection(get_viewport().get_final_transform().affine_inverse() * safe)
		if clipped.has_area():
			area = clipped
	var origin := area.position + Vector2(48, 30)
	$Section.position = origin
	$Title.position = origin + Vector2(0, 19)
	$Status.position = origin + Vector2(0, 111)
	var bottom := area.end.y - 132
	for i in choices.size():
		choices[i].position = Vector2(origin.x + i * 178, bottom)
		choices[i].size = Vector2(162, 96)
	$Plan.position = Vector2(area.end.x - 404, bottom)
	$Plan.size = Vector2(356, 96)


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_time = fmod(_time + delta, 8.0)
	var ratio := room.size.y / 720.0
	hero.scale = Vector2.ONE * 4 * ratio
	hero.flip_h = _time >= 4
	hero.position = Vector2(170 + pingpong(_time, 4) * 70, 574) * ratio
	shadow.position = hero.position
	shadow.scale = hero.scale
	hero.frame = int(_time * 8) % 8
