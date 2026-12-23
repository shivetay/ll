extends GutTest

const Workspace = preload("res://addons/ll_levels/workspace.gd")


func test_preview_isolated_from_level_and_profile() -> void:
	var screen: Variant = add_child_autofree(Workspace.new())
	var original: Dictionary = screen.doc.data.duplicate(true)
	screen.pack.text = "draft_41"
	screen.show_maps()
	var panel: Variant = screen.maps
	var first: String = panel.world.signature
	panel.family.select(1)
	panel.rank.value = 22
	panel.generate()
	assert_ne(panel.world.signature,first)
	assert_eq(panel.world.family,"merchant")
	panel.family.select(2)
	panel.generate()
	assert_eq(panel.world.k,10)
	for i in [1,2]:
		panel.route.item_selected.emit(i)
		await get_tree().process_frame
		assert_eq(panel.plan.route_index,i-1)
	panel.close.pressed.emit()
	assert_false(panel.visible)
	assert_eq(screen.pack.text,"draft_41")
	assert_true(screen.top.visible)
	assert_eq(screen.doc.data,original)
	assert_false(screen.doc.dirty)
	await get_tree().process_frame
