extends GutTest

const Clock = preload("countdown_clock.gd")
var old: String


func before_each() -> void:
	old = SaveService.directory
	SaveService.directory = "user://storm_%s_%s" % [OS.get_process_id(),Time.get_ticks_usec()]
	assert_eq(ProfileService.initialize(),OK)
	assert_eq(ProfileService.change(["create","Runa",0,0],ProfileService.slots.store.token()),OK)
	assert_eq(ProfileService.open_recon(),OK)


func after_each() -> void:
	SaveService.directory = old


func state() -> Dictionary:
	return ProfileService.slots.store.data.state


func seed_losses(n: int) -> void:
	var store := ProfileService.slots.store
	var next := store.snapshot()
	next.state.billing = {"entries":{},"minutes":0,"losses":n}
	next.state.profile.gold = 0
	next.state.profile.heat = 100
	next.state.fatigue = 100
	assert_eq(store.commit(next.ledger.seq+1,{"losses":n},next,{}),OK)


func test_threshold_stale_offer_cancel_and_rest() -> void:
	var run := ProfileService.recon
	seed_losses(2)
	assert_false(run.storm_offer(false).allowed)
	seed_losses(3)
	var stale := run.storm_offer(true)
	assert_true(stale.allowed)
	assert_eq(ProfileService.change(["rest"],ProfileService.slots.store.token()),OK)
	assert_eq(state().fatigue,0)
	assert_eq(state().profile.gold,0)
	assert_eq(state().profile.heat,100)
	assert_ne(run.confirm(stale),OK)
	assert_eq(run.confirm(run.storm_offer(true)),OK)
	assert_true(ProfileService.main_occupied())
	assert_true(run.journey.view.rules.storm)
	assert_false(run.journey.view.rules.training_kit)
	assert_eq(run.confirm(run.storm_offer(true,true)),OK)
	assert_false(ProfileService.main_occupied())
	assert_false(run.journey.view.rules.has("storm"))
	assert_eq(state().billing.losses,3)


func test_castle_survives_reload_and_pays_once() -> void:
	seed_losses(5)
	var run := ProfileService.recon
	assert_eq(run.confirm(run.storm_offer(false)),OK)
	assert_eq(ProfileService.initialize(),OK)
	assert_eq(ProfileService.open_recon(),OK)
	run = ProfileService.recon
	assert_eq(run.slots.store.data.state.storm.tier,5)
	var plan: Dictionary = run.journey.scenario.plan.duplicate(true)
	plan.selected = 0
	assert_eq(ProfileService.visit(plan,false,true),OK)
	assert_eq(state().profile.gold,0)
	assert_eq(state().billing.losses,5)
	assert_eq(Clock.complete(run.journey),OK)
	assert_eq(ProfileService.collect(),OK)
	assert_eq(run.journey.report().contract,"DONE")
	assert_eq(state().billing.losses,0)
	assert_eq(state().profile.gold,64)
	assert_eq(state().profile.xp,48)
	assert_eq(ProfileService.collect(),OK)
	assert_eq(state().profile.gold,64)
	assert_false(run.storm_offer(true).allowed)
	assert_eq(run.restart(),OK)
	assert_false(run.journey.view.rules.has("storm"))


func test_yard_kit_is_private_and_never_uses_own_pick() -> void:
	seed_losses(4)
	assert_eq(ProfileService.change(["equip","1"],ProfileService.slots.store.token()),OK)
	var run := ProfileService.recon
	assert_eq(run.confirm(run.storm_offer(true)),OK)
	assert_true(run.panel().courtyard)
	var view := run.journey.view
	assert_true(view.rules.training_kit)
	assert_eq(view.rules.hero.gear.pick,"")
	var plan: Dictionary = run.journey.scenario.plan.duplicate(true)
	plan.selected = 0
	plan.steps.insert(1,["A08","pick"])
	assert_eq(ProfileService.visit(plan,false,true),OK)
	assert_eq(run.slots.store.data.visits.player.storm,4)
	assert_eq(Clock.complete(run.journey),OK)
	assert_eq(ProfileService.collect(),OK)
	assert_eq(state().goods.tools["1"].hp,100)
	assert_eq(state().goods.selected,"1")
	assert_eq(state().goods.tools.size(),3)
	assert_eq(run.restart(),OK)
	assert_eq(run.journey.view.rules.hero.gear.pick,"1")


