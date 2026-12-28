extends GutTest

const Slots = preload("res://core/offline/slots.gd")
const Save = preload("res://core/save_service.gd")
const Vault = preload("res://solver/board_vault.gd")
const INPUT := {"profile_seed":41,"generation":0,"office_ii":false,"deadline_min":3840}
var source: Save
var slots: Slots


func before_each() -> void:
	source = Save.new()
	source.directory = "user://board_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	slots = Slots.new(source)
	assert_eq(slots.open(0),OK)
	var next := slots.store.snapshot()
	assert_true(Slots.Store.Player.create(next.state,"Runa",2,0))
	next.state.trained = true
	Slots.Store.Player.reward(next.state,0,100)
	next.state.profile.heat = 75
	assert_eq(slots.store.commit(1,{"setup":true},next,{}),OK)


func after_each() -> void:
	Slots.Disk.purge(source.directory)
	source.free()


func test_older_v2_is_extended_only_after_complete_publication() -> void:
	var vault := Vault.new(slots.store)
	assert_false(slots.store.data.state.has("board"))
	assert_eq(vault.begin(INPUT),OK)
	vault.advance()
	assert_false(slots.store.data.state.has("board"))
	assert_eq(vault.finish(),OK)
	if is_failing():
		return
	var saved: Dictionary = slots.store.data.state.board
	assert_eq(saved.cards.size(),3)
	assert_false(JSON.stringify(saved).contains("samples"))
	assert_eq(slots.open(0),OK)
	var loaded := Vault.new(slots.store)
	assert_eq(loaded.resume(),OK)
	assert_eq(loaded.finish(),OK)
	assert_eq(slots.store.rev,3)
	assert_eq_deep(slots.store.data.state.board,saved)
	assert_eq(loaded.session.current().cards[1].selection.candidate.world.map.signature,saved.cards[1].signature)


func test_accept_freezes_world_and_protection_across_restart_and_new_generator() -> void:
	var vault := Vault.new(slots.store)
	assert_eq(vault.begin(INPUT),OK)
	assert_eq(vault.finish(),OK)
	var card: Dictionary = vault.session.current().cards[1]
	var world: Dictionary = card.selection.candidate.world
	assert_eq(vault.accept(1),OK)
	if is_failing():
		return
	assert_ne(vault.accept(1),OK)
	var next := slots.store.snapshot()
	assert_eq(next.state.billing.accepted_random,1)
	assert_eq(next.state.board.active.deadline,3840)
	assert_true(next.state.board.active.protected)
	assert_false(Slots.Store.Player.Contract.apply(next.state,"accept","K4.1","other"))
	assert_true(Slots.Store.Player.Library.apply(next.state,"job",false))
	next.state.board.version = "old/version"
	assert_eq(slots.store.commit(next.ledger.seq+1,{"upgrade":true},next,{}),OK)
	assert_eq(slots.open(0),OK)
	var loaded := Vault.new(slots.store)
	assert_eq(loaded.resume(),OK)
	assert_eq_deep(loaded.active.world,world)
	assert_eq(loaded.active.offer.price.reward,card.price.reward)
	assert_eq(slots.store.data.state.billing.accepted_random,1)
	assert_eq(Slots.Store.Player.Library.status(slots.store.data.state,"job"),"active")
	assert_lt(JSON.stringify(slots.store.data.state).length(),Slots.Disk.LIMIT)


func test_stale_session_and_k4_block_acceptance() -> void:
	var vault := Vault.new(slots.store)
	assert_eq(vault.begin(INPUT),OK)
	assert_eq(vault.finish(),OK)
	var next := slots.store.snapshot()
	assert_true(Slots.Store.Player.Contract.apply(next.state,"accept","K4.1","other"))
	assert_eq(slots.store.commit(next.ledger.seq+1,{"other":true},next,{}),OK)
	assert_ne(vault.accept(0),OK)
	assert_eq(vault.resume(),OK)
	assert_eq(vault.finish(),OK)
	assert_ne(vault.accept(0),OK)
	assert_false(slots.store.data.state.board.has("active"))


