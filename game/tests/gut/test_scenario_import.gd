extends GutTest

const Importer = preload("res://sim/input/scenario_import.gd")
const FILE := "res://data/castles/m0.json"
const CASES := [
	["/contract/goal", "missing", "REF_UNKNOWN"],
	["/location/points/west", [0, 0], "POINT_ON_WALL"],
	["/location/objects/1/id", "desk", "DUPLICATE_ID"],
	["/plan/steps/0/1", "tower", "TARGET_UNAVAILABLE"],
	["/knowledge/facts/0/confidence", 1001, "RANGE_Q"],
	["/profile/gold", -1, "RANGE_N"],
	["/seed", 42, "SEED_FORMAT"],
	["/contract/window_s", [180, 180], "EMPTY_WINDOW"],
	["/schema", 99, "UNSUPPORTED_SCHEMA"],
]


func test_isolated_mutations_preserve_previous_import() -> void:
	var source := FileAccess.get_file_as_string(FILE)
	for example in CASES:
		var importer := Importer.new()
		assert_eq(importer.import_text(source, FILE), [])
		var original := importer.snapshot()
		assert_eq(original.get("seed"), "000000000000002a")
		var changed := original.duplicate(true)
		var path: String = example[0]
		var parent: Variant = changed
		var parts := path.split("/", false)
		for index in range(parts.size() - 1):
			parent = parent[int(parts[index]) if parent is Array else parts[index]]
		parent[int(parts[-1]) if parent is Array else parts[-1]] = example[1]
		var errors := importer.import_text(JSON.stringify(changed), FILE)
		assert_false(errors.is_empty(), path)
		if not errors.is_empty():
			assert_eq(errors[0].file, FILE)
			assert_eq(errors[0].path, path)
			assert_eq(errors[0].code, example[2])
			assert_false(errors[0].expected.is_empty())
			if path == "/contract/goal":
				assert_eq(errors[0].expected, "WorldObject")
		assert_eq_deep(importer.snapshot(), original)
		assert_eq(importer.import_text(source, FILE), [])
		assert_eq_deep(importer.snapshot(), original)


func test_new_revision_is_published_only_after_validation() -> void:
	var importer := Importer.new()
	assert_eq(importer.import_file(FILE), [])
	var next := importer.snapshot()
	next.profile.rev += 1
	next.profile.gold = 2147483647
	assert_eq(importer.import_text(JSON.stringify(next), FILE), [])
	assert_eq_deep(importer.snapshot(), next)
	next.profile.gold += 1
	assert_eq(importer.import_text(JSON.stringify(next), FILE)[0].code, "RANGE_N")
	assert_eq(importer.snapshot().profile.gold, 2147483647)
	assert_eq(importer.import_file(FILE), [])
	assert_eq(importer.snapshot().profile.gold, 0)
