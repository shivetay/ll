extends ColorRect

signal closed
const Plaque = preload("res://ui/plaque.gd")
const FONT := preload("res://assets/fonts/alegreya/Alegreya.ttf")
const GOLD := Color("efbb73")
const VisitAudio = preload("visit_audio.gd")
var sound: VisitAudio
var sheet := Panel.new()
var _error: Label
var _discard := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	color = Color("050908c9")
	add_child(sheet)
	sheet.size = Vector2(940, 620)
	sheet.add_theme_stylebox_override("panel", Plaque.frame(Color("111a20"), true))
	_label(Rect2(40, 24, 860, 86), "SOUND_TITLE", 50)
	_level("music", 124)
	_level("effects", 244)
	var keys := ["mute", "text", "vibe"]
	for i in keys.size():
		var key: String = keys[i]
		var button := _button(key, Rect2(48 + 288*i, 368, 268, 110))
		button.toggle_mode = true
		button.button_pressed = sound.options[key]
		button.toggled.connect(_toggle.bind(key, button))
		_toggle(button.button_pressed, key, button)
	_error = _label(Rect2(40, 492, 490, 88), "", 23)
	_button("done", Rect2(552, 490, 340, 110)).pressed.connect(_close)
	resized.connect(_layout)
	_layout()


func _layout() -> void:
	var area := Rect2(Vector2.ZERO, size)
	if OS.get_name() == "Android":
		var safe := get_viewport().get_final_transform().affine_inverse() * Rect2(DisplayServer.get_display_safe_area())
		if area.intersects(safe):
			area = area.intersection(safe)
	var fit := minf(1, minf(area.size.x / sheet.size.x, area.size.y / sheet.size.y))
	sheet.scale = Vector2.ONE * fit
	sheet.position = area.get_center() - sheet.size * fit / 2


func _label(box: Rect2, key: String, points: int) -> Label:
	var label := Label.new()
	label.position = box.position
	label.size = box.size
	label.text = key
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", FONT)
	label.add_theme_font_size_override("font_size", points)
	label.add_theme_color_override("font_color", GOLD)
	sheet.add_child(label)
	return label


func _button(key: String, box: Rect2) -> Button:
	var button := Button.new()
	button.name = key
	button.text = "SOUND_" + key.to_upper()
	button.position = box.position
	button.size = box.size
	button.add_theme_font_override("font", FONT)
	button.add_theme_font_size_override("font_size", 28)
	for state: String in ["normal", "pressed", "hover", "hover_pressed"]:
		var active := key == "done" or state.contains("pressed")
		button.add_theme_stylebox_override(state, Plaque.frame(Color("294b42" if active else "1c252a"), active))
	sheet.add_child(button)
	return button


func _level(key: String, y: int) -> void:
	var title := "SOUND_" + key.to_upper()
	_label(Rect2(40, y, 184, 96), title, 32)
	var percent := _label(Rect2(758, y, 140, 96), "%d%%" % sound.options[key], 30)
	var slider := HSlider.new()
	slider.name = key
	slider.accessibility_name = tr(title)
	slider.position = Vector2(238, y - 7)
	slider.size = Vector2(506, 110)
	slider.value = sound.options[key]
	slider.value_changed.connect(func(value: float) -> void:
		sound.options[key] = int(value)
		percent.text = "%d%%" % value
		sound.apply_levels()
	)
	slider.drag_ended.connect(func(changed: bool) -> void:
		if changed and key == "effects":
			sound.play("S01")
	)
	sheet.add_child(slider)


func _toggle(active: bool, key: String, button: Button) -> void:
	sound.options[key] = active
	sound.apply_levels()
	button.text = ("[+]  " if active else "[–]  ") + tr("SOUND_" + key.to_upper())


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_node_ready():
		_close()


func _close() -> void:
	if _discard:
		sound.discard_changes()
	elif sound.save() != OK:
		_discard = true
		_error.text = "SOUND_ERROR"
		sheet.get_node("done").text = "SOUND_LEAVE"
		return
	closed.emit()
	queue_free()
