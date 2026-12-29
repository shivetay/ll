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


func sign_at(delay: int) -> Dictionary:
	var store := slots.store
	assert_eq(Api.sign_offer(store,store.token(),0),OK)
	var next := store.snapshot()
	next.state.minute += delay
	assert_eq(store.commit(next.ledger.seq+1,{"delay":delay},next,{}),OK)
	return store.data.state.board.active


func test_last_start_and_exactly_once_even_after_restart() -> void:
	var a := sign_at(720)
	var store := slots.store
	var token := store.token()
	assert_eq(Api.launch(store,token,a.id),OK)
	assert_eq(Api.launch(store,token,a.id),ERR_BUSY)
	var hidden := store.snapshot()
	assert_eq(hidden.state.minute,a.start+720)
	assert_true(hidden.state.billing.entries.is_empty())
	assert_eq(hidden.state.theft.report.finish,a.deadline)
	assert_eq(Api.abandon(store,store.token(),a.id),ERR_BUSY)
	assert_eq(Api.reveal(store,store.token(),a.id),ERR_BUSY)
	assert_eq(slots.open(0),OK)
	store = slots.store
	assert_eq_deep(store.snapshot(),hidden)
	Api.Clock.finish(a.id)
	assert_eq(Api.reveal(store,store.token(),a.id),OK)
	var s: Dictionary = store.data.state
	assert_false(s.has("theft"))
	assert_false(s.board.has("active"))
	assert_eq(s.minute,a.deadline)
	assert_eq(s.billing.entries.size(),1)
	assert_eq(s.billing.last_theft,a.id)
	assert_eq(s.billing.entries[a.id].fine,0)
	assert_eq(s.board.used,0)
	assert_eq(s.board.generation,"1")
	assert_true(s.board.history.back().automatic)
	var win: bool = hidden.state.theft.report.run.code == "SUCCESS"
	assert_eq(s.profile.gold,90+(a.offer.price.reward[0] if win else 0))
	assert_eq(s.profile.xp,a.offer.price.reward[1] if win else 0)
	assert_eq(s.billing.losses,0 if win else 1)
	assert_gt(s.fatigue,0)
	var closed := store.snapshot()
	assert_eq(slots.open(0),OK)
	assert_eq(Api.reveal(slots.store,slots.store.token(),a.id),ERR_BUSY)
	assert_eq_deep(slots.store.snapshot(),closed)


func test_late_start_does_not_spend_time_or_protection() -> void:
	var a := sign_at(721)
	var before := slots.store.snapshot()
	assert_eq(Api.launch(slots.store,before.base,a.id),ERR_UNAVAILABLE)
	assert_eq_deep(slots.store.snapshot(),before)
	assert_eq(Api.abandon(slots.store,before.base,a.id),OK)


func test_interruptions_and_corruption_preserve_the_same_run() -> void:
	var a := sign_at(0)
	var store := slots.store
	var before := store.snapshot()
	var expected := Api.Visit.player_run(before.state)
	assert_false(expected.is_empty())
	store.cut = "manifest"
	assert_ne(Api.launch(store,store.token(),a.id),OK)
	assert_eq(slots.open(0),OK)
	store = slots.store
	assert_eq_deep(store.snapshot(),before)
	assert_eq(Api.launch(store,store.token(),a.id),OK)
	var hidden := store.snapshot()
	assert_eq_deep(hidden.state.theft.report,expected)
	for field in ["duration","report","clock","id"]:
		var corrupt := store.snapshot()
		match field:
			"duration": corrupt.state.theft.duration_s = 1
			"report": corrupt.state.theft.report.run.steps.clear()
			"clock": corrupt.state.minute += 1
			"id": corrupt.state.theft.id = "other"
		assert_false(Api.Visit.valid_pending(corrupt.state),field)
	Api.Clock.finish(a.id)
	store.cut = "manifest"
	assert_ne(Api.reveal(store,store.token(),a.id),OK)
	assert_eq(slots.open(0),OK)
	assert_eq_deep(slots.store.snapshot(),hidden)
	assert_eq(Api.reveal(slots.store,slots.store.token(),a.id),OK)
	assert_eq_deep(slots.store.data.state.billing.entries[a.id].report,expected)