func test_three_real_losses_unlock_both_maps_without_replaying_rewards() -> void:
	var run := ProfileService.recon
	for n in range(1,4):
		if n > 1:
			assert_eq(run.restart(),OK)
		assert_eq(run.apply(run.variant()),OK)
		assert_eq(run.apply(run.trip(["south"],0,60)),OK)
		var plan: Dictionary = run.journey.scenario.plan.duplicate(true)
		plan.selected = 0
		assert_eq(ProfileService.visit(plan,false,true),OK)
		assert_eq(Clock.complete(run.journey),OK)
		assert_eq(ProfileService.collect(),OK)
		assert_eq(ProfileService.collect(),OK)
		var r := run.journey.report()
		assert_eq(r.contract,"FAILED")
		assert_eq(state().billing.entries[r.visit_id].get("losses"),n)
		assert_eq(run.storm_offer(true).allowed,n>=3)
	assert_eq(run.confirm(run.storm_offer(false)),OK)
	assert_eq(state().billing.losses,3)
	assert_false(run.panel().courtyard)
	assert_true(run.journey.view.rules.storm)
	assert_eq(run.journey.archive().size(),3)


func test_no_abandon_penalty_even_after_reload() -> void:
	seed_losses(3)
	var run := ProfileService.recon
	assert_eq(run.confirm(run.storm_offer(true)),OK)
	var plan: Dictionary = run.journey.scenario.plan.duplicate(true)
	plan.selected = 0
	assert_eq(ProfileService.visit(plan,false,true),OK)
	assert_eq(Clock.complete(run.journey),OK)
	assert_eq(ProfileService.collect(),OK)
	var first := run.journey.report()
	assert_eq(first.contract,"ACTIVE")
	var snapshot := ProfileService.snapshot()
	assert_eq(run.restart(),OK)
	assert_eq(ProfileService.initialize(),OK)
	assert_eq(ProfileService.open_recon(),OK)
	assert_eq(ProfileService.snapshot(),snapshot)
	assert_eq(state().billing.losses,3)
	assert_eq(state().billing.entries[first.visit_id+"/abandoned"].reason,"waived")
	assert_true(ProfileService.recon.storm_offer(false).allowed)


func test_second_visit_is_frozen_and_draft_can_be_abandoned() -> void:
	seed_losses(4)
	var run := ProfileService.recon
	run.slots.store.cut = "response"
	assert_eq(run.confirm(run.storm_offer(true)),OK)
	var plan: Dictionary = run.journey.scenario.plan.duplicate(true)
	plan.selected = 0
	assert_eq(ProfileService.visit(plan,false,true),OK)
	assert_eq(Clock.complete(run.journey),OK)
	assert_eq(ProfileService.collect(),OK)
	var first := run.journey.report()
	assert_eq(run.revise(first.visit_id,0),OK)
	assert_true(run.storm_retry())
	assert_true(run.journey.view.rules.training_kit)
	assert_false(run.storm_offer(false).allowed)
	assert_eq(run.confirm({"kind":"reset"}),OK)
	assert_eq(state().billing.entries[first.visit_id+"/abandoned"].reason,"waived")
	assert_eq(state().billing.losses,4)
	assert_false(run.journey.view.rules.has("storm"))


func test_dog_loses_scent_and_weather_is_deterministic() -> void:
	seed_losses(5)
	var run := ProfileService.recon
	assert_eq(run.confirm(run.storm_offer(true)),OK)
	var data := run.journey.scenario
	var yard := preload("res://sim/ai/courtyard.gd").new(data.location,960)
	var guards := preload("res://sim/ai/guard_visit.gd").new()
	var security := preload("res://sim/ai/visit_security.gd").new()
	var point := Vector2i(data.location.points.west[0],data.location.points.west[1])
	guards.storm = true
	yard.advance(1,[point],[],guards,security,true)
	assert_eq(yard.dog.strength(point,1),0)
	guards.storm = false
	yard.advance(2,[point],[],guards,security,true)
	assert_eq(yard.dog.strength(point,2),1000)
	var a := preload("res://sim/visit/heist.gd").execute(data,-1,[],{"storm":true})
	var b := preload("res://sim/visit/heist.gd").execute(data,-1,[],{"storm":true})
	assert_true(a.has("trace"))
	assert_eq_deep(a,b)


