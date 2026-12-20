extends Control

const Plaque = preload("res://ui/plaque.gd")
const Emblems = preload("emblems.gd")
const BODY := preload("res://assets/fonts/body.tres")
const TITLE := preload("res://assets/fonts/alegreya/Alegreya.ttf")
const MODES := ["ART_DAY", "ART_NIGHT", "ART_RAIN"]
const COPPER := Color("efbb73")
const PAPER := Color("edd7b2")
const INK := Color("0c1115")

var costume := Color.WHITE
var weather := 0
var room := TextureRect.new()
var shadow := Polygon2D.new()
var hero := Sprite2D.new()
var lighting := ShaderMaterial.new()
var choices: Array[Button] = []
var _frames := {}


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
	hero.offset = Vector2(0, -hero.texture.get_height() * 0.5)
	room.add_child(hero)
	_caption("Section", "ART_HIDEOUT", BODY, 18, COPPER)
	_caption("Title", "Lockpick Lords", TITLE, 54, PAPER)
	$Status.add_theme_font_override("font", BODY)
	$Status.add_theme_color_override("font_color", PAPER)
	$Status.add_theme_font_size_override("font_size", 22)
	for i in MODES.size():
		var choice := Button.new()
		choice.icon = Emblems.icon(i, 2)
		choice.text = MODES[i]
		choice.pressed.connect(select.bind(i))
		add_child(choice)
		var marker := Polygon2D.new()
		marker.name = "Marker"
		marker.polygon = PackedVector2Array([Vector2(-12, 0), Vector2(0, -12),
			Vector2(12, 0), Vector2(0, 12)])
		marker.color = COPPER
		choice.add_child(marker)
		choices.append(choice)
	$Plan.icon = Emblems.icon(3, 3)
	_style($Plan, true, 34)
	_style($Guide, false, 26)
	_style($Audio, false, 26)
	_style($Recon, false, 28)
	_style($Profile, false, 26)
	_style($Services, true, 28)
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
	button.add_theme_font_override("font", TITLE)
	button.add_theme_font_size_override("font_size", height)
	button.add_theme_constant_override("h_separation", 13)
	button.add_theme_constant_override("outline_size", 4)
	button.add_theme_color_override("font_outline_color", Color("100c0a"))
	var primary := button == $Plan
	var fill := Color("69281f") if primary else Color("15191c")
	if active and not primary:
		fill = Color("59402a")
	if not _frames.has(fill):
		_frames[fill] = _make_frames(fill, active, primary)
	for state: String in _frames[fill]:
		button.add_theme_stylebox_override(state, _frames[fill][state])
		var prefix := "" if state == "normal" else state + "_"
		button.add_theme_color_override("font_" + prefix + "color", Color("ffebbf") if active else PAPER)


func _make_frames(fill: Color, active: bool, primary: bool) -> Dictionary:
	var frames := {}
	for state: String in ["normal", "hover", "pressed"]:
		var color := fill
		if state == "hover":
			color = fill.lightened(0.08)
		elif state == "pressed":
			color = fill.darkened(0.3)
		frames[state] = Plaque.frame(color, active, 4 if primary else 10)
	return frames


func select(mode: int) -> void:
	hero.modulate = costume * [Color.WHITE, Color("b4c3ed"), Color("c2d7d9")][mode]
	weather = mode
	lighting.set_shader_parameter("weather", mode)
	for i in choices.size():
		choices[i].get_node("Marker").visible = i == mode
		_style(choices[i], i == mode, 28)
		choices[i].add_theme_color_override("icon_normal_color", Color.WHITE if i == mode else Color("aca398"))


func _layout() -> void:
	room.size = size
	var area := Rect2(Vector2.ZERO, size)
	var transform := get_viewport().get_final_transform()
	var dp_per_unit := 1.0 if DisplayServer.get_name() == "headless" else transform.get_scale().x
	if OS.get_name() == "Android":
		var safe := Rect2(DisplayServer.get_display_safe_area())
		var clipped := area.intersection(transform.affine_inverse() * safe)
		if clipped.has_area():
			area = clipped
		dp_per_unit /= DisplayServer.screen_get_scale()
	layout_in(area, dp_per_unit)


func layout_in(area: Rect2, dp_per_unit: float) -> void:
	var ratio := minf(size.x / 1280, size.y / 720)
	if ratio <= 0:
		return
	var canvas := Vector2(1280, 720) * ratio
	var offset := (size - canvas) / 2
	lighting.set_shader_parameter("extent", size / canvas)
	var origin := area.position + Vector2(48, 30)
	$Section.position = origin + Vector2(3, 77)
	$Title.position = origin
	$Status.position = origin + Vector2(0, 111)
	var height := maxf(96, ceilf(48 / dp_per_unit))
	var gap := maxf(16, ceilf(8 / dp_per_unit))
	var bottom := area.end.y - height - 36
	var available := area.size.x - 452 - 4 * gap
	var width := minf(180, floorf(available / 4))
	for i in choices.size():
		choices[i].position = Vector2(origin.x + i * (width + gap), bottom)
		choices[i].size = Vector2(width, height)
		choices[i].get_node("Marker").position = Vector2(width / 2, 12)
	$Audio.size = Vector2(width, height)
	$Audio.position = Vector2(area.end.x - 404 - gap - width, bottom)
	$Plan.position = Vector2(area.end.x - 404, bottom)
	$Plan.size = Vector2(356, height)
	$Services.size = $Plan.size
	$Services.position = $Plan.position - Vector2(0, height + gap)
	$Guide.size = Vector2(196, height)
	$Guide.position = Vector2(area.end.x - 244, area.position.y + 24)
	$Recon.size = Vector2(280, height)
	$Recon.position = $Guide.position - Vector2(280 + gap, 0)
	$Profile.size = Vector2(280, height)
	$Profile.position = $Recon.position - Vector2(280 + gap, 0)
	hero.scale = Vector2.ONE * (350.0 / hero.texture.get_height()) * ratio
	hero.position = offset + Vector2(412, 573) * ratio
	shadow.position = hero.position - Vector2(6, 6) * ratio
	shadow.scale = Vector2(6, 7) * ratio
