extends GutTest

const Slots = preload("res://core/offline/slots.gd")
const Board = preload("res://core/offline/player_board.gd")
const Api = preload("res://core/offline/player_contract.gd")
var slots: Slots


func before_each() -> void:
	slots = Slots.new(null)
	slots.root = "user://visit_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	assert_eq(slots.open(0),OK)
	var next := slots.store.snapshot()
	assert_true(Slots.Store.Player.create(next.state,"Runa",2,0))
	next.state.trained = true
	Slots.Store.Player.reward(next.state,0,100)
	assert_eq(slots.store.commit(1,{"setup":true},next,{}),OK)
	assert_eq(Board.open(slots.store),OK)


func after_each() -> void:
	Slots.Disk.purge(slots.root)


func test_third_card_keeps_its_owner_and_pays_once_after_restart() -> void:
	var store := slots.store
	var cards: Array = store.data.state.board.cards
	assert_eq(cards[0].price.kind,"theft")
	assert_eq(cards[2].price.kind,"recovery")
	assert_eq(cards[2].price.reward,[65,46,10])
	if cards[2].price.kind != "recovery":
		return
	var item: Dictionary = cards[2].item
	assert_eq(item.condition,"intact")
	assert_eq(Api.sign_offer(store,store.token(),2),OK)
	var id: String = store.data.state.board.active.id
	var trial := Api.Visit.forecast(store.data.state)
	assert_eq(trial.item,item)
	assert_eq(Api.save_route(store,store.token(),id,trial.entry,[]),OK)
	assert_eq(slots.open(0),OK)
	store = slots.store
	assert_eq(Api.launch(store,store.token(),id),OK)
	var r: Dictionary = store.data.state.theft.report
	assert_eq(r.item.handover,{"owner":item.owner,"id":item.id,"condition":"intact"})
	assert_eq(Api.Settlement.Stages.report(r),100)
	assert_eq(slots.open(0),OK)
	store = slots.store
	Api.Clock.finish(id)
	store.cut = "manifest"
	assert_ne(Api.reveal(store,store.token(),id),OK)
	assert_eq(slots.open(0),OK)
	store = slots.store
	assert_eq(Api.reveal(store,store.token(),id),OK)
	assert_eq(slots.open(0),OK)
	store = slots.store
	var entry: Dictionary = store.data.state.billing.entries[id]
	assert_eq(entry.report,r)
	assert_eq(entry.after.slice(0,3),[155,46,110])
	assert_eq(entry.finish-entry.start,2160)
	assert_eq(Api.reveal(store,store.token(),id),ERR_BUSY)


func test_resealed_wrong_return_or_damaged_original_cannot_pay() -> void:
	var store := slots.store
	assert_eq(Api.sign_offer(store,store.token(),2),OK)
	var id: String = store.data.state.board.active.id
	assert_eq(Api.launch(store,store.token(),id),OK)
	Api.Clock.finish(id)
	assert_has(store.data.state.theft.report.item,"handover")
	if not store.data.state.theft.report.item.has("handover"):
		return
	for change in ["owner","id","condition","pickup","absent","reward"]:
		var save := store.snapshot()
		var s: Dictionary = save.state
		var r: Dictionary = s.theft.report
		match change:
			"absent": r.item.erase("handover")
			"pickup": r.item.taken_condition = "damaged"
			"reward":
				s.board.active.offer.price.reward[0] += 100
				s.board.cards[2].price.reward[0] = s.board.active.offer.price.reward[0]
			_: r.item.handover[change] = "wrong"
		s.theft.checksum = Slots.Disk.hash_of([s.board.active.digest,r])
		assert_false(store._valid(save),change)
		var before := s.duplicate(true)
		assert_false(Api.Settlement.apply(s,r,store.id),change)
		assert_true(s == before)


