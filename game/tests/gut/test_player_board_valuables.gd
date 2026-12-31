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


func test_challenge_is_valuables_and_restarts_pay_once() -> void:
	var store := slots.store
	var card: Dictionary = store.data.state.board.cards[3]
	assert_eq(card.price.kind,"valuables")
	if card.price.kind != "valuables":
		return
	assert_eq(card.price.reward[0],(40+25*card.k)*8/10)
	assert_eq(card.item.lot.value,50*card.k)
	assert_eq(Api.sign_offer(store,store.token(),3),OK)
	var id: String = store.data.state.board.active.id
	var auto := Api.Visit.forecast(store.data.state)
	assert_true(auto.passed)
	assert_eq(auto.item,card.item)
	assert_eq(Api.launch(store,store.token(),id),OK)
	var r: Dictionary = store.data.state.theft.report
	assert_eq(r.item.taken_value,50*card.k)
	assert_eq(r.item.extracted,card.item.id)
	assert_eq(Api.Settlement.Stages.report(r),100)
	assert_eq(slots.open(0),OK)
	store = slots.store
	Api.Clock.finish(id)
	assert_eq(Api.reveal(store,store.token(),id),OK)
	assert_eq(Api.reveal(store,store.token(),id),ERR_BUSY)
	assert_eq(store.data.state.profile.gold,90+card.price.reward[0])
	assert_eq(store.data.state.billing.entries[id].report,r)


func test_manual_choice_binds_samples_run_and_restarted_report() -> void:
	var store := slots.store
	assert_eq(Api.sign_offer(store,store.token(),3),OK)
	var id: String = store.data.state.board.active.id
	var auto := Api.Visit.forecast(store.data.state)
	assert_eq(Api.save_route(store,store.token(),id,auto.entry,[]),OK)
	var old := store.token()
	assert_eq(Api.select_lot(store,old,id,5),OK)
	assert_eq(Api.select_lot(store,old,id,0),ERR_BUSY)
	assert_eq(slots.open(0),OK)
	store = slots.store
	var trial := Api.Visit.forecast(store.data.state)
	assert_eq(trial.count,32)
	assert_ne(trial.item.id,auto.item.id)
	assert_eq(trial.item.lot.mask,5)
	assert_eq(trial.entry,auto.entry)
	assert_eq(Api.Visit.player_run(store.data.state),Api.Visit.player_run(store.data.state))
	assert_eq(Api.launch(store,store.token(),id),OK)
	assert_eq(Api.select_lot(store,store.token(),id,0),ERR_BUSY)
	var r: Dictionary = store.data.state.theft.report
	assert_eq(r.item.id,trial.item.id)
	assert_eq(r.item.taken_value,55*trial.item.lot.k)
	for change in ["mask","value","mass","taken_value","id","choice"]:
		var save := store.snapshot()
		var s: Dictionary = save.state
		var report: Dictionary = s.theft.report
		match change:
			"id": report.item.id = auto.item.id
			"choice": s.erase("lot_mask")
			"taken_value": report.item.taken_value += 1
			_: report.item.lot[change] += 1
		s.theft.checksum = Slots.Disk.hash_of([s.board.active.digest,report])
		assert_false(store._valid(save),change)
		assert_false(Api.Settlement.apply(s,report,store.id),change)
	Api.Clock.finish(id)
	assert_eq(slots.open(0),OK)
	store = slots.store
	assert_eq(Api.reveal(store,store.token(),id),OK)
	assert_false(store.data.state.has("lot_mask"))
	assert_false(store.data.state.has("route"))
	assert_eq(slots.open(0),OK)
	assert_eq(slots.store.data.state.billing.entries[id].report,r)


