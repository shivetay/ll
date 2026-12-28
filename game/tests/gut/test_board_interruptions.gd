extends GutTest

const Slots = preload("res://core/offline/slots.gd")
const Save = preload("res://core/save_service.gd")
const Vault = preload("res://solver/board_vault.gd")
var source: Save
var slots: Slots


func before_each() -> void:
	source = Save.new()
	source.directory = "user://interrupt_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	var old := Slots.Profile.initial()
	old.gold = 120
	old.level = 2
	old.heat = 75
	assert_eq(source.write_slot(old),OK)
	slots = Slots.new(source)
	assert_eq(slots.open(0),OK)
	var next := slots.store.snapshot()
	assert_true(Slots.Store.Player.create(next.state,"Runa",2,0))
	next.state.trained = true
	assert_eq(slots.store.commit(1,{"setup":true},next,{}),OK)
	var vault := Vault.new(slots.store)
	assert_eq(vault.begin({"profile_seed":41,"generation":0,"office_ii":false,"deadline_min":3840}),OK)
	assert_eq(vault.finish(),OK)
	assert_eq(source.read_slot(),old)


func after_each() -> void:
	Slots.Disk.purge(source.directory)
	source.free()


func _load() -> Vault:
	assert_eq(slots.open(0),OK)
	var vault := Vault.new(slots.store)
	assert_eq(vault.resume(),OK)
	assert_eq(vault.finish(),OK)
	return vault


func test_interrupted_refresh_charges_only_after_publication() -> void:
	for cut in ["before","state","visits","ledger","manifest","previous","current"]:
		var vault := _load()
		var old: Dictionary = slots.store.data.state.board
		assert_eq(vault.refresh(0,80,2),OK)
		vault.advance()
		assert_eq(slots.store.data.state.profile.gold,120)
		assert_eq_deep(slots.store.data.state.board,old)
		slots.store.cut = cut
		assert_ne(vault.finish(),OK)
		var restored := _load()
		var s: Dictionary = slots.store.data.state
		assert_eq(s.board.cards[2].signature,old.cards[2].signature)
		if cut == "current":
			assert_eq(s.profile.gold,80)
			assert_eq(s.board.used,1)
			assert_eq(s.board.history.size(),2)
			assert_ne(restored.refresh(0,80,2),OK)
		else:
			assert_eq(s.profile.gold,120)
			assert_eq_deep(s.board,old)


func test_lost_acceptance_response_and_stale_writer() -> void:
	var stale := _load()
	var vault := _load()
	slots.store.cut = "manifest"
	assert_ne(vault.accept(0),OK)
	vault = _load()
	assert_false(slots.store.data.state.has("billing"))
	slots.store.cut = "response"
	assert_ne(vault.accept(0),OK)
	assert_ne(stale.accept(1),OK)
	var resumed := _load()
	assert_eq(resumed.active.slot,0)
	assert_eq(slots.store.data.state.billing.accepted_random,1)
	assert_ne(resumed.accept(0),OK)
	assert_eq(slots.open(1),OK)
	assert_false(slots.store.data.state.has("board"))


func test_cancel_does_not_commit_an_old_publication() -> void:
	var vault := _load()
	var previous := slots.store.snapshot()
	assert_eq(vault.refresh(0,0),OK)
	vault.advance()
	vault.session.cancel()
	assert_ne(vault.finish(),OK)
	assert_eq(slots.open(0),OK)
	assert_eq_deep(slots.store.snapshot(),previous)


func test_restoring_modified_session_cannot_renew_free_refresh() -> void:
	var vault := _load()
	assert_eq(vault.refresh(0,100),OK)
	assert_eq(vault.finish(),OK)
	var forged: Dictionary = slots.store.data.state.board.duplicate(true)
	forged.used = 0
	vault.session.restore(forged)
	while vault.session.result.code == "SEARCHING":
		vault.session.advance()
	assert_ne(vault.refresh(1,100),OK)
	assert_ne(vault.accept(0),OK)
	vault = _load()
	assert_eq(vault.refresh(1,100),OK)
	assert_eq(vault.finish(),OK)
	assert_eq(slots.store.data.state.board.used,2)
	assert_eq(slots.store.data.state.profile.gold,80)


func test_crossing_heat_threshold_keeps_common_offers_and_quota() -> void:
	var vault := _load()
	assert_eq(vault.refresh(0,100),OK)
	assert_eq(vault.finish(),OK)
	var original: Dictionary = slots.store.data.state.board
	for heat in [74,75]:
		var next := slots.store.snapshot()
		next.state.profile.heat = heat
		assert_eq(slots.store.commit(next.ledger.seq+1,{"heat":heat},next,{}),OK)
		vault = _load()
		if is_failing():
			return
		var b: Dictionary = slots.store.data.state.board
		assert_eq(b.cards.size(),4 if heat == 74 else 3)
		assert_eq(b.used,1)
		assert_eq(b.generation,original.generation)
		assert_eq(b.history.size(),original.history.size())
		for i in 3:
			assert_eq(b.cards[i].signature,original.cards[i].signature)
	assert_eq(vault.accept(0),OK)
