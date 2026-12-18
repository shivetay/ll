extends GutTest

const Workspace = preload("res://addons/ll_levels/workspace.gd")
var screen: Workspace


func before_each() -> void:
	screen = Workspace.new()
	add_child_autofree(screen)


func after_each() -> void:
	await get_tree().process_frame
	await get_tree().process_frame


func test_tabs_paint_history_and_preview_isolation() -> void:
	for i in 7:
		screen.tabs.item_selected.emit(i)
		assert_gt(screen.listing.item_count, 0)
	screen.brush.select(1)
	screen._pick([0,0])
	assert_eq(screen.board.layer.rows[0][0], ".")
	screen.history(false)
	assert_eq(screen.board.layer.rows[0][0], "#")
	screen.mode = 1
	screen.refresh()
	assert_eq(screen.listing.item_count, 0)
	assert_eq(screen.form.fields, {})
	assert_eq(screen.phase.text, "")
	assert_false(screen.board.layer.points.has("tower"))
	screen._pick([0,0])
	assert_eq(screen.doc.data.location.grid[0][0], "#")
	for locale in ["pl", "en"]:
		screen.lang = load("res://data/localization/editor/" + locale + ".po")
		for key in Workspace.Form.TABS:
			assert_ne(screen.title(key), "")


func test_disabling_current_entry_and_moving_goal_updates_test_plan() -> void:
	screen.tabs.item_selected.emit(1)
	screen.doc.selection.row = screen.doc.data.location.points.keys().find("west")
	screen.form._entry()
	assert_eq(screen.doc.data.plan.entry, "south")
	screen.tabs.item_selected.emit(2)
	screen.doc.selection.row = 1
	screen.refresh()
	screen.form.fields.POINT.select(screen.doc.data.location.points.keys().find("bell"))
	screen.form._apply()
	assert_eq(screen.doc.data.plan.steps[2], ["move","bell"])
	assert_true(screen.doc.validate(), str(screen.doc.issues))
