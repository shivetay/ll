extends GutTest

const Room = preload("res://ui/boot/hideout.gd")
var room: Room


func before_each() -> void:
	var scene := preload("res://ui/boot/boot.tscn").instantiate()
	room = scene.get_node("Content")
	scene.remove_child(room)
	scene.free()
	add_child_autofree(room)


func test_phone_touch_targets_after_scaling() -> void:
	for width in [568.0, 640.0]:
		var dp: float = width / 1280.0
		var safe := Rect2(32, 0, 1216, 720)
		room.layout_in(safe, dp)
		var previous := -100.0
		for button: Button in room.choices + [room.get_node("Audio"), room.get_node("Plan")]:
			var box := button.get_rect()
			assert_true(safe.encloses(box))
			assert_gte(minf(box.size.x, box.size.y) * dp, 48.0)
			assert_gte((box.position.x - previous) * dp, 8.0)
			previous = box.end.x


func test_wide_room_preserves_central_composition() -> void:
	room.set_anchors_preset(Control.PRESET_TOP_LEFT)
	room.size = Vector2(1280, 720)
	var center := room.hero.global_position
	room.size = Vector2(1680, 720)
	assert_eq(room.room.get_rect(), Rect2(0, 0, 1680, 720))
	assert_eq(room.lighting.get_shader_parameter("extent"), Vector2(1.3125, 1))
	assert_eq(room.hero.global_position, center + Vector2(200, 0))


func test_switch_reuses_all_frames() -> void:
	for state in ["normal", "hover", "pressed"]:
		var active := room.choices[0].get_theme_stylebox(state)
		var idle := room.choices[1].get_theme_stylebox(state)
		room.select(1)
		assert_same(room.choices[1].get_theme_stylebox(state), active)
		assert_same(room.choices[0].get_theme_stylebox(state), idle)
		room.select(0)


func test_only_selected_choice_has_a_visible_marker() -> void:
	for mode in [2, 1, 0]:
		room.choices[mode].pressed.emit()
		for i in room.choices.size():
			var marker: Polygon2D = room.choices[i].get_node_or_null("Marker")
			assert_eq(marker != null and marker.visible, i == mode)