func test_entry_after_midnight_uses_actual_scout_time() -> void:
	var store := slots.store
	var next := store.snapshot()
	next.state.minute = 1440+600
	assert_eq(store.commit(next.ledger.seq+1,{"next_day":true},next,{}),OK)
	assert_eq(Board.open(store),OK)
	var a := sign_at(180)
	assert_eq(Api.launch(store,store.token(),a.id),OK)
	assert_eq(store.data.state.theft.report.start,1440+1500)
	assert_eq_deep(store.data.state.board.active,a)
	Api.Clock.finish(a.id)
	assert_eq(Api.reveal(store,store.token(),a.id),OK)
	assert_eq(store.data.state.minute,4380)


func test_meal_and_delivery_are_consumed_once_on_return() -> void:
	var a := sign_at(0)
	var store := slots.store
	var next := store.snapshot()
	next.state.city = Slots.Store.Player.City.stock(next.state)
	next.state.city.closed = 2
	next.state.city.meal = true
	Slots.Store.Player.Stock.sync(next.state,store.id)
	assert_eq(store.commit(next.ledger.seq+1,{"meal":true},next,{}),OK)
	assert_eq(Api.launch(store,store.token(),a.id),OK)
	Api.Clock.finish(a.id)
	assert_eq(Api.reveal(store,store.token(),a.id),OK)
	var s: Dictionary = store.data.state
	assert_false(s.city.meal)
	assert_eq(s.city.closed,3)
	assert_eq(s.delivery.cycle,1)
	var broken := store.snapshot()
	broken.state.billing.entries[a.id].report.run.steps.clear()
	assert_eq(store.commit(broken.ledger.seq+1,{"corrupt":true},broken,{}),ERR_INVALID_DATA)


func test_last_calendar_day_blocks_delay_without_stranding_a_hidden_visit() -> void:
	var store := slots.store
	var next := store.snapshot()
	next.state.minute = 9999*1440-2161
	assert_eq(store.commit(next.ledger.seq+1,{"last":true},next,{}),OK)
	assert_eq(Board.open(store),OK)
	var a := sign_at(1)
	assert_eq(Api.launch(store,store.token(),a.id),ERR_UNAVAILABLE)
	assert_false(store.data.state.has("theft"))


func test_borrowed_kit_for_storm_and_updated_profile_after_signing() -> void:
	var store := slots.store
	var next := store.snapshot()
	next.state.billing = {"entries":{},"minutes":0,"losses":4,"accepted_random":0}
	next.state.goods = Slots.Store.Player.Economy.stock(next.state)
	next.state.goods.tools["1"].hp = 25
	next.state.goods.selected = "1"
	assert_eq(store.commit(next.ledger.seq+1,{"storm":true},next,{}),OK)
	assert_eq(Board.open(store),OK)
	var a := sign_at(0)
	assert_eq(a.offer.storm,4)
	assert_eq(Api.launch(store,store.token(),a.id),OK)
	assert_true(store.data.state.theft.report.training)
	assert_eq(store.data.state.theft.report.hp,100)
	Api.Clock.finish(a.id)
	assert_eq(Api.reveal(store,store.token(),a.id),OK)
	assert_eq(store.data.state.goods.tools["1"].hp,25)
	assert_true(store.data.state.billing.entries[a.id].storm)


func test_removed_pick_blocks_force_until_equipped_again() -> void:
	var store := slots.store
	var next := store.snapshot()
	next.state.goods = Slots.Store.Player.Economy.stock(next.state)
	next.state.goods.selected = "1"
	next.state.goods.tools["1"].hp = 10
	assert_eq(store.commit(next.ledger.seq+1,{"pick":true},next,{}),OK)
	assert_eq(Board.open(store),OK)
	assert_eq(store.data.state.board.cards[3].method,"force")
	assert_eq(Api.sign_offer(store,store.token(),3),OK)
	var id: String = store.data.state.board.active.id
	next = store.snapshot()
	next.state.goods.selected = ""
	assert_eq(store.commit(next.ledger.seq+1,{"pick":false},next,{}),OK)
	var before := store.snapshot()
	assert_eq(Api.launch(store,store.token(),id),ERR_UNAVAILABLE)
	assert_eq_deep(store.snapshot(),before)
	next = store.snapshot()
	next.state.goods.selected = "1"
	assert_eq(store.commit(next.ledger.seq+1,{"pick":true},next,{}),OK)
	assert_eq(Api.launch(store,store.token(),id),OK)
	var spent: bool = store.data.state.theft.report.run.spent
	Api.Clock.finish(id)
	assert_eq(Api.reveal(store,store.token(),id),OK)
	assert_eq(store.data.state.goods.tools["1"].hp,5 if spent else 10)
	assert_eq(store.data.state.goods.selected,"" if spent else "1")