func test_four_contracts_count_acceptance_only_and_preserve_free_refresh_usage() -> void:
	var vault := Vault.new(slots.store)
	assert_eq(vault.begin(INPUT),OK)
	assert_eq(vault.finish(),OK)
	assert_eq(vault.refresh(0,100),OK)
	assert_eq(vault.finish(),OK)
	for i in 4:
		assert_eq(vault.accept(0),OK)
		assert_eq(vault.active.protected,i < 3)
		var id: String = vault.active.id
		assert_eq(slots.open(0),OK)
		vault = Vault.new(slots.store)
		assert_eq(vault.resume(),OK)
		assert_eq(slots.store.data.state.billing.accepted_random,i+1)
		assert_eq(vault.close_preview(id),OK)
		assert_eq(vault.finish(),OK)
		assert_ne(vault.close_preview(id),OK)
		assert_eq(slots.store.data.state.board.used,1)
		assert_eq(slots.store.data.state.board.generation,str(i+2))


func test_cannot_restore_changed_catalog_or_publish_tampered_signature() -> void:
	var vault := Vault.new(slots.store)
	assert_eq(vault.begin(INPUT),OK)
	assert_eq(vault.finish(),OK)
	var next := slots.store.snapshot()
	next.state.board.cards[0].signature = "a".repeat(64)
	assert_ne(slots.store.commit(3,{"bad":1},next,{}),OK)
	next = slots.store.snapshot()
	next.state.board.version = "new/version"
	assert_eq(slots.store.commit(3,{"upgrade":1},next,{}),OK)
	assert_eq(vault.resume(),ERR_UNAVAILABLE)
	assert_eq(vault.begin(INPUT),ERR_ALREADY_EXISTS)
	assert_eq(slots.store.rev,4)


func test_later_acceptance_uses_new_clock_and_wallet_without_new_layout() -> void:
	var vault := Vault.new(slots.store)
	assert_eq(vault.begin(INPUT),OK)
	assert_eq(vault.finish(),OK)
	var next := slots.store.snapshot()
	var signature: String = next.state.board.cards[0].signature
	next.state.minute += 1440
	next.state.profile.gold = 0
	assert_eq(slots.store.commit(3,{"clock":true},next,{}),OK)
	assert_ne(vault.accept(0),OK)
	assert_eq(vault.resume(),OK)
	assert_eq(vault.finish(),OK)
	assert_eq(vault.accept(0),OK)
	assert_eq(vault.active.offer.signature,signature)
	assert_eq(vault.active.offer.price.caught.fine,0)
	assert_eq(vault.active.deadline,5280)
	assert_eq(vault.active.start,2400)


func test_missing_training_and_forged_active_terms_are_rejected() -> void:
	var vault := Vault.new(slots.store)
	var next := slots.store.snapshot()
	next.state.trained = false
	assert_eq(slots.store.commit(2,{"training":false},next,{}),OK)
	assert_eq(vault.begin(INPUT),ERR_UNAUTHORIZED)
	next = slots.store.snapshot()
	next.state.trained = true
	assert_eq(slots.store.commit(3,{"training":true},next,{}),OK)
	assert_eq(vault.begin(INPUT),OK)
	assert_eq(vault.finish(),OK)
	assert_eq(vault.accept(2),OK)
	for key in ["protected","deadline","world","slot"]:
		next = slots.store.snapshot()
		next.state.board.active[key] = {"protected":false,"deadline":1,"world":"bad","slot":0}[key]
		assert_eq(slots.store.commit(6,{"invalid":key},next,{}),ERR_INVALID_DATA)
	assert_eq(slots.open(0),OK)
	assert_eq(slots.store.data.state.board.active.slot,2)


func test_last_generation_cannot_sign() -> void:
	var vault := Vault.new(slots.store)
	var input := INPUT.duplicate()
	input.generation = Vault.Session.MAX_GENERATION
	assert_eq(vault.begin(input),OK)
	assert_eq(vault.finish(),OK)
	assert_ne(vault.accept(0),OK)
	assert_false(slots.store.data.state.board.has("active"))


func test_legacy_signed_last_generation_recovers_after_restart() -> void:
	var vault := Vault.new(slots.store)
	assert_eq(vault.begin(INPUT),OK)
	assert_eq(vault.finish(),OK)
	assert_eq(vault.accept(0),OK)
	var next := slots.store.snapshot()
	next.state.board.generation = str(Vault.Session.MAX_GENERATION)
	next.state.board.history.back().generation = next.state.board.generation
	assert_eq(slots.store.commit(next.ledger.seq+1,{"legacy":true},next,{}),OK)
	assert_eq(slots.open(0),OK)
	vault = Vault.new(slots.store)
	assert_eq(vault.resume(),OK)
	var id: String = vault.active.id
	assert_eq(vault.close_preview(id),OK)
	assert_eq(vault.finish(),OK)
	assert_eq(slots.open(0),OK)
	assert_false(slots.store.data.state.board.has("active"))
	assert_true(slots.store.data.state.board.closed.has(id))
