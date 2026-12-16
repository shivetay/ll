extends Node2D

const View = preload("res://sim/recon/knowledge_view.gd")
const F12 := preload("res://assets/art/m1/f12.png")
const LIGHT := [Color.WHITE, Color("8997c9"), Color("a6cdd6")]
const DIRS := [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]

var floor_layer := TileMapLayer.new()
var walls := TileMapLayer.new()
var details := TileMapLayer.new()
var fog := TileMapLayer.new()


static func center(cell: Array) -> Vector2:
	return Vector2(130 + cell[0] * 170, 136 if cell[1] == 0 else 104 + cell[1] * 112)


static func mask(cells: Dictionary, point: Vector2i) -> int:
	var result := 0
	for i in 4:
		if cells.has(point + DIRS[i]):
			result |= 1 << i
	return result


func setup(view: View) -> void:
	var tiles := TileSet.new()
	tiles.tile_size = Vector2i(16, 16)
	var source := TileSetAtlasSource.new()
	source.texture = F12
	source.texture_region_size = tiles.tile_size
	for i in 32:
		source.create_tile(Vector2i(i % 8, i / 8))
	tiles.add_source(source, 0)
	position = Vector2(45, 48)
	scale = Vector2(17.0 / 16.0, 1)
	for layer: TileMapLayer in [floor_layer, walls, details, fog]:
		layer.tile_set = tiles
		add_child(layer)
	var masonry := {}
	for y in range(4, view.rows.size() * 7):
		for x in range(view.rows[y / 7].length() * 10):
			var p := Vector2i(x, y)
			var cell := Vector2i(x / 10, y / 7)
			var value: String = view.rows[cell.y][cell.x]
			if value == "?":
				_put(fog, p, 31)
			elif value == ".":
				_put(floor_layer, p, posmod(x * 13 + y * 7 + x * y, 4))
				if y % 7 == 0 or y == 4:
					_put(details, p, 27)
			else:
				masonry[p] = true
	for p: Vector2i in masonry:
		_put(walls, p, 4 + mask(masonry, p))
	for id: String in Array(view.entries) + [view.exit_id]:
		if view.points.has(id):
			var cell: Array = view.points[id]
			var port := Vector2i(cell[0] * 10 + 5, cell[1] * 7 + 3)
			_put(details, port, 26 if id == view.exit_id else 24)


func set_weather(mode: int) -> void:
	floor_layer.modulate = LIGHT[mode]
	walls.modulate = LIGHT[mode].darkened(0.42)


func _put(layer: TileMapLayer, point: Vector2i, id: int) -> void:
	layer.set_cell(point, 0, Vector2i(id % 8, id / 8))
