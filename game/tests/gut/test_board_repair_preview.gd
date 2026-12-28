extends GutTest

const PanelMaps = preload("res://addons/ll_levels/maps/preview.gd")


func _finish(panel: PanelMaps) -> void:
	for i in 64:
		await get_tree().process_frame
		if panel.board_job == null:
			return
	fail_test("Board timed out")


func test_comparison_preserves_save_until_explicit_write_in_both_languages() -> void:
	for lang in ["pl","en"]:
		var panel := PanelMaps.new()
		panel.lang = load("res://data/localization/editor/%s.po" % lang)
		add_child_autofree(panel)
		panel.size = Vector2(1280,720)
		panel.access.select(PanelMaps.BOARD_MODE)
		panel.generate()
		var board := panel.board
		var bar := board.archive
		bar.slots.root = "user://compare_%d/v2" % Time.get_ticks_usec()
		bar.compare.pressed.emit()
		assert_eq(bar.message.text,panel._t("NO_TRIAL"))
		board.heat.value = 75
		board.wallet.value = 250
		board.search.pressed.emit()
		await _finish(panel)
		bar.save.pressed.emit()
		assert_eq(bar.message.text,panel._t("TRIAL_SAVED"))
		var old := bar.slots.store.snapshot()
		board.losses.value = 3
		bar.compare.pressed.emit()
		assert_true(bar.compare.disabled)
		await _finish(panel)
		assert_eq(board.result.code,"BOARD_READY")
		if is_failing():
			return
		assert_true(panel.notes.text.contains(panel._t("REPLACEMENTS") % 1))
		assert_true(board.cards.get_child(0).text.contains(panel._t("REPLACED_CARD")))
		assert_true(board.cards.get_child(1).text.contains(panel._t("KEPT_CARD")))
		assert_eq(bar.slots.open(0),OK)
		assert_eq_deep(bar.slots.store.snapshot(),old)
		bar.save.pressed.emit()
		assert_eq(bar.message.text,panel._t("TRIAL_SAVED"))
		assert_eq(bar.slots.store.data.state.board.replacements[0],1)
		bar.read.pressed.emit()
		await _finish(panel)
		assert_eq(board.losses.value,3.0)
		assert_eq(board.wallet.value,250.0)
		bar.sign.pressed.emit()
		await get_tree().process_frame
		bar.compare.pressed.emit()
		assert_eq(bar.message.text,panel._t("TRIAL_BUSY"))
		assert_eq(bar.slots.disk.purge(bar.slots.root.get_base_dir()),OK)
