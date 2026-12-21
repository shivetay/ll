extends GutTest

const Fake = preload("countdown_clock.gd")
const Echo = preload("res://meta/echoes.gd")
var old: String


func before_each() -> void:
	old = SaveService.directory
	SaveService.directory = "user://echo_%s_%s" % [OS.get_process_id(),Time.get_ticks_usec()]
	assert_eq(ProfileService.initialize(),OK)
	var store := ProfileService.slots.store
	assert_eq(ProfileService.change(["create","Runa",2,0],store.token()),OK)
	var next := store.snapshot()
	next.state.trained = true
	assert_eq(store.commit(2,{"test":"trained"},next,{}),OK)
	assert_eq(ProfileService.open_recon(),OK)


func after_each() -> void:
	SaveService.directory = old


func state() -> Dictionary:
	return ProfileService.slots.store.data.state


func test_both_maps_hidden_reveal_recovery_and_same_contract() -> void:
	var run := ProfileService.recon
	for yard in [false,true]:
		if yard:
			assert_eq(run.restart(),OK)
			assert_eq(run.apply(run.variant()),OK)
		var plan: Dictionary = run.journey.scenario.plan.duplicate(true)
		plan.selected = 0
		assert_eq(ProfileService.visit(plan,false,true),OK)
		var id: String = run.slots.store.data.visits.id
		assert_true(Echo.snapshot(state(),id,1).is_empty())
		assert_eq(ProfileService.collect(),ERR_BUSY)
		assert_eq(Fake.complete(run.journey),OK)
		ProfileService.slots.store.cut = "manifest"
		assert_ne(ProfileService.collect(),OK)
		assert_true(Echo.snapshot(state(),id,1).is_empty())
		assert_eq(ProfileService.initialize(),OK)
		assert_eq(ProfileService.open_recon(),OK)
		run = ProfileService.recon
		var view := Echo.snapshot(state(),id,2)
		assert_false(view.is_empty())
		if view.is_empty():
			return
		assert_eq(view.then.yard,yard)
		assert_eq(view.then.root,id)
		assert_eq(ProfileService.collect(),OK)
		assert_eq_deep(Echo.snapshot(state(),id,2),view)
		if yard:
			assert_eq(run.revise(id,0),OK)
			assert_eq(ProfileService.active(true).view.rules.get("vigilance"),view.current)
			assert_eq(ProfileService.visit(run.slots.store.data.state.draft,false,true),OK)
			assert_eq(run.slots.store.data.visits.player.get("vigilance"),view.current)
			assert_eq(Fake.complete(run.journey),OK)
			assert_eq(ProfileService.collect(),OK)
			assert_eq(Echo.snapshot(state(),id,1).contract,"FAILED")
			assert_eq(state().delivery.cycle,0)
			assert_eq(state().city.closed,2)


func test_reservation_survives_lost_reply_and_rejects_stale_price() -> void:
	var store := ProfileService.slots.store
	assert_eq(ProfileService.change(["stock","open"],store.token()),OK)
	var item: String = state().delivery.items[0]
	var before := store.token()
	store.cut = "response"
	assert_eq(ProfileService.change(["stock","hold",item],before),OK)
	assert_ne(ProfileService.change(["stock","hold",item],before),OK)
	assert_eq(ProfileService.initialize(),OK)
	assert_eq(ProfileService.open_recon(),OK)
	assert_eq(state().delivery.held,item)
	store = ProfileService.slots.store
	var token := store.token()
	assert_eq(ProfileService.change(["city","meal"],token),OK)
	assert_ne(ProfileService.change(["stock","claim",item],token),OK)
	assert_eq(state().delivery.held,item)


func test_door_checks_use_only_the_active_band() -> void:
	var guard := preload("res://sim/ai/visit_security.gd").new()
	guard.inspect_door(60,24,true,false)
	guard.inspect_door(30,49,true,false)
	guard.inspect_door(20,75,true,true)
	guard.inspect_door(30,50,false,false)
	assert_eq(guard.level,0)
	guard.inspect_door(30,50,true,false)
	assert_eq(guard.level,1)
	guard.inspect_door(60,75,true,false)
	assert_eq(guard.events.size(),1)
