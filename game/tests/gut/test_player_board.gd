extends GutTest

const Slots = preload("res://core/offline/slots.gd")
const Api = preload("res://core/offline/player_board.gd")
var slots: Slots


func before_each() -> void:
	slots = Slots.new(null)
	slots.root = "user://player_board_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	assert_eq(slots.open(0),OK)
	var next := slots.store.snapshot()
	assert_true(Slots.Store.Player.create(next.state,"Runa",2,0))
	assert_eq(slots.store.commit(1,{"setup":true},next,{}),OK)


func after_each() -> void:
	Slots.Disk.purge(slots.root)


func test_training_gate_first_publication_and_restart() -> void:
	var store := slots.store
	var before := store.snapshot()
	assert_eq(Api.open(store),ERR_UNAUTHORIZED)
	assert_eq_deep(store.snapshot(),before)
	var next := store.snapshot()
	next.state.trained = true
	assert_eq(store.commit(2,{"trained":true},next,{}),OK)
	assert_eq(Api.open(store),OK)
	var saved := store.snapshot()
	assert_eq(saved.state.board.cards.size(),4)
	assert_false(saved.state.board.has("active"))
	assert_eq(saved.state.profile.gold,90)
	assert_eq(saved.state.board.accepted,0)
	assert_eq(slots.open(0),OK)
	assert_eq(Api.open(slots.store),OK)
	assert_eq_deep(slots.store.snapshot(),saved)


func _start(trust := 0, losses := 0, advanced := false) -> void:
	var store := slots.store
	var next := store.snapshot()
	next.state.trained = true
	next.state.hero.trust.Maurycy = trust
	next.state.billing = {"entries":{},"minutes":0,"losses":losses}
	if advanced:
		Slots.Store.Player.reward(next.state,200000,3000,3000)
		next.state.office_ii = true
	assert_eq(store.commit(2,{"train":true},next,{}),OK)
	assert_eq(Api.open(store),OK)


func test_cost_stale_token_day_limit_and_no_funds() -> void:
	_start()
	var store := slots.store
	var token := store.token()
	assert_eq(Api.refresh(store,token,1),ERR_INVALID_PARAMETER)
	assert_eq(Api.refresh(store,token),OK)
	assert_eq(Api.refresh(store,token),ERR_BUSY)
	for i in 2:
		assert_eq(Api.refresh(store,store.token()),OK)
	var before := store.snapshot()
	assert_eq(before.state.profile.gold,30)
	assert_eq(Api.refresh(store,store.token()),ERR_UNAVAILABLE)
	assert_eq_deep(store.snapshot(),before)
	var next := store.snapshot()
	next.state.minute += 1440
	assert_eq(store.commit(next.ledger.seq+1,{"day":2},next,{}),OK)
	assert_eq(Api.refresh(store,store.token()),OK)
	assert_eq(store.data.state.board.used,1)
	assert_eq(store.data.state.profile.gold,10)
	assert_eq(Api.refresh(store,store.token()),ERR_UNAVAILABLE)


func test_storm_and_one_extra_pin_survive_free_refresh_and_restart() -> void:
	_start(100,4)
	var store := slots.store
	var old: Array = store.data.state.board.cards
	assert_eq(Api.refresh(store,store.token(),2),OK)
	assert_eq(slots.open(0),OK)
	var s: Dictionary = slots.store.data.state
	assert_eq(s.profile.gold,90)
	assert_eq(Api.terms(s).fee,20)
	assert_eq(s.board.cards[0].storm,4)
	for i in [0,2]:
		assert_eq_deep(s.board.cards[i],old[i])
	for i in [1,3]:
		assert_ne(s.board.cards[i].signature,old[i].signature)


