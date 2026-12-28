extends GutTest

const PanelMaps = preload("res://addons/ll_levels/maps/preview.gd")


func _panel(lang: String) -> PanelMaps:
	var panel := PanelMaps.new()
	panel.lang = load("res://data/localization/editor/%s.po" % lang)
	add_child_autofree(panel)
	panel.size = Vector2(1280,720)
	panel.access.select(PanelMaps.BOARD_MODE)
	panel.generate()
	return panel


func _run(panel: PanelMaps) -> void:
	panel.board.search.pressed.emit()
	assert_true(panel.board.search.disabled)
	for i in 50:
		await get_tree().process_frame
		if not panel.board.search.disabled:
			return
	fail_test("Board timed out")


func test_complete_board_in_both_languages_has_selectable_verified_maps() -> void:
	for lang in ["pl","en"]:
		var panel := _panel(lang)
		assert_false(panel.slot_panel.visible)
		assert_false(panel.family.visible)
		assert_false(panel.rank.visible)
		panel.profiles.guild.select(4)
		panel.board.office.button_pressed = true
		panel.board.heat.value = 74
		await _run(panel)
		assert_eq(panel.board.cards.get_child_count(),6)
		var first: String = panel.world.signature
		for i in 6:
			var button: Button = panel.board.cards.get_child(i)
			button.pressed.emit()
			var card: Dictionary = panel.board.result.cards[i]
			assert_true(button.text.contains(panel._t(card.family.to_upper())))
			assert_true(panel.notes.text.contains(panel._t("ROLE_"+card.role.to_upper())))
			assert_eq(panel.world.signature,card.selection.candidate.world.map.signature)
			assert_eq(panel.world.k,card.k)
			if i == 2:
				assert_ne(card.method,panel.board.result.cards[1].method)
				assert_false(panel._t("OTHER_METHOD").is_empty())
				assert_true(panel.notes.text.contains(panel._t("OTHER_METHOD")))
			assert_true(panel.comparison.available)
		panel.board.cards.get_child(0).pressed.emit()
		assert_eq(panel.world.signature,first)
		panel.mode.select(2)
		panel.refresh_view()
		assert_false(panel.board.visible)
		assert_true(panel.notes.text.is_empty())
		assert_false(panel.plan.world.has("rooms"))
		panel.mode.select(0)
		panel.refresh_view()
		panel.board.heat.value = 75
		assert_true(panel.plan.world.is_empty())
		assert_true(panel.board.result.is_empty())
		panel.board.losses.value = 5
		await _run(panel)
		assert_eq(panel.board.cards.get_child_count(),3)
		assert_true(panel.notes.text.contains(panel._t("ROLE_STORM")))
		assert_true(panel.notes.text.contains(panel._t("TRAINING_KIT")))
		assert_true(panel.notes.text.contains(panel._t("BORYS_KEY")))


func test_edit_and_hide_cancel_search_and_failure_shows_no_card() -> void:
	var panel := _panel("pl")
	panel.board.search.pressed.emit()
	await get_tree().process_frame
	panel.board.generation.value += 1
	assert_false(panel.board.search.disabled)
	assert_true(panel.board.result.is_empty())
	panel.board.search.pressed.emit()
	panel.hide()
	panel.show()
	assert_false(panel.board.search.disabled)
	panel.profiles.fields.LEFT.value = 1440
	await _run(panel)
	assert_true(panel.notes.text.contains("LL-042"))
	assert_true(panel.plan.world.is_empty())
	assert_eq(panel.board.cards.get_child_count(),0)
	assert_eq(panel.board.result.code,"RESERVE_REQUIRED")
	panel.access.select(0)
	panel.generate()
	assert_true(panel.family.visible)
	assert_true(panel.rank.visible)
	assert_false(panel.board.visible)


func test_board_clock_is_cleared_on_edit_and_stays_hidden_after_failure() -> void:
	var panel := _panel("pl")
	await _run(panel)
	assert_true(panel.time.is_visible_in_tree())
	assert_false(panel.time.text.is_empty())
	panel.profiles.fields.LEFT.value = 1440
	assert_false(panel.time.is_visible_in_tree())
	assert_true(panel.time.text.is_empty())
	await _run(panel)
	assert_eq(panel.board.result.code,"RESERVE_REQUIRED")
	assert_false(panel.clock.is_visible_in_tree())
	assert_true(panel.time.text.is_empty())
	panel.profiles.fields.LEFT.value = 2880
	await _run(panel)
	assert_true(panel.clock.is_visible_in_tree())
	assert_eq(int(panel.clock.value),(panel.entry_min%1440)*60)


