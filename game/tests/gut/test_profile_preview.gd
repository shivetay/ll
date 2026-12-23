extends GutTest

const PanelMaps = preload("res://addons/ll_levels/maps/preview.gd")


func test_author_can_compare_profiles_without_exposing_results_to_player() -> void:
	for lang in ["pl","en"]:
		var panel := PanelMaps.new()
		panel.lang = load("res://data/localization/editor/%s.po" % lang)
		add_child_autofree(panel)
		var signature: String = panel.world.signature
		panel.access.select(4)
		panel.access.item_selected.emit(4)
		await get_tree().process_frame
		assert_true(panel.profiles.visible)
		assert_true(panel.comparison.available)
		for key in ["PROFILES","REFERENCE","PERSONAL","PLAN_OK","NO_TOOL","PREP","AFTER"]:
			assert_false(panel._t(key).is_empty())
		for key in ["REFERENCE","PERSONAL","PLAN_OK","NO_TOOL"]:
			assert_true(panel.notes.text.contains(panel._t(key)))
		panel.profiles.fields.HP.value = 10
		assert_true(panel.notes.text.contains(panel._t("AFTER") % 5))
		panel.profiles.fields.LEFT.value = 1440
		assert_false(panel.comparison.available)
		assert_true(panel.notes.text.contains(panel._t("TIME_WINDOW")))
		panel.profiles.knowledge.select(1)
		panel.profiles.knowledge.item_selected.emit(1)
		assert_true(panel.comparison.available)
		panel.profiles.knowledge.select(2)
		panel.profiles.knowledge.item_selected.emit(2)
		assert_true(panel.notes.text.contains(panel._t("FACT_UNAVAILABLE")))
		for mode in [1,2]:
			panel.mode.select(mode)
			panel.refresh_view()
			assert_false(panel.profiles.visible)
			assert_false(panel.notes.text.contains(panel._t("REFERENCE")))
			assert_true(panel.plan.door_cells.is_empty())
			assert_null(panel.plan.key_zone)
		panel.mode.select(0)
		panel.access.select(0)
		panel.generate()
		assert_eq(panel.world.signature,signature)
		assert_false(panel.profiles.visible)
		assert_true(panel.comparison.is_empty())
