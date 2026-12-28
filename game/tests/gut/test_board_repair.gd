extends GutTest

const Slots = preload("res://core/offline/slots.gd")
const Vault = preload("res://solver/board_vault.gd")
const Player = Slots.Store.Player
var slots: Slots


func before_each() -> void:
	slots = Slots.new(null)
	slots.root = "user://repair_%d_%d/v2" % [OS.get_process_id(),Time.get_ticks_usec()]
	assert_eq(slots.open(0),OK)
	var next := slots.store.snapshot()
	next.state.profile.merge({"gold":300,"level":2,"heat":75},true)
	assert_true(Player.create(next.state,"Runa",2,0))
	next.state.trained = true
	assert_eq(slots.store.commit(1,{"start":true},next,{}),OK)
	var vault := Vault.new(slots.store)
	assert_eq(vault.begin({"profile_seed":41,"generation":0,"office_ii":false,"deadline_min":3840}),OK)
	assert_eq(vault.finish(),OK)


func after_each() -> void:
	Slots.Disk.purge(slots.root.get_base_dir())


func _resume() -> Vault:
	assert_eq(slots.open(0),OK)
	var vault := Vault.new(slots.store)
	assert_eq(vault.resume(),OK)
	assert_eq(vault.finish(),OK)
	return vault


func _losses(count: int) -> void:
	var next := slots.store.snapshot()
	next.state.billing = {"entries":{},"minutes":0,"losses":count}
	assert_eq(slots.store.commit(next.ledger.seq+1,{"losses":count},next,{}),OK)


func test_legacy_board_repairs_only_help_slot_once_and_keeps_quota() -> void:
	var vault := _resume()
	assert_eq(vault.refresh(0,100),OK)
	assert_eq(vault.finish(),OK)
	var next := slots.store.snapshot()
	next.state.board.erase("replacements")
	assert_eq(slots.store.commit(next.ledger.seq+1,{"legacy":true},next,{}),OK)
	var previous := slots.store.rev
	_resume()
	assert_eq(slots.store.rev,previous)
	var old: Dictionary = slots.store.data.state.board
	_losses(3)
	_resume()
	if is_failing():
		return
	var b: Dictionary = slots.store.data.state.board
	assert_eq(b.get("replacements"),[1,0,0,0,0,0])
	assert_eq(b.cards[0].role,"storm")
	assert_ne(b.cards[0].quest_seed,old.cards[0].quest_seed)
	assert_eq_deep(b.cards.slice(1),old.cards.slice(1))
	assert_eq(b.used,1)
	assert_eq(b.generation,"1")
	assert_eq(b.history.size(),2)
	assert_eq(slots.store.data.state.profile.gold,300)
	previous = slots.store.rev
	vault = _resume()
	assert_eq(slots.store.rev,previous)
	assert_eq(vault.refresh(1,100),OK)
	assert_eq(vault.finish(),OK)
	assert_eq(slots.store.data.state.board.cards[0].quest_seed,b.cards[0].quest_seed)
	assert_eq(slots.store.data.state.profile.gold,260)
	_resume()


func test_failed_commit_and_lost_response_do_not_double_replace() -> void:
	_losses(5)
	var before := slots.store.snapshot()
	var expected := {}
	for cut in ["manifest","response"]:
		assert_eq(slots.open(0),OK)
		var vault := Vault.new(slots.store)
		slots.store.cut = cut
		assert_eq(vault.resume(),OK)
		var session := vault.session
		assert_ne(vault.finish(),OK)
		if session.result.code != "BOARD_READY":
			fail_test("Repair failed before commit")
			return
		var candidate := session.checkpoint(slots.store.id)
		if cut == "manifest":
			expected = candidate
			assert_eq(slots.open(0),OK)
			assert_eq_deep(slots.store.snapshot(),before)
		else:
			assert_eq_deep(candidate,expected)
	_resume()
	assert_eq_deep(slots.store.data.state.board,expected)
	assert_eq(slots.store.data.ledger.seq,before.ledger.seq+1)


func test_active_world_is_immutable_when_help_becomes_available() -> void:
	var vault := _resume()
	assert_eq(vault.accept(0),OK)
	var original := vault.active
	var next := slots.store.snapshot()
	next.state.billing.losses = 4
	assert_eq(slots.store.commit(next.ledger.seq+1,{"later":true},next,{}),OK)
	assert_eq_deep(_resume().active,original)


