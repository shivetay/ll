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
	# Historyczne tablice zawierały wyłącznie kradzieże.
	next = slots.store.snapshot()
	var card: Dictionary = next.state.board.cards[2]
	card.price = Board.Offers.Price.contract(next.state,card.k,0,Board.Offers.DURATION,true,"theft")
	card.item = Api.Visit.Item.for_card(card,next.state.board.seed)
	var fourth: Dictionary = next.state.board.cards[3]
	fourth.price = Board.Offers.Price.contract(next.state,fourth.k,0,Board.Offers.DURATION,true,"theft")
	fourth.item = Api.Visit.Item.for_card(fourth,next.state.board.seed)
	assert_eq(slots.store.commit(next.ledger.seq+1,{"historic":true},next,{}),OK)


func after_each() -> void:
	Slots.Disk.purge(slots.root)


func _old_save(schema: int) -> void:
	var store := slots.store
	var manifest: Dictionary = store._current.duplicate(true)
	manifest.offer_schema = schema
	var file := store.path.path_join("%d/state.json" % store.rev)
	var part := store.disk.read(file,false)
	var s: Dictionary = part.state
	s.board.erase("pricing")
	if schema < 3:
		for c: Dictionary in s.board.cards+s.board.get("hidden",[]):
			c.erase("item")
		if s.board.has("active"):
			s.board.active.offer.erase("item")
			s.board.active.erase("prize")
	if s.has("theft"):
		var r: Dictionary = s.theft.report
		if schema < 3:
			r.erase("item")
		if schema < 4:
			r.run.id = Api.Visit._simulation_key(s.board.active,r.entry,r.get("via",[]))
		s.theft.checksum = Slots.Disk.hash_of([s.board.active.digest,s.theft.report])
	var raw := JSON.stringify(part)
	manifest.files.state = {"sha256":raw.sha256_text(),"size":raw.to_utf8_buffer().size()}
	assert_eq(store.disk.replace(file,raw),OK)
	assert_eq(store.disk.replace(store.path+"/current.json",JSON.stringify(Slots.Disk.seal(manifest))),OK)


func test_old_board_and_signature_keep_the_same_item_and_world() -> void:
	var cards: Array = slots.store.data.state.board.cards
	_old_save(1)
	assert_eq(slots.open(0),OK)
	var store := slots.store
	assert_eq(store.data.state.board.cards,cards)
	assert_false(store.data.state.board.has("pricing"))
	assert_eq(Api.sign_offer(store,store.token(),0),OK)
	assert_eq(store.data.state.board.pricing,{"level":1,"guild":1})
	var active: Dictionary = store.data.state.board.active
	_old_save(1)
	assert_eq(slots.open(0),OK)
	assert_eq(slots.store.data.state.board.active,active)
	assert_eq(Api.launch(slots.store,slots.store.token(),active.id),OK)
	Api.Clock.finish(active.id)


func test_old_hidden_run_keeps_route_clock_and_single_payment() -> void:
	var store := slots.store
	assert_eq(Api.sign_offer(store,store.token(),0),OK)
	var a: Dictionary = store.data.state.board.active
	var entry: Array = Api.Visit.forecast(store.data.state).entry
	assert_eq(Api.save_route(store,store.token(),a.id,entry,[]),OK)
	assert_eq(Api.launch(store,store.token(),a.id),OK)
	var hidden: Dictionary = store.data.state.theft
	_old_save(2)
	assert_eq(slots.open(0),OK)
	store = slots.store
	assert_eq_deep(store.data.state.theft,hidden)
	assert_eq(store.data.state.route.entry,entry)
	Api.Clock.finish(a.id)
	assert_eq(Api.reveal(store,store.token(),a.id),OK)
	assert_eq(store._current.offer_schema,6)
	assert_eq(slots.open(0),OK)
	store = slots.store
	assert_eq(store.data.state.billing.entries[a.id].report,hidden.report)
	assert_eq(Api.reveal(store,store.token(),a.id),ERR_BUSY)


func test_current_format_does_not_invent_missing_evidence() -> void:
	assert_eq(Api.sign_offer(slots.store,slots.store.token(),0),OK)
	assert_eq(slots.store._current.offer_schema,6)
	var broken := slots.store.snapshot()
	broken.state.board.active.erase("prize")
	assert_false(slots.store._valid(broken))


func test_schema_three_binds_the_saved_run_without_rerolling() -> void:
	var store := slots.store
	assert_eq(Api.sign_offer(store,store.token(),0),OK)
	var id: String = store.data.state.board.active.id
	assert_eq(Api.launch(store,store.token(),id),OK)
	var hidden: Dictionary = store.data.state.theft
	_old_save(3)
	assert_eq(slots.open(0),OK)
	store = slots.store
	assert_eq_deep(store.data.state.theft,hidden)
	Api.Clock.finish(id)
	assert_eq(Api.reveal(store,store.token(),id),OK)
	assert_eq(store._current.offer_schema,6)
	assert_eq(Api.reveal(store,store.token(),id),ERR_BUSY)


func test_no_legacy_reader_can_supply_a_missing_handover() -> void:
	var store := slots.store
	assert_eq(Board.refresh(store,store.token()),OK)
	var next := store.snapshot()
	var fourth: Dictionary = next.state.board.cards[3]
	fourth.price = Board.Offers.Price.contract(next.state,fourth.k,0,Board.Offers.DURATION,true,"theft")
	fourth.item = Api.Visit.Item.for_card(fourth,next.state.board.seed)
	assert_eq(store.commit(next.ledger.seq+1,{"schema5":true},next,{}),OK)
	assert_eq(Api.sign_offer(store,store.token(),2),OK)
	var id: String = store.data.state.board.active.id
	assert_eq(Api.launch(store,store.token(),id),OK)
	Api.Clock.finish(id)
	for schema in [4,3,2,1]:
		_old_save(schema)
		assert_true(store._load(store.disk.read(store.path+"/current.json")).is_empty(),str(schema))


func test_viewing_an_unchanged_legacy_board_does_not_write_a_new_revision() -> void:
	_old_save(4)
	assert_eq(slots.open(0),OK)
	var store := slots.store
	var before := store.snapshot()
	assert_false(before.state.board.has("pricing"))
	assert_eq(Board.open(store),OK)
	assert_eq_deep(store.snapshot(),before)
