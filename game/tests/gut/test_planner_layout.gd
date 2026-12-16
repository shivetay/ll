extends GutTest

const Screen = preload("res://ui/plan/planner.gd")
const Importer = preload("res://sim/input/scenario_import.gd")


func test_phone_buttons_have_48_dp_targets_and_8_dp_gaps() -> void:
	var importer := Importer.new()
	assert_eq(importer.import_file("res://data/castles/m0.json"), [])
	var screen := Screen.new()
	screen.setup(importer.knowledge_view())
	add_child_autofree(screen)
	await get_tree().process_frame
	for area in [Vector2(640, 360), Vector2(840, 360), Vector2(568, 320)]:
		screen.layout_in(Rect2(Vector2.ZERO, area), 1.0)
		_check_buttons(screen, screen.board.scale.x)
	screen.editor.choose("west", 961)
	screen.editor.insert_step(["use", "desk"])
	screen._refresh()
	_check_buttons(screen, screen.board.scale.x)
	screen._ask_wait()
	screen._refresh()
	_check_buttons(screen, screen.board.scale.x)


func _check_buttons(screen: Screen, dp_per_unit: float) -> void:
	var seen: Array[Rect2] = []
	for child in screen.board.get_children():
		if child.name == &"Shade":
			seen.clear()
		if child is Button:
			var box: Rect2 = child.get_rect()
			assert_true(Rect2(Vector2.ZERO, screen.board.size).encloses(box), child.name)
			assert_gte(minf(box.size.x, box.size.y) * dp_per_unit, 48.0, child.name)
			for other in seen:
				assert_false(box.grow(8.0 / dp_per_unit).intersects(other), child.name)
			seen.append(box)
	assert_false(seen.is_empty())


func test_wide_map_extends_masonry_without_moving_targets() -> void:
	var importer := Importer.new()
	assert_eq(importer.import_file("res://data/castles/m0.json"), [])
	var screen := Screen.new()
	screen.setup(importer.knowledge_view())
	add_child_autofree(screen)
	screen.layout_in(Rect2(0, 0, 1680, 720), 1.0)
	assert_eq(screen.board.side_width, 200.0)
	assert_eq(screen.board.position, Vector2(200, 0))
	screen.layout_in(Rect2(0, 0, 1280, 720), 1.0)
	assert_eq(screen.board.side_width, 0.0)
