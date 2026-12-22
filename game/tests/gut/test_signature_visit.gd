extends GutTest

const Clock = preload("res://core/offline/countdown.gd")
var old: String


func before_each() -> void:
	old = SaveService.directory
	SaveService.directory = "user://k4_%s_%s" % [OS.get_process_id(),Time.get_ticks_usec()]
	assert_eq(ProfileService.initialize(),OK)
	var store := ProfileService.slots.store
	assert_eq(ProfileService.change(["create","Runa",2,0],store.token()),OK)
	assert_ne(change(["contract","accept","K4.1"]),OK)
	var next := store.snapshot()
	next.state.trained = true
	next.state.profile.gold = 300
	ProfileService.Player.reward(next.state,0,100)
	assert_eq(store.commit(2,{"test":"trained"},next,{}),OK)
	assert_eq(ProfileService.open_recon(),OK)


func after_each() -> void:
	SaveService.directory = old


func state() -> Dictionary:
	return ProfileService.slots.store.data.state


func change(command: Array) -> Error:
	return ProfileService.change(command,ProfileService.slots.store.token())


func test_missed_interview_closes_without_replacing_hugo_or_awarding_m1() -> void:
	assert_eq(change(["library","job",false]),OK)
	assert_eq(change(["contract","accept","K4.1"]),OK)
	var id: String = state().contract.id
	assert_eq(change(["layout",id,false]),OK)
	var draft := ProfileService.k4_plan()
	draft.start_min = 1980
	assert_eq(change(["k4","launch",id,draft]),OK)
	Clock.finish(state().k4.pending.id)
	assert_eq(ProfileService.initialize(),OK)
	assert_eq(change(["k4","reveal",id,{}]),OK)
	assert_eq(state().contract.status,"failed")
	assert_eq(state().k4.history[0].contract,"FAILED")
	assert_eq(state().contract.receipt,state().contract.key)
	assert_eq(state().minute,2400)
	assert_eq(ProfileService.Player.Library.status(state(),"job"),"active")
	assert_eq(state().profile.gold,300)
	assert_eq(ProfileService.initialize(),OK)
	assert_eq(ProfileService.open_recon(),OK)
	assert_eq(ProfileService.collect(),OK)
	assert_eq(state().contract.status,"failed")


func test_castle_two_visits() -> void:
	_play(false)


func test_courtyard_two_visits() -> void:
	_play(true)


func _play(yard: bool) -> void:
	assert_eq(change(["contract","accept","K4.1"]),OK)
	var id: String = state().contract.id
	assert_eq(change(["contract","scout",id]),OK)
	assert_eq(change(["layout",id,yard]),OK)
	if not state().has("k4"):
		return
	assert_ne(change(["layout",id,not yard]),OK)
	for i in 2:
		var plan: Dictionary = ProfileService.k4_plan()
		assert_eq(change(["k4","draft",id,plan]),OK)
		assert_eq(ProfileService.initialize(),OK)
		assert_eq(ProfileService.open_recon(),OK)
		assert_eq(state().k4.draft,plan)
		ProfileService.slots.store.cut = "response"
		assert_eq(change(["k4","launch",id,plan]),OK)
		assert_ne(change(["k4","launch",id,plan]),OK)
		assert_eq(state().profile.gold,300)
		assert_false(state().billing.entries.has(state().k4.pending.id))
		var bad := state().duplicate(true)
		bad.k4.pending.report.owner = "other"
		assert_false(ProfileService.Signature.valid(bad,ProfileService.slots.store.id))
		bad = state().duplicate(true)
		bad.k4.map.grid[1] = "#######"
		assert_false(ProfileService.Signature.valid(bad,ProfileService.slots.store.id))
		assert_ne(change(["contract","abandon",id]),OK)
		assert_ne(change(["k4","reveal",id,{}]),OK)
		Clock.finish(state().k4.pending.id)
		assert_eq(ProfileService.initialize(),OK)
		assert_eq(ProfileService.open_recon(),OK)
		ProfileService.slots.store.cut = "response"
		assert_eq(change(["k4","reveal",id,{}]),OK)
		assert_ne(change(["k4","reveal",id,{}]),OK)
		assert_eq(state().k4.history.size(),i+1)
		var r: Dictionary = state().k4.history.back()
		assert_true(r.seal)
		assert_eq(r.courtyard,yard)
		assert_eq(r.contract,"ACTIVE" if i==0 else "DONE",str([r.code,r.effects,r.timeline]))
		assert_eq(state().contract.proofs.size(),i+1)
		assert_eq(state().minute,1680+1440*(i+1))
		if r.contract == "FAILED":
			return
	assert_eq(state().contract.receipt,state().contract.key)
	assert_eq(state().profile.gold,516)
	assert_eq(state().profile.xp,129)
	assert_eq(state().profile.reputation,124)
	assert_eq(state().billing.entries.size(),2)
	assert_eq(state().billing.entries[state().k4.history.back().visit_id].bags,3)
	assert_eq(state().billing.entries[state().k4.history.back().visit_id].loot,"delivered")
	assert_eq(ProfileService.initialize(),OK)
	assert_eq(state().contract.status,"done")
