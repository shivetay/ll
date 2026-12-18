extends GutTest

const Workspace = preload("res://addons/ll_levels/workspace.gd")


func test_editor_runs_on_copy_and_cancels_when_changing_view() -> void:
	var screen: Variant = add_child_autofree(Workspace.new())
	var original: Dictionary = screen.doc.data.duplicate(true)
	screen.variant.select(1)
	screen._solve()
	assert_true(screen.search != null)
	screen.mode = 1
	screen.refresh()
	assert_true(screen.search == null)
	assert_false(screen.status.text.contains("LL29"))
	screen.mode = 0
	screen.refresh()
	screen.variant.select(0)
	screen.rank.value = 10
	screen._solve()
	for i in 2000:
		if screen.search == null:
			break
		screen._process(0.0)
	assert_true(screen.search == null)
	assert_true(screen.status.text.contains("K10"))
	assert_true(screen.status.text.contains("32/32"))
	assert_true(screen.status.text.contains("A13"))
	assert_eq(screen.doc.data, original)
	assert_false(screen.doc.dirty)
	await get_tree().process_frame
	await get_tree().process_frame
