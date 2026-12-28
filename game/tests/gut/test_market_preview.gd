extends GutTest

const PanelMaps = preload("res://addons/ll_levels/maps/preview.gd")


func test_market_author_can_check_lure_and_slot_without_disclosing_methods() -> void:
	for lang in ["pl","en"]:
		var panel := PanelMaps.new()
		panel.lang = load("res://data/localization/editor/%s.po" % lang)
		add_child_autofree(panel)
		panel.family.select(PanelMaps.NAMES.find("market"))
		panel.access.select(1)
		panel.generate()
		assert_eq(panel.instance.day,2)
		assert_true(panel.time.text.contains("08:30"))
		assert_true(panel.notes.text.contains("08:30"))
		panel.access.select(4)
		panel.generate()
		assert_true(panel.profiles.lure.visible)
		assert_true(panel.comparison.available)
		assert_true(panel.time.text.contains("09:00"))
		for key in ["DISTRACT","QUIET","NO_LURE"]:
			assert_false(panel._t(key).is_empty())
			assert_true(panel.notes.text.contains(panel._t(key)))
		panel.profiles.lure.button_pressed = true
		assert_eq(panel.comparison.player.eligible,5)
		assert_false(panel.notes.text.contains(panel._t("NO_LURE")))
		panel.access.select(PanelMaps.SLOT_MODE)
		panel.generate()
		panel.slot_panel.search.pressed.emit()
		for i in 10:
			await get_tree().process_frame
			if not panel.slot_panel.search.disabled:
				break
		assert_eq(panel.selection.get("code"),"SELECTED")
		assert_null(panel.plan.key_zone)
		assert_true(panel.plan.door_cells.is_empty())
		for i in [1,2]:
			panel.mode.select(i)
			panel.refresh_view()
			assert_true(panel.notes.text.is_empty())
			assert_false(panel.profiles.is_visible_in_tree())
		panel.mode.select(0)
		panel.family.select(0)
		panel.generate()
		assert_false(panel.profiles.lure.visible)
		assert_eq(panel.access.get_item_text(1),panel._t("DOOR"))


func test_unavailable_profile_cannot_borrow_reference_gate_or_visit_time() -> void:
	var panel := PanelMaps.new()
	panel.lang = load("res://data/localization/editor/pl.po")
	add_child_autofree(panel)
	panel.family.select(PanelMaps.NAMES.find("market"))
	panel.access.select(4)
	panel.profiles.knowledge.select(2)
	panel.generate()
	assert_eq(panel.comparison.player.code,"FACT_UNAVAILABLE")
	panel.mode.select(2)
	panel.refresh_view()
	assert_false(panel.plan.world.entries.has(panel.world.hidden))
	assert_true(panel.plan.world.staff.is_empty())
	assert_eq(panel.legend.text,panel._t("SKETCH"))
	assert_true(panel.notes.text.is_empty())