func test_selection_is_atomic_and_independent_from_route() -> void:
	var store := slots.store
	assert_eq(Api.sign_offer(store,store.token(),3),OK)
	var id: String = store.data.state.board.active.id
	var original := store.snapshot()
	for mask in [-1,1,6,15,16,19,32]:
		assert_eq(Api.select_lot(store,store.token(),id,mask),ERR_INVALID_PARAMETER)
	assert_eq(store.snapshot(),original)
	var forged := store.snapshot()
	forged.state.lot_mask = 5
	forged.state.profile.gold += 1
	var cmd := {"kind":"board/lot","base":store.token(),"mask":5,"id":id}
	assert_eq(store.commit(forged.ledger.seq+1,cmd,forged,{}),ERR_INVALID_DATA)
	store.cut = "manifest"
	assert_ne(Api.select_lot(store,store.token(),id,5),OK)
	assert_eq(slots.open(0),OK)
	store = slots.store
	assert_eq(store.snapshot(),original)
	assert_eq(Api.select_lot(store,store.token(),id,5),OK)
	assert_eq(Api.select_lot(store,store.token(),id,0),OK)
	assert_false(store.data.state.has("lot_mask"))
	assert_eq(Api.select_lot(store,store.token(),id,5),OK)
	assert_eq(Api.abandon(store,store.token(),id),OK)
	assert_false(store.data.state.has("lot_mask"))


func test_schema_five_keeps_the_fourth_theft_until_replacement() -> void:
	var store := slots.store
	var save := store.snapshot()
	var c: Dictionary = save.state.board.cards[3]
	c.price = Board.Offers.Price.contract(save.state,c.k,0,2880,true,"theft")
	c.item = Api.Visit.Item.for_card(c,save.state.board.seed)
	assert_eq(store.commit(save.ledger.seq+1,{"old":true},save,{}),OK)
	var m: Dictionary = store._current.duplicate(true)
	m.offer_schema = 5
	assert_eq(store.disk.replace(store.path+"/current.json",JSON.stringify(Slots.Disk.seal(m))),OK)
	assert_eq(slots.open(0),OK)
	store = slots.store
	assert_eq(Board.open(store),OK)
	assert_eq(store.data.state.board.cards[3],c)
	assert_eq(Api.sign_offer(store,store.token(),3),OK)
	var id: String = store.data.state.board.active.id
	assert_ne(Api.select_lot(store,store.token(),id,5),OK)
	assert_eq(Api.launch(store,store.token(),id),OK)
	Api.Clock.finish(id)
	assert_eq(Api.reveal(store,store.token(),id),OK)
	assert_false(store.data.state.billing.entries[id].report.item.has("lot"))
	assert_eq(store.data.state.board.cards[3].price.kind,"valuables")
	assert_eq(store._current.offer_schema,6)


func test_heat_hides_lot_and_legacy_schema_cannot_restore_it() -> void:
	var store := slots.store
	var item: Dictionary = store.data.state.board.cards[3].item
	for heat in [75,74]:
		var next := store.snapshot()
		next.state.profile.heat = heat
		assert_eq(store.commit(next.ledger.seq+1,{"heat":heat},next,{}),OK)
		assert_eq(Board.open(store),OK)
		var b: Dictionary = store.data.state.board
		assert_eq(b.hidden[0].item if heat == 75 else b.cards[3].item,item)
		var manifest := store._current.duplicate(true)
		manifest.offer_schema = 5
		assert_true(store._load(manifest).is_empty())


func test_capacity_change_blocks_manual_set_until_replanned() -> void:
	var store := slots.store
	assert_eq(Api.sign_offer(store,store.token(),3),OK)
	var s: Dictionary = store.snapshot().state
	assert_eq(s.board.active.offer.method,"key")
	assert_eq(Api.Visit.free_mass(s,"key"),9)
	s.ranks[2] = 1
	assert_eq(Api.Visit.free_mass(s,"key"),11)
	assert_true(Api.Visit.valid_choice(s,7))
	s.lot_mask = 7
	s.ranks[2] = 0
	assert_false(Api.Visit.valid_choice(s,7))
	assert_eq(Api.Visit.forecast(s),{})
	assert_eq(Api.Visit.player_run(s),{})
	s.erase("lot_mask")
	assert_true(Api.Visit.forecast(s).passed)
