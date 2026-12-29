extends GutTest

const Slots = preload("res://core/offline/slots.gd")
const Board = preload("res://core/offline/player_board.gd")
const Api = preload("res://core/offline/player_contract.gd")
var slots: Slots


func before_each() -> void:
	slots = Slots.new(null)
	slots.root = "user://signed_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	assert_eq(slots.open(0),OK)
	var next := slots.store.snapshot()
	assert_true(Slots.Store.Player.create(next.state,"Runa",2,0))
	next.state.trained = true
	Slots.Store.Player.reward(next.state,0,100)
	assert_eq(slots.store.commit(1,{"setup":true},next,{}),OK)
	assert_eq(Board.open(slots.store),OK)


func after_each() -> void:
	Slots.Disk.purge(slots.root)


func test_sign_restart_and_abandon_once() -> void:
	var store := slots.store
	var old := store.snapshot()
	assert_eq(Api.sign_offer(store,old.base,0),OK)
	var signed := store.snapshot()
	assert_true(signed.state.board.has("active"))
	if not signed.state.board.has("active"):
		return
	var a: Dictionary = signed.state.board.active
	assert_eq(a.offer,old.state.board.cards[0])
	assert_eq(a.entry,a.start+720)
	assert_eq(a.deadline,a.start+2880)
	assert_eq(signed.state.billing.accepted_random,1)
	assert_eq(slots.open(0),OK)
	store = slots.store
	assert_eq_deep(store.snapshot(),signed)
	assert_eq(Api.sign_offer(store,old.base,0),ERR_BUSY)
	assert_eq(Board.open(store),ERR_BUSY)
	assert_eq(Api.abandon(store,signed.base,a.id),OK)
	assert_ne(Api.abandon(store,signed.base,a.id),OK)
	var s: Dictionary = store.data.state
	assert_false(s.board.has("active"))
	assert_eq(s.profile.reputation,100-a.offer.price.limited.abandon)
	assert_eq(s.profile.gold,90)
	assert_eq(s.board.used,0)
	assert_eq(s.board.generation,"1")
	assert_true(s.board.history.back().automatic)
	assert_eq(s.billing.accepted_random,1)


func test_interruptions_and_other_writers_cannot_double_close() -> void:
	var store := slots.store
	var before := store.snapshot()
	store.cut = "manifest"
	assert_ne(Api.sign_offer(store,before.base,0),OK)
	assert_eq(slots.open(0),OK)
	store = slots.store
	assert_eq_deep(store.snapshot(),before)
	assert_eq(Api.sign_offer(store,before.base,0),OK)
	var signed := store.snapshot()
	var id: String = signed.state.board.active.id
	assert_eq(Api.abandon(store,signed.base,id+"x"),ERR_BUSY)
	store.cut = "manifest"
	assert_ne(Api.abandon(store,signed.base,id),OK)
	assert_eq(slots.open(0),OK)
	assert_eq_deep(slots.store.snapshot(),signed)
	assert_eq(Api.abandon(slots.store,signed.base,id),OK)
	assert_eq(Api.abandon(store,signed.base,id),ERR_BUSY)
	assert_eq(slots.open(0),OK)
	assert_eq(slots.store.data.state.billing.entries.size(),1)


func test_four_signatures_keep_daily_limit_and_use_protection_only_once_each() -> void:
	var store := slots.store
	for i in 3:
		assert_eq(Board.refresh(store,store.token()),OK)
	for i in 4:
		assert_eq(Api.sign_offer(store,store.token(),0),OK)
		var a: Dictionary = store.data.state.board.active
		assert_eq(a.protected,i < 3)
		var before: int = store.data.state.profile.reputation
		assert_eq(Api.abandon(store,store.token(),a.id),OK)
		assert_eq(store.data.state.profile.reputation,before-(1 if i < 3 else 3))
		assert_eq(store.data.state.board.accepted,i+1)
		assert_eq(store.data.state.board.used,3)
		assert_eq(store.data.state.profile.gold,30)
		assert_eq(store.data.state.board.generation,str(i+4))
		assert_eq(store.data.state.board.history.back().paid,0)
		assert_eq(Board.refresh(store,store.token()),ERR_UNAVAILABLE)


func test_storm_is_free_and_replaced_after_closure() -> void:
	var store := slots.store
	var next := store.snapshot()
	next.state.billing = {"entries":{},"minutes":0,"losses":5}
	next.state.profile.gold = 0
	assert_eq(store.commit(next.ledger.seq+1,{"storm":true},next,{}),OK)
	assert_eq(Board.open(store),OK)
	assert_eq(Api.sign_offer(store,store.token(),0),OK)
	var a: Dictionary = store.data.state.board.active
	assert_eq(a.offer.storm,5)
	assert_eq(Api.abandon(store,store.token(),a.id),OK)
	var s: Dictionary = store.data.state
	assert_eq(s.profile.reputation,100)
	assert_eq(s.billing.entries[a.id].reason,"waived")
	assert_eq(s.billing.losses,5)
	assert_ne(s.board.cards[0].signature,a.offer.signature)
	assert_eq(s.board.used,0)