func test_other_profile_cannot_take_over_or_cancel() -> void:
	seed_losses(3)
	var run := ProfileService.recon
	assert_eq(run.confirm(run.storm_offer(false)),OK)
	assert_eq(ProfileService.initialize(false,1),OK)
	assert_eq(ProfileService.change(["create","Marek",0,0],ProfileService.slots.store.token()),OK)
	assert_eq(ProfileService.open_recon(),OK)
	run = ProfileService.recon
	assert_false(run.journey.can_edit())
	assert_false(run.storm_offer(false,true).allowed)
	assert_eq(ProfileService.initialize(),OK)
	assert_eq(ProfileService.open_recon(),OK)
	assert_true(ProfileService.recon.journey.can_edit())


func test_free_yard_success_with_scout_and_memory_trial_at_zero_gold() -> void:
	seed_losses(5)
	var run := ProfileService.recon
	assert_eq(run.confirm(run.storm_offer(true)),OK)
	assert_eq(run.apply(run.trip(["south"],0,60)),OK)
	var plan: Dictionary = run.journey.scenario.plan.duplicate(true)
	plan.selected = 0
	plan.start_min = 1680
	plan.entry = "south"
	plan.steps = [["move","bell"],["A05","sleep"]] + plan.steps
	var view := run.journey.view
	plan.bag = run.journey.Bag.suggest(plan,view.rules.gold,view)
	const Forecast = preload("res://sim/plan/forecast.gd")
	var snapshot := run.slots.store.snapshot()
	var sample := Forecast.sample(view.snapshot(),plan,0,true)
	assert_false(sample.is_empty())
	assert_eq_deep(Forecast.sample(view.snapshot(),plan,0,true),sample)
	assert_eq_deep(run.slots.store.snapshot(),snapshot)
	assert_eq(state().profile.gold,0)
	assert_eq(ProfileService.visit(plan,false,true),OK)
	assert_eq(Clock.complete(run.journey),OK)
	assert_eq(ProfileService.collect(),OK)
	assert_eq(run.journey.report().contract,"DONE")
	assert_eq(state().billing.losses,0)
	assert_gt(state().profile.gold,0)


func test_second_visit_survives_hidden_restart_and_rejects_tier_change() -> void:
	seed_losses(3)
	var run := ProfileService.recon
	assert_eq(run.confirm(run.storm_offer(true)),OK)
	var plan: Dictionary = run.journey.scenario.plan.duplicate(true)
	plan.selected = 0
	assert_eq(ProfileService.visit(plan,false,true),OK)
	assert_eq(Clock.complete(run.journey),OK)
	assert_eq(ProfileService.collect(),OK)
	assert_eq(run.revise(run.journey.report().visit_id,0),OK)
	assert_eq(ProfileService.visit(run.slots.store.data.state.draft,false,true),OK)
	var bad := run.slots.store.snapshot()
	bad.state.storm.tier = 5
	assert_eq(run.slots.store.commit(bad.ledger.seq+1,{"bad":"tier"},bad,{}),ERR_INVALID_DATA)
	assert_eq(ProfileService.initialize(),OK)
	assert_eq(ProfileService.open_recon(),OK)
	run = ProfileService.recon
	assert_true(run.journey.counting())
	assert_eq(Clock.complete(run.journey),OK)
	assert_eq(ProfileService.collect(),OK)
	assert_eq(run.journey.report().player.storm,3)
	assert_eq(run.journey.report().number,2)
	assert_eq(state().billing.losses,4)
	assert_true(run.storm_offer(false).allowed)
