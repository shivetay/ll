extends GutTest

const PanelMaps = preload("res://addons/ll_levels/maps/preview.gd")


func _finish(panel: PanelMaps) -> void:
	for i in 55:
		await get_tree().process_frame
		if panel.board_job == null:
			return
	fail_test("Board timed out")


func test_separate_editor_slot_round_trip_and_closure_in_both_languages() -> void:
	for lang in ["pl","en"]:
		var panel := PanelMaps.new()
		panel.lang = load("res://data/localization/editor/%s.po" % lang)
		add_child_autofree(panel)
		panel.size = Vector2(1280,720)
		panel.access.select(PanelMaps.BOARD_MODE)
		panel.profiles.guild.select(1)
		panel.profiles.fields.LEVEL.value = 10
		panel.profiles.fields.HP.value = 25
		panel.generate()
		var board := panel.board
		var bar := board.archive
		bar.slots.root = "user://ll_levels/offer_preview/panel_%d" % Time.get_ticks_usec()
		board.wallet.value = 375
		board.losses.value = 5
		board.accepted.value = 2
		board.heat.value = 75
		board.generation.value = 12000000000
		board.search.pressed.emit()
		await _finish(panel)
		board.refresh.trust.value = 80
		board.refresh.keep.select(2)
		board.refresh.manual.pressed.emit()
		await _finish(panel)
		var pin: String = board.result.cards[1].selection.quest_seed
		bar.save.pressed.emit()
		assert_eq(bar.message.text,panel._t("TRIAL_SAVED"))
		board.wallet.value = 0
		bar.read.pressed.emit()
		await _finish(panel)
		assert_eq(board.wallet.value,175.0)
		assert_eq(board.generation.value,12000000001.0)
		assert_eq(board.result.cards[1].selection.quest_seed,pin)
		assert_eq(board.refresh.session.snapshot().used,1)
		board.cards.get_child(1).pressed.emit()
		var signature: String = panel.world.signature
		bar.sign.pressed.emit()
		assert_true(bar.close.visible)
		assert_true(panel.notes.text.contains(panel._t("PROTECTED")))
		assert_eq(board.accepted.value,3.0)
		panel.generate()
		bar.read.pressed.emit()
		assert_eq(panel.world.signature,signature)
		assert_eq(bar.vault.active.offer.price.reward,[99,90,20])
		assert_eq(bar.vault.active.offer.quest_seed,pin)
		assert_true(board.result.is_empty())
		assert_true(bar.execute.visible)
		assert_false(bar.execute.disabled)
		assert_true(bar.compare.disabled)
		bar.compare.pressed.emit()
		assert_same(bar.vault.store,bar.slots.store)
		var rev := bar.slots.store.rev
		bar.execute.pressed.emit()
		assert_true(bar.execute.disabled)
		assert_eq(bar.slots.store.rev,rev+1)
		assert_string_contains(panel.notes.text,panel._t("SIGNED_SUCCESS"))
		assert_string_contains(panel.notes.text,panel._t("SIGNED_EXIT"))
		assert_string_contains(panel.notes.text,panel._t("SIGNED_PENDING"))
		var report := bar.vault.execution.duplicate(true)
		panel.generate()
		bar.read.pressed.emit()
		assert_eq_deep(bar.vault.execution,report)
		assert_true(bar.execute.disabled)
		bar.execute.pressed.emit()
		assert_eq(bar.slots.store.rev,rev+1)
		assert_eq(board.wallet.value,175.0)
		assert_eq(bar.close.text,panel._t("SETTLE_SIGNED"))
		var id: String = bar.vault.active.id
		bar.close.pressed.emit()
		await _finish(panel)
		assert_false(bar.compare.disabled)
		assert_eq(board.generation.value,12000000002.0)
		assert_eq(board.wallet.value,274.0)
		assert_string_contains(panel.notes.text,"175 → 274")
		assert_eq(board.refresh.session.snapshot().used,0)
		assert_false(board.result.cards[0].price.protected)
		bar.read.pressed.emit()
		await _finish(panel)
		assert_string_contains(panel.notes.text,"175 → 274")
		assert_eq(bar.slots.store.data.state.billing.minutes,720)
		var paid: Dictionary = bar.slots.store.data.state.duplicate(true)
		assert_eq(paid.profile.xp,90)
		assert_eq(paid.profile.reputation,120)
		bar.compare.pressed.emit()
		await _finish(panel)
		bar.save.pressed.emit()
		assert_eq_deep(bar.slots.store.data.state.profile,paid.profile)
		assert_eq_deep(bar.slots.store.data.state.hero,paid.hero)
		assert_eq_deep(bar.slots.store.data.state.billing,paid.billing)
		board.heat.value = 42
		bar.compare.pressed.emit()
		await _finish(panel)
		bar.save.pressed.emit()
		paid.profile.heat = 42
		assert_eq_deep(bar.slots.store.data.state.profile,paid.profile)
		assert_eq_deep(bar.slots.store.data.state.hero,paid.hero)
		board.cards.get_child(0).pressed.emit()
		assert_string_contains(panel.notes.text,"175 → 274")
		bar.sign.pressed.emit()
		assert_eq_deep(bar.slots.store.data.state.profile,paid.profile)
		assert_eq_deep(bar.slots.store.data.state.hero,paid.hero)
		assert_true(bar.slots.store.data.state.board.has("active"))
		assert_ne(bar.vault.active.id,id)
		assert_true(bar.slots.store.data.state.billing.entries.has(id))
		assert_eq(bar.slots.store.data.state.billing.minutes,720)
		assert_eq(bar.slots.store.data.state.profile.gold,274)
		assert_eq(bar.slots.disk.purge(bar.slots.root),OK)
