extends GutTest

const Importer = preload("res://sim/input/scenario_import.gd")
const FILE := "res://data/castles/m0.json"


func test_limits_and_strict_syntax() -> void:
	var importer := Importer.new()
	for example in [
		[" ".repeat(262145), "SIZE_LIMIT"],
		["[".repeat(17) + "]".repeat(17), "DEPTH_LIMIT"],
		['{"x":1,}', "INVALID_JSON"], ["{} true", "INVALID_JSON"],
		["01", "INVALID_JSON"], ["1.2", "TYPE"], ["[]", "TYPE"],
		['{"x":0,"\\u0078":1}', "DUPLICATE_KEY"],
	]:
		var errors := importer.import_text(example[0], FILE)
		assert_eq(errors[0].code, example[1])
		assert_eq(importer.player_error_key, "SCENARIO_INVALID")
		assert_eq(importer.snapshot(), {})


func test_version_fields_and_pointer_order() -> void:
	var importer := Importer.new()
	assert_eq(importer.import_file(FILE), [])
	var data := importer.snapshot()
	data.content = "m0.2"
	data.sim = 2
	var errors := importer.import_text(JSON.stringify(data), FILE)
	assert_eq(errors[0].code, "UNSUPPORTED_CONTENT")
	assert_eq(errors[1].code, "UNSUPPORTED_SIM")
	data.content = "m0.1"
	data.sim = 1
	data.profile.erase("xp")
	data.profile.gold = false
	data.location.points["a~/b"] = [0, 0]
	data.plan.steps[0] = []
	errors = importer.import_text(JSON.stringify(data), FILE)
	assert_eq(errors.size(), 4)
	assert_eq(errors[0].path, "/location/points/a~0~1b")
	assert_eq(errors[1].path, "/plan/steps/0")
	assert_eq(errors[2].path, "/profile/gold")
	assert_eq(errors[3].path, "/profile/xp")


func test_file_and_snapshot_isolation() -> void:
	var importer := Importer.new()
	assert_eq(importer.import_file(FILE), [])
	var copy := importer.snapshot()
	copy.profile.gold = 9
	assert_eq(importer.import_file("res://missing.json")[0].code, "FILE_READ")
	assert_eq(importer.snapshot().profile.gold, 0)
	assert_eq(importer.import_file(FILE), [])
	assert_eq(importer.player_error_key, "")
