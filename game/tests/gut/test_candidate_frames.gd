extends GutTest

const PanelMaps = preload("res://addons/ll_levels/maps/preview.gd")


func _panel() -> PanelMaps:
	var panel := PanelMaps.new()
	panel.lang = load("res://data/localization/editor/pl.po")
	add_child_autofree(panel)
	panel.access.select(PanelMaps.SLOT_MODE)
	panel.generate()
	return panel


func test_scout_view_has_only_valid_facts_at_entry() -> void:
	var panel := _panel()
	panel.slot_panel.search.pressed.emit()
	await get_tree().process_frame
	await get_tree().process_frame
	assert_eq(panel.selection.get("code"),"SELECTED")
	panel.mode.select(2)
	panel.refresh_view()
	assert_true(panel.plan.world.staff.is_empty())
	assert_has(panel.plan.world.entries,panel.world.hidden)
	assert_true(panel.notes.text.is_empty())
	assert_false(panel.legend.text.contains("godziny pracy"))


func test_search_yields_ignores_duplicate_click_and_cancels_on_edit() -> void:
	var panel := _panel()
	panel.slot_panel.scout.button_pressed = false
	panel.slot_panel.search.pressed.emit()
	assert_true(panel.slot_panel.search.disabled)
	assert_true(panel.selection.is_empty())
	await get_tree().process_frame
	await get_tree().process_frame
	assert_true(panel.selection.is_empty())
	assert_true(panel.status.text.contains("/8"))
	var progress := panel.status.text
	panel.slot_panel.search.pressed.emit()
	assert_eq(panel.status.text,progress)
	panel.slot_panel.generation.value += 1
	assert_false(panel.slot_panel.search.disabled)
	for i in 10:
		await get_tree().process_frame
	assert_true(panel.selection.is_empty())
	assert_true(panel.notes.text.is_empty())
	assert_true(panel.plan.world.is_empty())


func test_hiding_panel_discards_pending_search() -> void:
	var panel := _panel()
	panel.slot_panel.search.pressed.emit()
	panel.hide()
	panel.show()
	await get_tree().process_frame
	await get_tree().process_frame
	assert_false(panel.slot_panel.search.disabled)
	assert_true(panel.selection.is_empty())
	assert_true(panel.plan.world.is_empty())
