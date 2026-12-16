extends GutTest

const Grid = preload("res://sim/map/grid_path.gd")


func test_detour_and_row_major_tie() -> void:
	var start := Vector2i(0, 1)
	var end := Vector2i(2, 1)
	var rows := ["...", ".#.", "..."]
	var expected := [start, Vector2i.ZERO, Vector2i.RIGHT, Vector2i(2, 0), end]
	assert_eq_deep(Grid.find(rows, start, end, 10), expected)
	assert_eq_deep(Grid.find(rows, start, start, 10), [start])
	assert_eq_deep(Grid.find(rows, start, end, 10, {Vector2i.RIGHT: "tile"}),
		[start, Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2), end])


func test_no_diagonals_unknown_cells_or_closed_edges() -> void:
	var a := Vector2i.ZERO
	var b := Vector2i.RIGHT
	assert_eq(Grid.find([".#", "#."], a, Vector2i.ONE, 10), [])
	assert_eq(Grid.find([".?"], a, b, 10), [])
	assert_eq(Grid.find([".."], a, b, 10, {}, [b, a]), [])
	assert_eq(Grid.find([".."], b, a, 10, {}, [b, a]), [])
	assert_eq(Grid.find([".."], a, Vector2i.LEFT, 10), [])


func test_json_coordinates_close_an_edge_even_on_a_grid_with_a_detour() -> void:
	var path := Grid.find(["..", ".."], Vector2i.ZERO, Vector2i.RIGHT, 10, {}, [[0, 0], [1, 0]])
	assert_eq_deep(path, [Vector2i.ZERO, Vector2i.DOWN, Vector2i.ONE, Vector2i.RIGHT])
