extends GutTest

const Doc = preload("res://addons/ll_levels/document.gd")
const Level = Doc.Level
var doc: Doc


func before_each() -> void:
	doc = Doc.new()
	doc.root = "user://ll28_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]


func test_publish_reopen_preserves_canonical_bytes_and_both_results() -> void:
	doc.paint([0,0], "floor")
	doc.paint([0,0], "zone")
	doc.data.design.routes[0][0].face = "E"
	doc.data.location.guards[0].shift[1] = 120
	doc.data.location.guards[1].shift[0] = 120
	assert_true(doc.save("castle", false), str(doc.issues))
	var path := doc.path("castle", false)
	var bytes := FileAccess.get_file_as_string(path)
	var importer := Level.Importer.new()
	assert_eq(importer.import_file(path), [])
	assert_eq(importer.snapshot(), doc.data)
	var other := Doc.new()
	other.root = doc.root
	assert_true(other.open("castle", false))
	assert_true(other.save("castle", false))
	assert_eq(other.results, doc.results)
	assert_eq(FileAccess.get_file_as_string(path), bytes)
	var manifest := doc.root.path_join(bytes.sha256_text() + ".manifest.json")
	assert_eq(Level.Reader.new().read(FileAccess.get_file_as_string(manifest)).sha256, bytes.sha256_text())


func test_invalid_draft_reports_all_three_errors_and_retains_last_publication() -> void:
	assert_true(doc.save("first", false))
	var path := doc.path("first", false)
	var sha := FileAccess.get_sha256(path)
	var broken := doc.data.duplicate(true)
	broken.location.objects.remove_at(1)
	broken.location.objects[0].id = "torch"
	broken.location.guards[0].shift = [0,0]
	doc.change(broken)
	assert_false(doc.save("first", false))
	var codes := doc.issues.map(func(e: Dictionary) -> String: return e.code)
	for code in ["DUPLICATE_ID", "MISSING_OBJECT", "EMPTY_WINDOW"]:
		assert_true(code in codes, str(doc.issues))
	assert_eq(FileAccess.get_sha256(path), sha)
	assert_true(doc.save("first", true))
	var other := Doc.new()
	other.root = doc.root
	assert_true(other.open("first", true))
	assert_eq(other.data, broken)
	doc.undo()
	assert_true(doc.save("first", false))
	assert_eq(FileAccess.get_sha256(path), sha)


func test_external_edit_and_bad_input_do_not_replace_work() -> void:
	assert_false(doc.save("../outside", true))
	assert_true(doc.save("level", false))
	var path := doc.path("level", false)
	var old := doc.data.duplicate(true)
	for text: String in ['{"id":1,"id":2}', '{"schema":89}', '[]', 'null']:
		var file := FileAccess.open(path, FileAccess.WRITE)
		file.store_string(text)
		file.close()
		assert_false(doc.save("level", false))
		assert_eq(doc.issues[0].code, "EXTERNAL_CHANGE")
		assert_false(doc.open("level", false))
		assert_eq(doc.data, old)
		assert_eq(FileAccess.get_file_as_string(path), text)
	assert_true(doc.save("copy", false))


func test_history_restores_selection_visibility_and_zone_membership() -> void:
	var original := doc.data.duplicate(true)
	doc.paint([3,1], "wall")
	assert_eq(doc.data.knowledge.visible_rows[1], "...#...")
	assert_false(doc.validate())
	doc.undo()
	assert_eq(doc.selection.cell, [0,1])
	assert_eq(doc.data, original)
	doc.redo()
	assert_eq(doc.selection.cell, [3,1])
	doc.undo()
	doc.paint([4,1], "fog")
	assert_true(doc.redo_stack.is_empty())
	assert_eq(doc.data.location.grid, original.location.grid)
