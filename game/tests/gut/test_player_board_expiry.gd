extends GutTest

const Slots = preload("res://core/offline/slots.gd")
const Board = preload("res://core/offline/player_board.gd")
const Api = preload("res://core/offline/player_contract.gd")
var slots: Slots


func before_each() -> void:
	slots = Slots.new(null)
	slots.root = "user://expiry_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	assert_eq(slots.open(0),OK)
	var next := slots.store.snapshot()
	assert_true(Slots.Store.Player.create(next.state,"Runa",2,0))
	next.state.trained = true
	Slots.Store.Player.reward(next.state,0,100)
	assert_eq(slots.store.commit(1,{"setup":true},next,{}),OK)
	assert_eq(Board.open(slots.store),OK)


func after_each() -> void:
	Slots.Disk.purge(slots.root)


func test_deadline_is_inclusive_atomic_and_idempotent() -> void:
	var store := slots.store
	assert_eq(Api.sign_offer(store,store.token(),0),OK)
	var a: Dictionary = store.data.state.board.active
	var next := store.snapshot()
	next.state.minute = a.deadline-1
	assert_eq(store.commit(next.ledger.seq+1,{"advance":1},next,{}),OK)
	assert_true(store.data.state.board.has("active"))
	var before := store.snapshot()
	next = store.snapshot()
	next.state.minute = a.deadline
	var seq: int = next.ledger.seq+1
	store.cut = "manifest"
	assert_ne(store.commit(seq,{"advance":2},next,{}),OK)
	assert_eq(slots.open(0),OK)
	store = slots.store
	assert_eq_deep(store.snapshot(),before)
	store.cut = "response"
	assert_eq(store.commit(seq,{"advance":2},next,{}),ERR_BUSY)
	assert_eq(slots.open(0),OK)
	store = slots.store
	assert_eq(store.commit(seq,{"advance":2},next,{}),OK)
	var s: Dictionary = store.data.state
	assert_false(s.board.has("active"))
	if s.board.has("active"):
		return
	assert_eq(s.billing.entries[a.id].reason,"expired")
	assert_eq(s.billing.losses,0)
	assert_eq(s.profile.reputation,99)
	assert_eq(s.profile.heat,3)
	assert_eq(s.profile.gold,90)
	assert_eq(s.board.accepted,1)
	assert_eq(s.board.generation,"1")
	assert_eq(s.board.used,0)
	assert_true(s.board.history.back().automatic)
	assert_eq(s.board.history.back().paid,0)
	var closed := store.snapshot()
	assert_eq(slots.open(0),OK)
	assert_eq_deep(slots.store.snapshot(),closed)


func test_load_pre_fix_overdue_profile_once() -> void:
	var store := slots.store
	assert_eq(Api.sign_offer(store,store.token(),0),OK)
	var next := store.data.duplicate(true)
	var a: Dictionary = next.state.board.active
	next.state.minute = a.deadline+1
	# Zapis sprzed poprawki, z pominięciem nowej obsługi czasu w commit.
	next.ledger.seq += 1
	next.ledger.ops[str(next.ledger.seq)] = {"hash":"old".sha256_text(),"result":{}}
	assert_eq(store._publish(next,""),OK)
	assert_eq(slots.open(0),OK)
	var closed := slots.store.snapshot()
	assert_false(closed.state.board.has("active"))
	assert_true(closed.state.billing.entries.has(a.id))
	assert_eq(slots.open(0),OK)
	assert_eq_deep(slots.store.snapshot(),closed)
