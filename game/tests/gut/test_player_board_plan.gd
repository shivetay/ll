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

func test_signed_route_resume_forecast_and_execution() -> void:
	var store := slots.store
	assert_eq(Api.sign_offer(store,store.token(),0),OK)
	var a: Dictionary = store.data.state.board.active
	var original := store.snapshot()
	var auto := Api.Visit.player_run(original.state)
	var points := Api.Visit.zones(original.state)
	assert_eq(points.size(),2)
	assert_has(points.entries,auto.entry)
	assert_eq(Api.save_route(store,store.token(),a.id,auto.entry,[]),OK)
	assert_eq(slots.open(0),OK)
	store = slots.store
	var snapshot := store.snapshot()
	assert_eq(snapshot.state.board.active,a)
	assert_eq(snapshot.state.minute,a.start)
	assert_eq(snapshot.state.route.entry,auto.entry)
	var trial := Api.Visit.forecast(snapshot.state)
	assert_true(trial.passed)
	assert_eq(trial.count,32)
	assert_eq(trial,Api.Visit.forecast(snapshot.state))
	assert_false(trial.has("run"))
	assert_eq_deep(store.snapshot(),snapshot)
	assert_eq(Api.launch(store,store.token(),a.id),OK)
	assert_eq(store.data.state.theft.report,auto)
	assert_eq(Api.save_route(store,store.token(),a.id,[],[]),ERR_BUSY)
	var edited := store.snapshot()
	edited.state.erase("route")
	assert_eq(store.commit(edited.ledger.seq+1,{"kind":"board/route"},edited,{}),ERR_INVALID_DATA)
	Api.Clock.finish(a.id)
	assert_eq(Api.reveal(store,store.token(),a.id),OK)
	assert_false(store.data.state.has("route"))


func test_unknown_zone_stale_token_and_interrupted_save() -> void:
	var store := slots.store
	assert_eq(Api.sign_offer(store,store.token(),0),OK)
	var before := store.snapshot()
	var a: Dictionary = before.state.board.active
	var points := Api.Visit.zones(before.state)
	var gate: Array = points.entries[0]
	for invalid in [[99,0],[1.0,1],["x"],points.target]:
		assert_eq(Api.save_route(store,before.base,a.id,invalid,[]),ERR_INVALID_PARAMETER)
		assert_eq(Api.save_route(store,before.base,a.id,gate,invalid),ERR_INVALID_PARAMETER)
	assert_eq(Api.save_route(store,before.base,a.id,gate,gate),ERR_INVALID_PARAMETER)
	assert_eq(Api.save_route(store,before.base,"other",gate,[]),ERR_BUSY)
	store.cut = "manifest"
	assert_ne(Api.save_route(store,before.base,a.id,gate,[]),OK)
	assert_eq(slots.open(0),OK)
	store = slots.store
	assert_eq_deep(store.snapshot(),before)
	assert_eq(Api.save_route(store,before.base,a.id,gate,[]),OK)
	assert_eq(Api.save_route(store,before.base,a.id,[],[]),ERR_BUSY)
	assert_eq(Api.launch(store,before.base,a.id),ERR_BUSY)
	assert_eq(Api.save_route(store,store.token(),a.id,[],[]),OK)
	assert_false(store.data.state.has("route"))
	assert_eq(Api.Visit.player_run(store.data.state),Api.Visit.player_run(before.state))


func test_waypoint_or_block_without_automatic_fallback() -> void:
	var store := slots.store
	assert_eq(Api.sign_offer(store,store.token(),0),OK)
	var a: Dictionary = store.data.state.board.active
	var points := Api.Visit.zones(store.data.state)
	var entry: Array = points.entries.back()
	var via: Array = points.entries.front()
	assert_eq(Api.save_route(store,store.token(),a.id,entry,via),OK)
	assert_eq(slots.open(0),OK)
	store = slots.store
	var before := store.snapshot()
	assert_eq(before.state.route,{"entry":entry,"via":via,"id":a.id})
	var trial := Api.Visit.forecast(before.state)
	if trial.get("passed",false):
		assert_eq(trial.count,32)
		assert_eq(Api.launch(store,store.token(),a.id),OK)
		var r: Dictionary = store.data.state.theft.report
		assert_eq(r.entry,entry)
		assert_eq(r.via,via)
		assert_eq(r.method,a.offer.method)
		assert_eq(r,Api.Visit.player_run(before.state))
		assert_eq(slots.open(0),OK)
		Api.Clock.finish(a.id)
		assert_eq(Api.reveal(slots.store,slots.store.token(),a.id),OK)
	else:
		assert_eq(Api.launch(store,store.token(),a.id),ERR_UNAVAILABLE)
		assert_eq_deep(store.snapshot(),before)
		assert_eq(Api.abandon(store,store.token(),a.id),OK)
	assert_false(slots.store.data.state.has("route"))


