extends GutTest

const Slots = preload("res://core/offline/slots.gd")
const Board = preload("res://core/offline/player_board.gd")
const Api = preload("res://core/offline/player_contract.gd")
var slots: Slots


func before_each() -> void:
	slots = Slots.new(null)
	slots.root = "user://receipt_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	assert_eq(slots.open(0),OK)
	var next := slots.store.snapshot()
	assert_true(Slots.Store.Player.create(next.state,"Runa",2,0))
	next.state.trained = true
	Slots.Store.Player.reward(next.state,0,100)
	assert_eq(slots.store.commit(1,{"setup":true},next,{}),OK)
	assert_eq(Board.open(slots.store),OK)


func after_each() -> void:
	Slots.Disk.purge(slots.root)


func launch() -> String:
	var store := slots.store
	assert_eq(Api.sign_offer(store,store.token(),0),OK)
	var id: String = store.data.state.board.active.id
	assert_eq(Api.launch(store,store.token(),id),OK)
	Api.Clock.finish(id)
	return id


func test_signed_price_must_be_complete_before_the_countdown() -> void:
	var store := slots.store
	assert_eq(Api.sign_offer(store,store.token(),0),OK)
	for field in ["skulls","caught","abandoned","limited","wallet","modifier","low","cap_bonus"]:
		var next := store.snapshot()
		var b: Dictionary = next.state.board
		for c: Dictionary in [b.cards[0],b.active.offer]:
			c.price.erase(field)
		assert_false(store._valid(next),field)
	for skulls in [0,2,6]:
		var next := store.snapshot()
		var b: Dictionary = next.state.board
		b.cards[0].price.skulls = skulls
		b.active.offer.price.skulls = skulls
		assert_false(store._valid(next),str(skulls))


func test_read_legacy_hidden_result_with_broken_risk_without_rerolling() -> void:
	var id := launch()
	var store := slots.store
	var report: Dictionary = store.data.state.theft.report
	## Symulujemy starszy zapis z poprawnymi sumami części i błędną liczbą czaszek.
	var manifest: Dictionary = store._current.duplicate(true)
	manifest.erase("offer_schema")
	var file := store.path.path_join("%d/state.json" % store.rev)
	var part := store.disk.read(file,false)
	var b: Dictionary = part.state.board
	b.erase("pricing")
	var card: Dictionary = b.cards[2]
	card.price = Board.Offers.Price.contract(part.state,card.k,0,Board.Offers.DURATION,true,"theft")
	card.item = Api.Visit.Item.for_card(card,b.seed)
	var fourth: Dictionary = part.state.board.cards[3]
	fourth.price = Board.Offers.Price.contract(part.state,fourth.k,0,Board.Offers.DURATION,true,"theft")
	fourth.item = Api.Visit.Item.for_card(fourth,part.state.board.seed)
	var r: Dictionary = part.state.theft.report
	r.run.id = Api.Visit._simulation_key(b.active,r.entry)
	part.state.theft.checksum = Slots.Disk.hash_of([b.active.digest,r])
	b.cards[0].price.skulls = 0
	b.active.offer.price.skulls = 0
	var raw := JSON.stringify(part)
	manifest.files.state = {"sha256":raw.sha256_text(),"size":raw.to_utf8_buffer().size()}
	assert_eq(store.disk.replace(file,raw),OK)
	assert_eq(store.disk.replace(store.path+"/current.json",JSON.stringify(Slots.Disk.seal(manifest))),OK)
	assert_eq(slots.open(0),OK)
	store = slots.store
	assert_eq(store.data.state.board.active.offer.price.skulls,1)
	assert_eq_deep(store.data.state.theft.report,report)
	assert_eq(Api.reveal(store,store.token(),id),OK)
	assert_eq(slots.open(0),OK)
	assert_eq(slots.store.data.state.billing.entries.size(),1)


func test_library_upgrade_advances_only_when_settlement_is_published() -> void:
	var store := slots.store
	var next := store.snapshot()
	Slots.Store.Player.reward(next.state,200000,1600,30000)
	for i in [1,2,3]:
		assert_true(Slots.Store.Player.Study.apply(next.state,"build",i))
	assert_eq(store.commit(next.ledger.seq+1,{"study":true},next,{}),OK)
	assert_eq(Board.open(store),OK)
	var id := launch()
	assert_eq(store.data.state.study.remaining,1)
	store.cut = "manifest"
	assert_ne(Api.reveal(store,store.token(),id),OK)
	assert_eq(slots.open(0),OK)
	store = slots.store
	assert_eq(store.data.state.study.remaining,1)
	assert_eq(Api.reveal(store,store.token(),id),OK)
	assert_eq(slots.open(0),OK)
	assert_eq(slots.store.data.state.study.level,3)
	assert_eq(slots.store.data.state.study.remaining,0)
	assert_eq(Api.reveal(slots.store,slots.store.token(),id),ERR_BUSY)


func test_settlement_history_is_immutable_even_after_another_visit() -> void:
	var store := slots.store
	var first := launch()
	assert_eq(Api.reveal(store,store.token(),first),OK)
	for i in 2:
		if i == 1:
			var second := launch()
			assert_eq(Api.reveal(store,store.token(),second),OK)
		for field in ["run","family","spent","gold","delete","last"]:
			var next := store.snapshot()
			var book: Dictionary = next.state.billing
			var entry: Dictionary = book.entries[first]
			match field:
				"run": entry.report.run.id = "other"
				"family": entry.family = "castle"
				"spent": entry.spent = "lure"
				"gold": entry.after[0] = 99999
				"delete": book.entries.erase(first)
				"last": book.erase("last_theft")
			assert_eq(store.commit(next.ledger.seq+1,{"edit":field},next,{}),ERR_INVALID_DATA,field)
			if store.rev != next.base.rev:
				return
	assert_eq(slots.open(0),OK)


func test_third_protected_visit_can_finish_at_end_of_calendar() -> void:
	var store := slots.store
	for i in 2:
		assert_eq(Api.sign_offer(store,store.token(),0),OK)
		assert_eq(Api.abandon(store,store.token(),store.data.state.board.active.id),OK)
	var next := store.snapshot()
	next.state.minute = 9999*1440-2161
	assert_eq(store.commit(next.ledger.seq+1,{"last":true},next,{}),OK)
	assert_eq(Board.open(store),OK)
	var id := launch()
	assert_eq(Api.reveal(store,store.token(),id),OK)
	assert_eq(slots.open(0),OK)
	assert_false(slots.store.data.state.has("theft"))


func test_resealed_report_cannot_replace_the_archived_run() -> void:
	var id := launch()
	var store := slots.store
	assert_eq(Api.reveal(store,store.token(),id),OK)
	var next := store.snapshot()
	var entry: Dictionary = next.state.billing.entries[id]
	entry.report.run.id = "another".sha256_text()
	entry.erase("sha256")
	next.state.billing.entries[id] = Slots.Disk.seal(entry)
	assert_false(store._valid(next))
	assert_eq(store.commit(next.ledger.seq+1,{"resealed":true},next,{}),ERR_INVALID_DATA)


func test_newer_offer_format_never_rolls_back_to_previous_revision() -> void:
	var store := slots.store
	var manifest: Dictionary = store._current.duplicate(true)
	manifest.offer_schema = Slots.Store.OFFER_SCHEMA+1
	var file := store.path+"/current.json"
	assert_eq(store.disk.replace(file,JSON.stringify(Slots.Disk.seal(manifest))),OK)
	assert_eq(slots.open(0,true),ERR_UNAVAILABLE)
	assert_eq_deep(store.disk.read(file),manifest)
