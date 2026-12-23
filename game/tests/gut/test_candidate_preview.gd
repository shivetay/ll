extends GutTest

const PanelMaps = preload("res://addons/ll_levels/maps/preview.gd")


func test_author_search_is_explicit_and_never_displays_rejected_worlds() -> void:
	var signature := ""
	for lang in ["pl","en"]:
		var panel := PanelMaps.new()
		panel.lang = load("res://data/localization/editor/%s.po" % lang)
		add_child_autofree(panel)
		var original: String = panel.world.signature
		panel.access.select(PanelMaps.SLOT_MODE)
		panel.access.item_selected.emit(PanelMaps.SLOT_MODE)
		assert_true(panel.selection.is_empty())
		assert_true(panel.plan.world.is_empty())
		assert_true(panel.slot_panel.visible)
		assert_false(panel.profiles.knowledge.visible)
		panel.slot_panel.search.pressed.emit()
		for i in 10:
			await get_tree().process_frame
			if not panel.slot_panel.search.disabled:
				break
		assert_false(panel.slot_panel.search.disabled)
		assert_eq(panel.selection.code,"SELECTED")
		if signature.is_empty():
			signature = panel.world.signature
		assert_eq(panel.world.signature,signature)
		assert_true(panel.notes.text.contains(panel._t("SELECTED")))
		panel.mode.select(1)
		panel.refresh_view()
		assert_false(panel.slot_panel.visible)
		assert_false(panel.notes.text.contains("1/8"))
		assert_false(panel.plan.world.has("rooms"))
		panel.mode.select(0)
		panel.refresh_view()
		panel.slot_panel.slot.value = 6
		assert_true(panel.selection.is_empty())
		panel.slot_panel.generation.value = 3
		panel.slot_panel.scout.button_pressed = false
		panel.slot_panel.search.pressed.emit()
		for i in 10:
			await get_tree().process_frame
			if not panel.slot_panel.search.disabled:
				break
		assert_false(panel.slot_panel.search.disabled)
		assert_eq(panel.selection.reserve.slot,5)
		assert_eq(panel.selection.code,"RESERVE_REQUIRED")
		assert_true(panel.notes.text.contains("8/8"))
		assert_eq(panel.notes.text.count(panel._t("FACT_UNAVAILABLE")),8)
		assert_true(panel.notes.text.contains("LL-042"))
		assert_true(panel.plan.world.is_empty())
		panel.mode.select(2)
		panel.refresh_view()
		assert_true(panel.notes.text.is_empty())
		assert_true(panel.plan.world.is_empty())
		panel.mode.select(0)
		panel.access.select(0)
		panel.generate()
		assert_eq(panel.world.signature,original)
		assert_true(panel.selection.is_empty())
		await get_tree().process_frame
