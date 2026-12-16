extends GutTest

const Icons = preload("res://ui/art/icons.gd")


func test_only_m1_cells_are_available_and_distinct() -> void:
	var icons := Icons.new()
	var seen := {}
	for prefix in ["A", "U"]:
		for n in range(1, 15 if prefix == "A" else 25):
			var id := "%s%02d" % [prefix, n]
			var icon := icons.get_icon(id)
			assert_same(icon, icons.get_icon(id))
			assert_eq(icon.get_size(), Vector2(32, 32))
			var pixels := icon.get_image()
			assert_true(pixels.get_used_rect().has_area(), id)
			var key := pixels.get_data().hex_encode()
			assert_false(seen.has(key), id)
			seen[key] = id
			for lang in ["pl", "en"]:
				assert_ne(TranslationServer.get_translation_object(lang).get_message("ART_" + id), &"")
	assert_eq(seen.size(), 38)
	assert_eq(icons.get_icon("U01").region.position, Vector2(0, 160))
	for id in ["A00", "A15", "A40", "U00", "U25", "A1", ""]:
		assert_null(icons.get_icon(id))


func test_painted_icons_have_transparent_gutters_and_shading() -> void:
	for large in [false, true]:
		var icons := Icons.new(large)
		var edge := 64 if large else 32
		for prefix in ["A", "U"]:
			for n in range(1, 15 if prefix == "A" else 25):
				var id := "%s%02d" % [prefix, n]
				var image := icons.get_icon(id).get_image()
				assert_eq(image.get_size(), Vector2i(edge, edge))
				var inside := Rect2i(1, 1, edge - 2, edge - 2)
				assert_true(inside.encloses(image.get_used_rect()), id)
				var colors := {}
				var opaque := 0
				for y in edge:
					for x in edge:
						var pixel := image.get_pixel(x, y)
						if pixel.a > 0.9:
							colors[pixel.to_rgba32() >> 8] = true
							opaque += 1
				assert_gt(colors.size(), 48, id)
				assert_lt(opaque, int(edge * edge * 0.85), id)


func test_prototype_commands_have_distinct_art_outside_reserved_slots() -> void:
	var commands := preload("res://ui/plan/card_art.gd")
	var boot := commands.texture("move").get_image()
	var stamp := commands.texture("use").get_image()
	assert_eq(boot.get_size(), Vector2i(48, 48))
	assert_eq(stamp.get_size(), boot.get_size())
	assert_ne(boot.get_data().hex_encode(), stamp.get_data().hex_encode())
	for sheet: Texture2D in [Icons.SHEET, Icons.LARGE]:
		var edge := sheet.get_width() / 8
		var pixels := sheet.get_image()
		for i in range(14, 40):
			var region := Rect2i(i % 8 * edge, i / 8 * edge, edge, edge)
			assert_false(pixels.get_region(region).get_used_rect().has_area())
