extends GutTest

const Importer = preload("res://sim/input/scenario_import.gd")
const Preview = preload("res://sim/plan/plan_preview.gd")
const Editor = preload("res://sim/plan/plan_editor.gd")


func test_new_m1_has_thirty_minutes_and_a_free_path() -> void:
	var importer := Importer.new()
	assert_eq(importer.import_file("res://data/castles/m1.json"), [])
	var view := importer.knowledge_view()
	assert_eq(view.window, [0, 1800])
	var editor := Editor.new(view)
	assert_eq(editor.steps[-1], ["A14", "gate"])
	assert_eq(editor.steps[-3], ["A13", "ledger"])
	assert_eq(editor.result.errors, [])
	editor.insert_step(["A04", "lure"])
	assert_eq(editor.result.errors, [])
	editor.insert_step(["A04", "lure"])
	assert_eq(editor.result.errors[0].code, "NEED_LURE")
	editor.undo()
	assert_eq(editor.result.errors, [])


func test_deck_matches_preview_and_scoped_catalog() -> void:
	var importer := Importer.new()
	assert_eq(importer.import_file("res://data/castles/m1.json"), [])
	var preview := Preview.new(importer.knowledge_view())
	assert_has(preview.available("west"), ["A01", 961])
	assert_has(preview.available("east", true), ["A14", "gate"])
	assert_does_not_have(preview.available("south"), ["A11", "wire"])
	assert_eq(importer.import_file("res://data/castles/m0.json"), [])
	var legacy := Preview.new(importer.knowledge_view())
	assert_false(legacy.evaluate("west", 960, [["A04", "lure"]]).errors.is_empty())


func test_unknown_card_variant_and_invalid_types_are_not_editable() -> void:
	var importer := Importer.new()
	assert_eq(importer.import_file("res://data/castles/m1.json"), [])
	for step in [[1, "key"], ["A08", "unknown"], ["A01", "clock"], ["take", "ledger"], ["A15", "pocket"]]:
		var data := importer.snapshot()
		data.plan.steps[0] = step
		assert_false(importer.import_text(JSON.stringify(data), "invalid").is_empty())
		assert_eq(importer.snapshot().plan.steps[0], ["move", "seal"])