func test_reject_stale_price_and_untrained_profile() -> void:
	var store := slots.store
	var next := store.snapshot()
	next.state.profile.gold = 2
	assert_eq(store.commit(next.ledger.seq+1,{"spent":true},next,{}),OK)
	assert_eq(Api.sign_offer(store,store.token(),0),ERR_BUSY)
	next = store.snapshot()
	next.state.trained = false
	assert_eq(store.commit(next.ledger.seq+1,{"gate":false},next,{}),OK)
	assert_eq(Api.sign_offer(store,store.token(),0),ERR_UNAUTHORIZED)
	assert_eq(store.data.state.board.accepted,0)


func test_frozen_market_keeps_visit_day_and_rejects_mismatched_map() -> void:
	var store := slots.store
	var index := 2
	for card: Dictionary in store.data.state.board.cards:
		if card.family == "market":
			index = card.slot
	assert_eq(Api.sign_offer(store,store.token(),index),OK)
	var s: Dictionary = store.snapshot().state
	var a: Dictionary = s.board.active
	assert_eq(a.offer.family,"market")
	var w: Dictionary = Marshalls.base64_to_variant(a.world,false)
	assert_eq(w.day,a.entry/1440+1)
	assert_eq(w.map.signature,a.offer.signature)
	assert_eq(w.facts.size(),1)
	assert_eq(w.facts[0].from,a.entry)
	w.map.signature = "other".sha256_text()
	a.world = Marshalls.variant_to_base64(w,false)
	a.digest = a.world.sha256_text()
	assert_false(Board.Store.BoardRecord.valid(s,store.id))


func test_catalog_upgrade_preserves_signed_world_and_daily_usage() -> void:
	var store := slots.store
	assert_eq(Board.refresh(store,store.token()),OK)
	assert_eq(Api.sign_offer(store,store.token(),0),OK)
	var next := store.snapshot()
	var a: Dictionary = next.state.board.active
	next.state.board.catalog = "previous".sha256_text()
	assert_eq(store.commit(next.ledger.seq+1,{"upgrade":true},next,{}),OK)
	assert_eq(slots.open(0),OK)
	store = slots.store
	assert_eq_deep(store.data.state.board.active,a)
	assert_eq(Api.abandon(store,store.token(),a.id),OK)
	assert_eq(store.data.state.board.catalog,Board.Catalog.CHECKSUM)
	assert_eq(store.data.state.board.used,1)
	assert_eq(store.data.state.profile.gold,70)


func test_no_new_board_after_last_start_but_contract_can_close() -> void:
	var store := slots.store
	var next := store.snapshot()
	next.state.minute = 9999*1440-2161
	assert_eq(store.commit(next.ledger.seq+1,{"last":true},next,{}),OK)
	assert_eq(Api.sign_offer(store,store.token(),0),OK)
	next = store.snapshot()
	next.state.minute += 1
	assert_eq(store.commit(next.ledger.seq+1,{"later":true},next,{}),OK)
	var id: String = next.state.board.active.id
	assert_eq(Api.abandon(store,store.token(),id),OK)
	assert_eq(slots.open(0),OK)
	assert_false(slots.store.data.state.board.has("active"))
	assert_true(slots.store.data.state.billing.entries.has(id))
	assert_eq(Board.open(slots.store),ERR_UNAVAILABLE)


func test_selected_map_is_deterministic_and_k4_excludes_signing_in_both_directions() -> void:
	var store := slots.store
	var before := store.snapshot()
	var card: Dictionary = before.state.board.cards[0]
	var world := Api._world(before.state,card)
	assert_false(world.is_empty())
	assert_eq_deep(Api._world(before.state,card),world)
	assert_eq_deep(store.snapshot(),before)
	var contract = Slots.Store.Player.Contract
	var next := store.snapshot()
	assert_true(contract.apply(next.state,"accept",contract.TERMS.version,"k4"))
	assert_eq(store.commit(next.ledger.seq+1,{"start":"k4"},next,{}),OK)
	assert_eq(Api.sign_offer(store,store.token(),0),ERR_BUSY)
	next = store.snapshot()
	assert_true(contract.apply(next.state,"abandon","k4",""))
	assert_eq(store.commit(next.ledger.seq+1,{"end":"k4"},next,{}),OK)
	assert_eq(Api.sign_offer(store,store.token(),0),OK)
	var state: Dictionary = store.snapshot().state
	state.erase("contract")
	assert_false(contract.apply(state,"accept",contract.TERMS.version,"other"))


func test_frozen_world_rejects_resealed_structural_damage() -> void:
	var store := slots.store
	assert_eq(Api.sign_offer(store,store.token(),0),OK)
	for field in ["rooms","objects","staff","tile","client","gate"]:
		var s: Dictionary = store.snapshot().state
		var a: Dictionary = s.board.active
		var w: Dictionary = Marshalls.base64_to_variant(a.world,false)
		match field:
			"rooms": w.map.rooms.clear()
			"objects": w.objects.clear()
			"staff": w.staff = [null]
			"tile": w.map.rooms[w.map.target].rows[0] = "............"
			"client": w.client.entries.append(w.map.hidden)
			"gate": w.facts[0].source = "client"
		a.world = Marshalls.variant_to_base64(w,false)
		a.digest = a.world.sha256_text()
		assert_false(Board.Store.BoardRecord.valid(s,store.id),field)