func test_early_rejection_without_position_shows_reason_without_inventing_a_slot() -> void:
	var panel := _panel("pl")
	panel.board.search.pressed.emit()
	panel.board_job._job.result.merge({"code":"BAD_PROFILE","failed":{"code":"BAD_PROFILE","attempts":[]}},true)
	panel._advance_board()
	assert_true(panel.notes.text.contains(panel._t("BAD_PROFILE")))
	assert_false(panel.notes.text.contains(panel._t("SLOT")+" 1"))
	assert_false(panel.board.search.disabled)


func test_high_rank_location_only_is_explicit_in_both_languages() -> void:
	for lang in ["pl","en"]:
		var panel := _panel(lang)
		panel.profiles.guild.select(4)
		panel.profiles.fields.LEVEL.value = 20
		await _run(panel)
		panel.board.cards.get_child(2).pressed.emit()
		assert_false(panel._t("LOCATION_ONLY").is_empty())
		assert_true(panel.notes.text.contains(panel._t("LOCATION_ONLY")))
		assert_true(panel.board.cards.get_child(2).tooltip_text.contains(panel._t("LOCATION_ONLY")))


func test_priced_card_in_both_languages_reacts_to_wallet_and_protection() -> void:
	for lang in ["pl","en"]:
		var panel := _panel(lang)
		panel.profiles.guild.select(1)
		panel.profiles.fields.LEVEL.value = 10
		panel.board.losses.value = 5
		panel.board.heat.value = 75
		panel.board.wallet.value = 375
		panel.board.accepted.value = 2
		await _run(panel)
		for key in ["WALLET","ACCEPTED","THEFT","VISIT","REWARD","LOW_GOLD","LOW_ALL","CAP_BONUS",
				"STORM_PRICE","PROTECTED","UNPROTECTED","CAUGHT","ABANDON"]:
			assert_false(panel._t(key).is_empty(),key)
		assert_true(panel.notes.text.contains(panel._t("REWARD") % [89,90,20]))
		assert_true(panel.notes.text.contains(panel._t("CAUGHT") % [28,4,10]))
		assert_true(panel.notes.text.contains(panel._t("PROTECTED")))
		panel.board.cards.get_child(1).pressed.emit()
		assert_true(panel.notes.text.contains(panel._t("REWARD") % [99,90,20]))
		assert_true(panel.notes.text.contains(panel._t("CAP_BONUS")))
		assert_false(panel.notes.text.contains(panel._t("STORM_PRICE")))
		panel.board.accepted.value = 3
		assert_true(panel.board.result.is_empty())
		await _run(panel)
		assert_true(panel.notes.text.contains(panel._t("UNPROTECTED")))
		assert_true(panel.notes.text.contains(panel._t("CAUGHT") % [56,8,20]))
		panel.board.wallet.value = 0
		assert_true(panel.board.result.is_empty())


func test_wallet_and_capped_penalties_match_selected_card_in_both_languages() -> void:
	for lang in ["pl","en"]:
		var panel := _panel(lang)
		panel.board.heat.value = 100
		panel.board.accepted.value = 3
		panel.board.wallet.value = 375
		await _run(panel)
		var label := "Gracz · 375 złota" if lang == "pl" else "Player · 375 gold"
		var zero := "Gracz · 0 złota" if lang == "pl" else "Player · 0 gold"
		for index in [0,1]:
			panel.board.cards.get_child(index).pressed.emit()
			assert_true(panel.notes.text.contains(label))
			assert_false(panel.notes.text.contains(zero))
			assert_true(panel.notes.text.contains("0 R · 0 H"))
			assert_true(panel.notes.text.contains("Po porzuceniu · 0 R" if lang == "pl" else "After abandonment · 0 R"))
		panel.board.wallet.value = 0
		await _run(panel)
		assert_true(panel.notes.text.contains(zero))
		assert_false(panel.notes.text.contains(label))