func test_unavailable_visit_requests_reserve_without_changing_last_publication() -> void:
	var next := slots.store.snapshot()
	next.state.minute = 9998*1440
	assert_eq(slots.store.commit(next.ledger.seq+1,{"clock":true},next,{}),OK)
	var before := slots.store.snapshot()
	var vault := Vault.new(slots.store)
	assert_eq(vault.resume(),OK)
	var session := vault.session
	assert_eq(vault.finish(),ERR_UNAVAILABLE)
	assert_false(vault.reserve.is_empty())
	if is_failing():
		return
	assert_eq(session.result.failed.attempts.size(),8)
	assert_eq(vault.reserve.slot,2)
	assert_eq(vault.reserve.role,"alternative")
	assert_eq(vault.reserve.family,before.state.board.cards[2].family)
	assert_eq(vault.reserve.quest_seed,session.result.failed.quest_seed)
	assert_true(session.result.cards.is_empty())
	assert_eq(slots.open(0),OK)
	assert_eq_deep(slots.store.snapshot(),before)
	assert_ne(vault.accept(0),OK)


func test_invalid_counter_and_forged_seed_cannot_force_a_replacement() -> void:
	var old := slots.store.snapshot()
	for bad in [[1],[-1,0,0,0,0,0],[true,0,0,0,0,0]]:
		var next := old.duplicate(true)
		next.state.board.replacements = bad
		assert_eq(slots.store.commit(next.ledger.seq+1,{"bad":bad},next,{}),ERR_INVALID_DATA)
	old.state.board.cards[0].quest_seed = "a".repeat(64)
	assert_eq(slots.store.commit(old.ledger.seq+1,{"forged":true},old,{}),OK)
	var vault := Vault.new(slots.store)
	assert_eq(vault.resume(),OK)
	assert_ne(vault.finish(),OK)
	assert_true(vault.reserve.is_empty())
	assert_eq(slots.store.data.state.board.cards[0].quest_seed,"a".repeat(64))


func _heat(value: int) -> Vault:
	var next := slots.store.snapshot()
	next.state.profile.heat = value
	assert_eq(slots.store.commit(next.ledger.seq+1,{"heat":value},next,{}),OK)
	return _resume()


func test_pinned_challenge_survives_heat_limit_and_restart() -> void:
	var vault := _heat(74)
	assert_eq(vault.refresh(0,100,3),OK)
	assert_eq(vault.finish(),OK)
	var old: Dictionary = slots.store.data.state.board
	assert_eq(old.cards[3].generation,"0")
	vault = _heat(75)
	assert_eq(vault.session.current().cards.size(),3)
	assert_eq(vault.accept(3),ERR_INVALID_PARAMETER)
	_resume()
	_heat(74)
	var restored: Dictionary = slots.store.data.state.board
	assert_eq_deep(restored.cards,old.cards)
	assert_eq(restored.used,1)
	assert_eq(restored.generation,"1")


func test_role_corruption_is_rejected_before_publication() -> void:
	var before := slots.store.snapshot()
	for pair: Array in [[0,"unknown"],[1,"easy"],[2,"guild_bonus"]]:
		var next := before.duplicate(true)
		next.state.board.cards[pair[0]].role = pair[1]
		assert_eq(slots.store.commit(next.ledger.seq+1,{"bad_role":pair},next,{}),ERR_INVALID_DATA)
		var session := Vault.Session.new({"generation":0,"profile_seed":41,"office_ii":false,
			"deadline_min":3840},next.state)
		session.restore(next.state.board)
		assert_eq(session.result.code,"INVALID_KEEP")
	assert_eq_deep(slots.store.snapshot(),before)


func test_stale_reserve_is_discarded_after_another_writer_commits() -> void:
	var next := slots.store.snapshot()
	next.state.minute = 9998*1440
	assert_eq(slots.store.commit(next.ledger.seq+1,{"late":true},next,{}),OK)
	var vault := Vault.new(slots.store)
	assert_eq(vault.resume(),OK)
	var session := vault.session
	vault.advance()
	assert_eq(slots.open(0),OK)
	next = slots.store.snapshot()
	next.state.profile.heat = 74
	assert_eq(slots.store.commit(next.ledger.seq+1,{"heat":74},next,{}),OK)
	assert_eq(vault.finish(),ERR_BUSY)
	assert_eq(session.result.code,"RESERVE_REQUIRED")
	assert_true(vault.reserve.is_empty())


func test_hidden_card_is_validated_and_expires_on_new_generation() -> void:
	_heat(74)
	var vault := _heat(75)
	var before := slots.store.snapshot()
	assert_eq(before.state.board.get("hidden",[]).size(),1)
	if is_failing():
		return
	for patch: Dictionary in [{"role":"unknown"},{"slot":4},{"role":"office_bonus","slot":5}]:
		var next := before.duplicate(true)
		next.state.board.hidden[0].merge(patch,true)
		assert_eq(slots.store.commit(next.ledger.seq+1,{"bad_hidden":patch},next,{}),ERR_INVALID_DATA)
	assert_eq(vault.refresh(0,100),OK)
	assert_eq(vault.finish(),OK)
	assert_false(slots.store.data.state.board.has("hidden"))
	_heat(74)
	assert_eq(slots.store.data.state.board.cards[3].generation,"1")
