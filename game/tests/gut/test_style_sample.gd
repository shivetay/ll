extends GutTest

const Room = preload("res://ui/boot/hideout.gd")


func test_font_coverage_and_numbers() -> void:
	for font: Font in [Room.BODY, Room.TITLE]:
		for letter in "ĄĆĘŁŃÓŚŹŻąćęłńóśźż":
			assert_true(font.has_char(letter.unicode_at(0)), letter)
	for digit in "123456789":
		assert_eq(Room.BODY.get_string_size(digit, 0, -1, 24), Room.BODY.get_string_size("0", 0, -1, 24))


func test_preview_changes_light_without_starting_a_visit() -> void:
	var scene := preload("res://ui/boot/boot.tscn").instantiate()
	var room: Room = scene.get_node("Content")
	scene.remove_child(room)
	scene.free()
	add_child_autofree(room)
	for mode in 3:
		room.choices[mode].pressed.emit()
		assert_eq(room.lighting.get_shader_parameter("weather"), mode)
		assert_not_null(room.choices[mode].icon)
		var panel := room.choices[mode].get_theme_stylebox("normal")
		assert_gte(panel.get_margin(SIDE_LEFT), 20.0)
		assert_gte(room.choices[mode].size.y, 96.0)
		assert_lt(room.hero.position.y, room.choices[mode].position.y)
		assert_false(room.choices[mode].get_rect().intersects(room.get_node("Plan").get_rect()))