func test_late_draft_and_expiry() -> void:
	var store := slots.store
	assert_eq(Api.sign_offer(store,store.token(),0),OK)
	var s: Dictionary = store.data.state
	var a: Dictionary = s.board.active
	var gate: Array = Api.Visit.zones(s).entries[0]
	assert_eq(Api.save_route(store,store.token(),a.id,gate,[]),OK)
	var next := store.snapshot()
	next.state.minute += 721
	assert_eq(store.commit(next.ledger.seq+1,{"wait":721},next,{}),OK)
	assert_eq(Api.Visit.forecast(store.data.state),{})
	assert_eq(Api.save_route(store,store.token(),a.id,[],[]),ERR_UNAVAILABLE)
	assert_eq(Api.launch(store,store.token(),a.id),ERR_UNAVAILABLE)
	next = store.snapshot()
	next.state.minute = a.deadline
	assert_eq(store.commit(next.ledger.seq+1,{"end":true},next,{}),OK)
	assert_false(store.data.state.has("route"))
	assert_false(store.data.state.board.has("active"))


func test_new_route_requires_aware_reader_and_valid_contract() -> void:
	var store := slots.store
	assert_eq(Api.sign_offer(store,store.token(),0),OK)
	var legacy := store.snapshot()
	var a: Dictionary = legacy.state.board.active
	var gate: Array = Api.Visit.zones(legacy.state).entries[0]
	assert_eq(store._current.offer_schema,5)
	assert_eq(Api.save_route(store,store.token(),a.id,gate,[]),OK)
	assert_eq(store._current.offer_schema,5)
	assert_true(store._valid(store.snapshot()))
	var broken := store.snapshot()
	broken.state.route.id = "other"
	assert_false(store._valid(broken))
	broken.state.route.id = a.id
	broken.state.route.method = "quiet"
	assert_false(store._valid(broken))
	broken.state.trained = false
	assert_eq(Api.Visit.zones(broken.state),{})
	assert_eq(Api.Visit.forecast(broken.state),{})
	assert_eq(Api.abandon(store,store.token(),a.id),OK)
	assert_false(store.data.state.has("route"))


func test_route_commit_requires_exact_request_and_only_route_change() -> void:
	var store := slots.store
	assert_eq(Api.sign_offer(store,store.token(),0),OK)
	var before := store.snapshot()
	var id: String = before.state.board.active.id
	var gates: Array = Api.Visit.zones(before.state).entries
	var request := {"kind":"board/route","id":id,"base":before.base,"entry":gates[0],"via":[]}
	var seq: int = before.ledger.seq+1
	var next := before.duplicate(true)
	next.state.route = {"id":id,"entry":gates[0],"via":[]}
	for patch: Dictionary in [{"id":"other"},{"entry":gates[1]},{"via":gates[1]},{"base":{}}]:
		assert_eq(store.commit(seq,request.merged(patch,true),next,{}),ERR_INVALID_DATA)
		assert_eq_deep(store.snapshot(),before)
		if store.rev != before.base.rev:
			return
	for candidate: Dictionary in [before.duplicate(true),next.duplicate(true)]:
		candidate.state.profile.gold += 100
		assert_eq(store.commit(seq,request,candidate,{}),ERR_INVALID_DATA)
		assert_eq_deep(store.snapshot(),before)
	var modified := next.duplicate(true)
	modified.ledger.rights["unrelated"] = {"gold":100,"claimed":false}
	assert_eq(store.commit(seq,request,modified,{}),ERR_INVALID_DATA)
	assert_eq(store.commit(seq,request,next,{"gold":100}),ERR_INVALID_DATA)
	assert_eq(store.commit(seq,request,next,{}),OK)
	assert_eq(store.commit(seq,request,next,{}),OK)
	assert_eq(store.rev,before.base.rev+1)
	assert_eq(Api.save_route(store,store.token(),id,[],[]),OK)
	assert_false(store.data.state.has("route"))
