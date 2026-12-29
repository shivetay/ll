extends GutTest

const Slots = preload("res://core/offline/slots.gd")
const Vault = preload("res://solver/board_vault.gd")
const PanelMaps = preload("res://addons/ll_levels/maps/preview.gd")
const LIMIT := 9999*1440
var slots: Slots


func before_each() -> void:
	slots = Slots.new(null)
	slots.root = "user://ll_levels/offer_preview/edge_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]


func after_each() -> void:
	Slots.Disk.purge(slots.root)


func _board(minute: int) -> Vault:
	assert_eq(slots.open(0),OK)
	var next := slots.store.snapshot()
	assert_true(Slots.Store.Player.create(next.state,"Runa",2,0))
	next.state.trained = true
	Slots.Store.Player.reward(next.state,0,100)
	next.state.profile.heat = 75
	next.state.minute = minute
	next.state.billing = {"entries":{},"minutes":0,"losses":0,"accepted_random":2}
	assert_eq(slots.store.commit(1,{"setup":true},next,{}),OK)
	var v := Vault.new(slots.store)
	assert_eq(v.begin({"profile_seed":41,"generation":0,"office_ii":false,"deadline_min":minute+2880}),OK)
	assert_eq(v.finish(),OK)
	return v


func test_signing_at_calendar_limit_keeps_protection_and_revision() -> void:
	var v := _board(LIMIT-2160)
	var before := slots.store.snapshot()
	assert_eq(v.accept(0),ERR_UNAVAILABLE)
	assert_eq_deep(slots.store.snapshot(),before)


func test_last_valid_minute_can_finish_and_resume() -> void:
	var v := _board(LIMIT-2161)
	assert_eq(v.accept(0),OK)
	var id: String = v.active.id
	assert_eq(v.execute_preview(id),OK)
	assert_eq(v.close_preview(id),OK)
	assert_eq(v.finish(),OK)
	assert_eq(slots.open(0),OK)
	assert_eq(slots.store.data.state.minute,LIMIT-1)
	assert_eq(slots.store.data.state.profile.gold,155)
	v = Vault.new(slots.store)
	assert_eq(v.resume(),OK)
	assert_eq(v.finish(),OK)
	assert_ne(v.close_preview(id),OK)


func test_old_signed_contract_outside_calendar_is_paid_once_and_readable() -> void:
	var v := _board(LIMIT-1920)
	var selected: Dictionary = v.session.current().cards[0].selection.candidate
	var next := slots.store.snapshot()
	var s: Dictionary = next.state
	var b: Dictionary = s.board
	var encoded := Marshalls.variant_to_base64(selected.world,false)
	var id: String = slots.store.id+"/"+str(next.ledger.seq+1)
	b.accepted = 3
	s.billing.accepted_random = 3
	b.active = {"entry":selected.comparison.player.start_min,"id":id,"slot":0,"stage":"theft",
		"offer":b.cards[0].duplicate(true),"start":s.minute,"deadline":s.minute+b.duration,
		"protected":true,"world":encoded,"digest":encoded.sha256_text()}
	assert_eq(slots.store.commit(next.ledger.seq+1,{"legacy":true},next,{}),OK)
	assert_eq(v.resume(),OK)
	assert_eq(v.execute_preview(id),OK)
	var rev := slots.store.rev
	slots.store.cut = "response"
	var status := v.close_preview(id)
	if status == OK:
		status = v.finish()
	assert_eq(status,ERR_BUSY)
	assert_eq(slots.open(0),OK)
	v = Vault.new(slots.store)
	assert_eq(v.resume(),OK)
	assert_eq(v.finish(),OK)
	assert_eq(slots.store.rev,rev+1)
	assert_eq(slots.store.data.state.profile.gold,155)
	assert_eq(slots.store.data.state.minute,LIMIT+240)
	assert_true(slots.store.data.state.board.closed.has(id))
	assert_ne(v.close_preview(id),OK)
	for lang in ["pl","en"]:
		var panel := PanelMaps.new()
		panel.lang = load("res://data/localization/editor/%s.po" % lang)
		add_child_autofree(panel)
		panel.access.select(PanelMaps.BOARD_MODE)
		panel.generate()
		var bar := panel.board.archive
		bar.slots.root = slots.root
		bar.read.pressed.emit()
		assert_string_contains(panel.notes.text,"90 → 155")
		assert_true(bar.sign.disabled)
		assert_false(bar.close.visible)
		assert_eq(bar.slots.store.rev,rev+1)
