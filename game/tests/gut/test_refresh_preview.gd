extends GutTest

const PanelMaps = preload("res://addons/ll_levels/maps/preview.gd")


func _finish(panel: PanelMaps) -> void:
	for i in 55:
		await get_tree().process_frame
		if panel.board_job == null:
			return
	fail_test("Board timed out")


func test_refresh_cancel_keep_and_close_in_both_languages() -> void:
	for lang in ["pl","en"]:
		var panel := PanelMaps.new()
		panel.lang = load("res://data/localization/editor/%s.po" % lang)
		add_child_autofree(panel)
		panel.size = Vector2(1280,720)
		panel.access.select(PanelMaps.BOARD_MODE)
		panel.generate()
		var board := panel.board
		board.heat.value = 75
		board.wallet.value = 40
		board.search.pressed.emit()
		await _finish(panel)
		var bar := board.refresh
		assert_true(bar.visible)
		assert_true(bar.keep.disabled)
		bar.trust.value = 80
		assert_false(bar.keep.disabled)
		bar.keep.select(2)
		var quest: String = board.result.cards[1].selection.quest_seed
		bar.manual.pressed.emit()
		await get_tree().process_frame
		bar.cancel.pressed.emit()
		assert_null(panel.board_job)
		assert_eq(board.result.generation,0)
		assert_eq(board.wallet.value,40.0)
		bar.manual.pressed.emit()
		await _finish(panel)
		assert_eq(board.result.generation,1)
		assert_eq(board.result.cards[1].selection.quest_seed,quest)
		assert_eq(board.wallet.value,0.0)
		assert_true(bar.manual.disabled)
		bar.trust.value = 100
		assert_true(bar.manual.disabled)
		bar.dawn.button_pressed = true
		assert_false(bar.manual.disabled)
		bar.manual.pressed.emit()
		await _finish(panel)
		assert_eq(board.result.generation,2)
		assert_eq(panel.day.value,2.0)
		assert_eq(panel.profiles.fields.NOW.value,0.0)
		bar.automatic.pressed.emit()
		await _finish(panel)
		assert_eq(board.result.generation,3)
		assert_eq(bar.session.snapshot().used,1)
		assert_false(bar.summary.text.is_empty())
		panel.mode.select(2)
		panel.refresh_view()
		assert_false(bar.is_visible_in_tree())


func test_hidden_panel_cancels_and_failed_refresh_keeps_the_selected_card() -> void:
	var panel := PanelMaps.new()
	panel.lang = load("res://data/localization/editor/pl.po")
	add_child_autofree(panel)
	panel.access.select(PanelMaps.BOARD_MODE)
	panel.day.value = 9998
	panel.profiles.guild.select(1)
	panel.profiles.fields.LEVEL.value = 10
	var board := panel.board
	board.wallet.value = 200
	board.losses.value = 5
	board.heat.value = 100
	board.search.pressed.emit()
	await _finish(panel)
	board.cards.get_child(1).pressed.emit()
	var signature: String = panel.world.signature
	var bar := board.refresh
	bar.manual.pressed.emit()
	await get_tree().process_frame
	panel.hide()
	panel.show()
	assert_false(bar.busy)
	assert_eq(panel.world.signature,signature)
	bar.dawn.button_pressed = true
	bar.manual.pressed.emit()
	await _finish(panel)
	assert_true(bar.summary.text.contains("LL-042"))
	assert_eq(panel.world.signature,signature)
	assert_eq(board.wallet.value,200.0)
	assert_eq(board.result.generation,0)
	assert_eq(bar.session.snapshot().used,0)
	assert_eq(panel.day.value,9998.0)
	assert_true(board.cards.get_child(1).button_pressed)


func test_generation_limit_disables_both_actions_without_showing_free_refresh() -> void:
	for lang in ["pl","en"]:
		var panel := PanelMaps.new()
		panel.lang = load("res://data/localization/editor/%s.po" % lang)
		add_child_autofree(panel)
		panel.access.select(PanelMaps.BOARD_MODE)
		panel.generate()
		panel.board.generation.value = panel.board.generation.max_value
		assert_eq(int(panel.board.generation.value),9007199254740991)
		panel.board.heat.value = 75
		panel.board.search.pressed.emit()
		await _finish(panel)
		var bar := panel.board.refresh
		bar.trust.value = 100
		assert_true(bar.visible)
		assert_true(bar.manual.disabled)
		assert_true(bar.automatic.disabled)
		assert_false(bar.manual.text.is_empty())
		assert_eq(bar.manual.text,panel._t("REFRESH_UNAVAILABLE"))
		assert_eq(bar.summary.text,panel._t("BAD_REQUEST"))
		panel.board.cards.get_child(0).pressed.emit()
		assert_false(panel.board.archive.save.disabled)
		assert_true(panel.board.archive.sign.disabled)
