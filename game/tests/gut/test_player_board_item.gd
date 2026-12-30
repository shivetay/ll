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


func test_signed_instance_and_exit_must_match_before_payment() -> void:
	var store := slots.store
	var card: Dictionary = store.data.state.board.cards[0]
	assert_has(card,"item")
	if not card.has("item"):
		return
	assert_eq(Api.sign_offer(store,store.token(),0),OK)
	var a: Dictionary = store.data.state.board.active
	assert_eq(a.prize.id,card.item.id)
	var trial := Api.Visit.forecast(store.data.state)
	assert_eq(trial.item,card.item)
	assert_eq(Api.save_route(store,store.token(),a.id,trial.entry,[]),OK)
	assert_eq(slots.open(0),OK)
	store = slots.store
	assert_eq(Api.launch(store,store.token(),a.id),OK)
	var report: Dictionary = store.data.state.theft.report
	assert_eq(report.item.taken,card.item.id)
	assert_eq(report.item.extracted,card.item.id)
	for field in ["id","taken","extracted","ref","kind"]:
		var corrupt := store.snapshot()
		var s: Dictionary = corrupt.state
		var r: Dictionary = s.theft.report
		r.item[field] = "other"
		s.theft.checksum = Slots.Disk.hash_of([a.digest,r])
		assert_false(store._valid(corrupt),field)
		var before := s.duplicate(true)
		assert_false(Api.Settlement.apply(s,r,store.id),field)
		assert_eq_deep(s,before)
	Api.Clock.finish(a.id)
	assert_eq(Api.reveal(store,store.token(),a.id),OK)
	assert_eq(slots.open(0),OK)
	assert_eq(slots.store.data.state.billing.entries[a.id].report.item,report.item)
	assert_eq(Api.reveal(slots.store,slots.store.token(),a.id),ERR_BUSY)


func test_card_and_signed_target_cannot_be_substituted() -> void:
	var store := slots.store
	assert_eq(Api.sign_offer(store,store.token(),0),OK)
	var next := store.snapshot()
	var a: Dictionary = next.state.board.active
	assert_has(a,"prize")
	if not a.has("prize"):
		return
	a.prize.ref = "0/0/I2"
	assert_false(store._valid(next))
	assert_eq(Api.Visit.forecast(next.state),{})
	assert_eq(Api.Visit.player_run(next.state),{})
	next = store.snapshot()
	var b: Dictionary = next.state.board
	b.active.offer.item.id = "a".repeat(64)
	b.cards[0].item.id = b.active.offer.item.id
	b.active.prize.id = b.active.offer.item.id
	assert_false(store._valid(next))


func test_success_without_take_or_exit_cannot_move_wallet() -> void:
	var store := slots.store
	assert_eq(Api.sign_offer(store,store.token(),0),OK)
	var id: String = store.data.state.board.active.id
	assert_eq(Api.launch(store,store.token(),id),OK)
	Api.Clock.finish(id)
	for removed in ["TAKE","EXIT","OPEN"]:
		var s: Dictionary = store.snapshot().state
		var r: Dictionary = s.theft.report
		r.run.steps = r.run.steps.filter(func(step: Array) -> bool: return step[0] != removed)
		s.theft.checksum = Slots.Disk.hash_of([s.board.active.digest,r])
		var before := s.duplicate(true)
		assert_false(Api.Settlement.apply(s,r,store.id),removed)
		assert_eq_deep(s,before)


func test_escape_with_stolen_item_does_not_pay() -> void:
	var store := slots.store
	assert_eq(Api.sign_offer(store,store.token(),0),OK)
	var id: String = store.data.state.board.active.id
	assert_eq(Api.launch(store,store.token(),id),OK)
	Api.Clock.finish(id)
	var s: Dictionary = store.snapshot().state
	var gold: int = s.profile.gold
	var r: Dictionary = s.theft.report
	var last: Array = r.run.steps.back()
	last[0] = "STOP"
	last[2] = 1800
	r.run.code = "TIME_WINDOW"
	r.item.extracted = ""
	s.theft.checksum = Slots.Disk.hash_of([s.board.active.digest,r])
	assert_true(Api.Visit.valid_pending(s))
	assert_eq(Api.Settlement.Stages.report(r),70)
	assert_true(Api.Settlement.apply(s,r,store.id))
	assert_eq(s.profile.gold,gold)
	assert_eq(s.billing.entries[id].reason,"escape")
	assert_eq(s.billing.entries[id].loot,"lost")
	assert_false(s.hero.awards.has(id))


func test_resealed_replacements_fail_before_settlement() -> void:
	var store := slots.store
	assert_eq(Api.sign_offer(store,store.token(),0),OK)
	var id: String = store.data.state.board.active.id
	assert_eq(Api.launch(store,store.token(),id),OK)
	Api.Clock.finish(id)
	for field in ["seed","ref","missing","run"]:
		var save := store.snapshot()
		var s: Dictionary = save.state
		var b: Dictionary = s.board
		var a: Dictionary = b.active
		var r: Dictionary = s.theft.report
		match field:
			"seed":
				b.seed += 1
				for card: Dictionary in b.cards+b.get("hidden",[]):
					card.item = Api.Visit.Item.for_card(card,b.seed)
				a.offer.item = b.cards[a.slot].item.duplicate()
				a.prize.id = a.offer.item.id
				for key in ["id","taken","extracted"]:
					r.item[key] = a.prize.id
				assert_ne(Api.Visit._identity(a,r.entry),r.run.id)
				r.run.id = Api.Visit._identity(a,r.entry)
			"ref":
				a.prize.ref = "0/0/I2"
				r.item.ref = a.prize.ref
			"missing":
				a.prize.erase("ref")
				r.item.erase("ref")
			"run":
				r.run.id = "other"
		s.theft.checksum = Slots.Disk.hash_of([a.digest,r])
		assert_false(store._valid(save),field)
		var before := s.duplicate(true)
		assert_false(Api.Settlement.apply(s,r,store.id),field)
		assert_true(s == before,field)
