extends GutTest

const Slots = preload("res://core/offline/slots.gd")
const Vault = preload("res://solver/board_vault.gd")
const INPUT := {"profile_seed":41,"generation":0,"office_ii":false,"deadline_min":3840}
var slots: Slots


func before_each() -> void:
	slots = Slots.new(null)
	slots.root = "user://ll_levels/offer_preview/test_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	assert_eq(slots.open(0),OK)
	var next := slots.store.snapshot()
	assert_true(Slots.Store.Player.create(next.state,"Runa",2,0))
	next.state.trained = true
	Slots.Store.Player.reward(next.state,0,100)
	next.state.profile.heat = 75
	assert_eq(slots.store.commit(1,{"setup":true},next,{}),OK)
	var vault := Vault.new(slots.store)
	assert_eq(vault.begin(INPUT),OK)
	assert_eq(vault.finish(),OK)
	assert_eq(vault.accept(0),OK)


func after_each() -> void:
	Slots.Disk.purge(slots.root)


func _resume() -> Vault:
	assert_eq(slots.open(0),OK)
	var vault := Vault.new(slots.store)
	assert_eq(vault.resume(),OK)
	assert_eq(vault.finish(),OK)
	return vault


func test_publish_reward_clock_and_next_board_once() -> void:
	var vault := _resume()
	var id: String = vault.active.id
	assert_eq(vault.execute_preview(id),OK)
	var reward: Array = vault.active.offer.price.reward
	var rev := slots.store.rev
	vault.execution.run.code = "NO_PLAN"
	assert_eq(vault.close_preview(id),OK)
	assert_eq(slots.store.rev,rev)
	assert_eq(vault.finish(),OK)
	assert_eq(slots.store.rev,rev+1)
	var s: Dictionary = slots.store.data.state
	assert_eq(s.minute,3120)
	assert_eq(s.fatigue,22)
	assert_eq(s.profile.gold,90+reward[0])
	assert_eq(s.profile.xp,reward[1])
	assert_eq(s.profile.reputation,100+reward[2])
	assert_eq(s.profile.heat,64)
	assert_eq(s.billing.minutes,720)
	assert_true(s.board.closed.has(id))
	assert_eq(s.board.generation,"1")
	assert_eq(s.board.minute,3120)
	assert_eq(s.board.cards.size(),4)
	assert_eq(s.board.accepted,1)
	assert_eq(s.billing.entries.get(id,{}).get("reason"),"done")
	var restored := _resume()
	assert_ne(restored.close_preview(id),OK)
	assert_eq(slots.store.rev,rev+1)
	assert_eq_deep(slots.store.data.state,s)


func test_close_interrupted_or_lost_and_parallel_writer() -> void:
	var vault := _resume()
	var id: String = vault.active.id
	assert_eq(vault.execute_preview(id),OK)
	var before := slots.store.snapshot()
	for cut in ["before","state","visits","ledger","manifest","previous"]:
		slots.store.cut = cut
		assert_eq(vault.close_preview(id),OK)
		assert_ne(vault.finish(),OK,cut)
		vault = _resume()
		assert_eq_deep(slots.store.snapshot(),before)
		assert_eq(vault.execution.contract,id)
	var stale := _resume()
	assert_eq(stale.close_preview(id),OK)
	vault = _resume()
	slots.store.cut = "response"
	assert_eq(vault.close_preview(id),OK)
	assert_ne(vault.finish(),OK)
	assert_eq(stale.finish(),ERR_BUSY)
	vault = _resume()
	assert_ne(vault.close_preview(id),OK)
	assert_eq(slots.store.data.state.profile.gold,155)
	assert_eq(slots.store.data.state.minute,3120)
	assert_eq(slots.store.data.state.billing.entries.size(),1)
	assert_eq(slots.store.rev,before.base.rev+1)


func test_change_after_execution_cannot_settle_from_stale_clock() -> void:
	var vault := _resume()
	assert_eq(vault.execute_preview(vault.active.id),OK)
	var next := slots.store.snapshot()
	next.state.minute += 1
	assert_eq(slots.store.commit(next.ledger.seq+1,{"advance":true},next,{}),OK)
	vault = _resume()
	assert_eq(vault.close_preview(vault.active.id),ERR_INVALID_DATA)
	assert_true(slots.store.data.state.billing.entries.is_empty())


func test_saved_interruption_closes_with_protection_without_capture() -> void:
	var vault := _resume()
	var next := slots.store.snapshot()
	var a: Dictionary = next.state.board.active
	var report := Vault.Signed.resolve(next.state,vault.active.world)
	# Kontrolowana końcówka okna w drodze do celu. Format raportu z PR 19.
	report.run.code = "TIME_WINDOW"
	report.run.steps = [["ENTER",0,0],["STOP",0,1800]]
	var receipt := {"signed_visit":a.id,"report":report,"checksum":Slots.Disk.hash_of([a,report])}
	assert_eq(slots.store.commit(next.ledger.seq+1,Vault.Signed.request(a.id),next,receipt),OK)
	vault = _resume()
	assert_eq(vault.close_preview(a.id),OK)
	assert_eq(vault.finish(),OK)
	var state: Dictionary = slots.store.data.state
	assert_eq(state.profile.gold,90)
	assert_eq(state.profile.reputation,99)
	assert_eq(state.profile.heat,75)
	assert_eq(state.fatigue,26)
	assert_eq(state.billing.losses,1)
	assert_eq(state.billing.entries[a.id].reason,"escape")
	assert_eq(state.billing.entries[a.id].fine,0)
	assert_eq(state.billing.entries[a.id].loot,"lost")
	assert_false(state.hero.awards.has(a.id))
	assert_eq(state.board.cards.size(),3)


func test_cancel_next_board_does_not_publish_partial_settlement() -> void:
	var vault := _resume()
	var id: String = vault.active.id
	assert_eq(vault.execute_preview(id),OK)
	var before := slots.store.snapshot()
	assert_eq(vault.close_preview(id),OK)
	vault.session.cancel()
	assert_ne(vault.finish(),OK)
	vault = _resume()
	assert_eq_deep(slots.store.snapshot(),before)
	assert_eq(vault.execution.contract,id)
