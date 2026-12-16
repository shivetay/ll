extends GutTest

const Importer = preload("res://sim/input/scenario_import.gd")
const Layers = preload("res://ui/castle/stone_layers.gd")


func test_all_wall_masks_and_atlas_cells() -> void:
	var atlas := Layers.F12.get_image()
	assert_eq(atlas.get_size(), Vector2i(128, 64))
	for i in 32:
		var tile := atlas.get_region(Rect2i(i % 8 * 16, i / 8 * 16, 16, 16))
		assert_true(tile.get_used_rect().has_area())
	for bits in 16:
		var neighbours := {}
		for i in 4:
			if bits & (1 << i):
				neighbours[Layers.DIRS[i]] = true
		assert_eq(Layers.mask(neighbours, Vector2i.ZERO), bits)


func test_fog_excludes_floor_wall_and_props() -> void:
	var importer := Importer.new()
	assert_eq(importer.import_file("res://data/castles/m0.json"), [])
	var layers := Layers.new()
	layers.setup(importer.knowledge_view())
	add_child_autofree(layers)
	assert_eq(layers.get_child_count(), 4)
	assert_false(layers.fog.get_used_cells().is_empty())
	for p in layers.fog.get_used_cells():
		for other: TileMapLayer in [layers.floor_layer, layers.details, layers.walls]:
			assert_eq(other.get_cell_source_id(p), -1)