func test_legacy_third_card_keeps_theft_until_replaced() -> void:
	var store := slots.store
	var save := store.snapshot()
	var s: Dictionary = save.state
	var c: Dictionary = s.board.cards[2]
	c.price = Board.Offers.Price.contract(s,1,0,2880,true,"theft")
	c.item = Api.Visit.Item.for_card(c,s.board.seed)
	var fourth: Dictionary = s.board.cards[3]
	fourth.price = Board.Offers.Price.contract(s,fourth.k,0,Board.Offers.DURATION,true,"theft")
	fourth.item = Api.Visit.Item.for_card(fourth,s.board.seed)
	assert_eq(store.commit(save.ledger.seq+1,{"legacy":true},save,{}),OK)
	var manifest: Dictionary = store._current.duplicate(true)
	manifest.offer_schema = 4
	assert_eq(store.disk.replace(store.path+"/current.json",JSON.stringify(Slots.Disk.seal(manifest))),OK)
	assert_eq(slots.open(0),OK)
	store = slots.store
	assert_eq(Board.open(store),OK)
	assert_eq(store.data.state.board.cards[2],c)
	assert_eq(Api.sign_offer(store,store.token(),2),OK)
	var id: String = store.data.state.board.active.id
	assert_eq(Api.launch(store,store.token(),id),OK)
	Api.Clock.finish(id)
	assert_eq(Api.reveal(store,store.token(),id),OK)
	var entry: Dictionary = store.data.state.billing.entries[id]
	assert_eq(entry.after.slice(0,3),[155,42,108])
	assert_false(entry.report.item.has("owner"))
	assert_eq(store.data.state.board.cards[2].price.kind,"recovery")
	assert_eq(store._current.offer_schema,6)


func test_abandonment_does_not_deliver_or_reward_and_refresh_keeps_the_owner() -> void:
	var store := slots.store
	var save := store.snapshot()
	save.state.hero.trust.Maurycy = 80
	assert_eq(store.commit(save.ledger.seq+1,{"trust":true},save,{}),OK)
	var item: Dictionary = store.data.state.board.cards[2].item
	assert_eq(Board.refresh(store,store.token(),2),OK)
	assert_eq(store.data.state.board.cards[2].item,item)
	assert_eq(Api.sign_offer(store,store.token(),2),OK)
	var id: String = store.data.state.board.active.id
	var gold: int = store.data.state.profile.gold
	assert_eq(Api.abandon(store,store.token(),id),OK)
	assert_eq(store.data.state.profile.gold,gold)
	assert_false(store.data.state.billing.entries[id].has("report"))
	assert_false(store.data.state.hero.awards.has(id))


func test_k1_rejects_a_forged_rank_bonus_in_both_copies_of_the_price() -> void:
	var store := slots.store
	assert_eq(Api.sign_offer(store,store.token(),2),OK)
	var id: String = store.data.state.board.active.id
	assert_eq(Api.launch(store,store.token(),id),OK)
	Api.Clock.finish(id)
	for legacy in [false,true]:
		var save := store.snapshot()
		var s: Dictionary = save.state
		if legacy:
			s.board.erase("pricing")
		for c: Dictionary in [s.board.active.offer,s.board.cards[2]]:
			c.price.cap_bonus = true
			c.price.reward[2] = 12
		assert_false(store._valid(save))
		var before := s.duplicate(true)
		assert_false(Api.Settlement.apply(s,s.theft.report,store.id))
		assert_eq(s.profile.reputation,before.profile.reputation)


func test_real_cap_bonus_survives_rank_change_but_a_forged_discount_does_not() -> void:
	var store := slots.store
	var save := store.snapshot()
	Slots.Store.Player.reward(save.state,Slots.Store.Player.threshold(10),0)
	assert_eq(store.commit(save.ledger.seq+1,{"advance":true},save,{}),OK)
	assert_eq(Board.open(store),OK)
	save = store.snapshot()
	var s: Dictionary = save.state
	var card: Dictionary = s.board.cards[2]
	assert_eq(card.k,5)
	assert_true(card.price.cap_bonus)
	assert_true(card.price.low)
	Slots.Store.Player.reward(s,0,1500)
	assert_gt(s.hero.guild,s.board.pricing.guild)
	assert_true(store._valid(save))
	var old := save.duplicate(true)
	old.state.board.erase("pricing")
	assert_true(store._valid(old))
	card.price.low = false
	card.price.reward[0] = 165
	assert_false(store._valid(save))
	card.price.low = true
	card.price.reward[0] = 99
	s.board.pricing.guild = s.hero.guild
	assert_false(store._valid(save))
