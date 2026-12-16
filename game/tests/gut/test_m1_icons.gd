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