func test_heat_hides_bonus_cards_then_restores_without_charge() -> void:
	_start(80,0,true)
	var store := slots.store
	var before := store.snapshot()
	assert_eq(before.state.board.cards.size(),6)
	assert_eq(Api.terms(before.state).fee,600)
	for heat in [75,74]:
		var next := store.snapshot()
		next.state.profile.heat = heat
		assert_eq(store.commit(next.ledger.seq+1,{"heat":heat},next,{}),OK)
		assert_eq(Api.open(store),OK)
		var b: Dictionary = store.data.state.board
		assert_eq(b.cards.size(),3 if heat == 75 else 6)
		assert_eq(b.history.back().layouts,before.state.board.history.back().layouts.slice(0,b.cards.size()))
		assert_eq(b.used,0)
		assert_eq(store.data.state.profile.gold,before.state.profile.gold)


func test_failed_publication_and_lost_response_are_atomic() -> void:
	_start()
	var before := slots.store.snapshot()
	slots.store.cut = "manifest"
	assert_ne(Api.refresh(slots.store,before.base),OK)
	assert_eq(slots.open(0),OK)
	assert_eq_deep(slots.store.snapshot(),before)
	slots.store.cut = "response"
	assert_eq(Api.refresh(slots.store,before.base),ERR_BUSY)
	assert_eq(slots.open(0),OK)
	assert_eq(Api.refresh(slots.store,before.base),ERR_BUSY)
	assert_eq(slots.store.data.state.profile.gold,70)
	assert_eq(slots.store.data.state.board.used,1)


func test_unknown_layout_and_active_contract_never_charge() -> void:
	_start(80,0,true)
	var store := slots.store
	var next := store.snapshot()
	next.state.board.cards[1].quest_seed = "unknown".sha256_text()
	assert_eq(store.commit(next.ledger.seq+1,{"wrong_item":true},next,{}),ERR_INVALID_DATA)
	# Spójna karta ze starszego, nieznanego katalogu nadal nie pozwala pobrać opłaty.
	var card: Dictionary = next.state.board.cards[1]
	card.item = Api.Offers.Item.for_card(card,next.state.board.seed)
	assert_eq(store.commit(next.ledger.seq+1,{"bad_layout":true},next,{}),OK)
	var before := store.snapshot()
	assert_eq(Api.open(store),ERR_UNAVAILABLE)
	assert_eq(Api.refresh(store,before.base),ERR_UNAVAILABLE)
	assert_eq_deep(store.snapshot(),before)
	next = store.snapshot()
	next.state.erase("board")
	var contract = Slots.Store.Player.Contract
	assert_true(contract.apply(next.state,"accept",contract.TERMS.version,"k4"))
	assert_eq(store.commit(next.ledger.seq+1,{"active":true},next,{}),OK)
	before = store.snapshot()
	assert_eq(Api.open(store),ERR_BUSY)
	assert_eq_deep(store.snapshot(),before)


func test_other_slot_and_stale_writer_cannot_spend() -> void:
	_start()
	var writer := slots.store
	var token := writer.token()
	assert_eq(slots.open(0),OK)
	assert_eq(Api.refresh(slots.store,token),OK)
	assert_eq(Api.refresh(writer,token),ERR_BUSY)
	assert_eq(slots.open(1),OK)
	assert_eq(Api.open(slots.store),ERR_UNAUTHORIZED)
	assert_false(slots.store.data.state.has("board"))
	assert_eq(slots.open(0),OK)
	assert_eq(slots.store.data.state.profile.gold,70)


func test_calendar_requires_scout_and_visit_but_not_unused_deadline_slack() -> void:
	var store := slots.store
	var next := store.snapshot()
	next.state.trained = true
	next.state.minute = 9999*1440-2161
	assert_eq(store.commit(2,{"last_start":true},next,{}),OK)
	assert_eq(Api.open(store),OK)
	assert_eq(Api.refresh(store,store.token()),OK)
	if not store.data.state.has("board"):
		return
	assert_eq(store.data.state.board.duration,2880)
	next = store.snapshot()
	next.state.minute += 1
	assert_eq(store.commit(next.ledger.seq+1,{"too_late":true},next,{}),OK)
	var before := store.snapshot()
	assert_eq(Api.open(store),ERR_UNAVAILABLE)
	assert_eq(Api.refresh(store,before.base),ERR_UNAVAILABLE)
	assert_eq_deep(store.snapshot(),before)
