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


func yard() -> String:
	var run := ProfileService.recon
	assert_eq(run.apply(run.variant()),OK)
	var plan: Dictionary = run.journey.scenario.plan.duplicate(true)
	plan.selected = 0
	assert_eq(ProfileService.visit(plan,false,true),OK)
	assert_eq(Fake.complete(run.journey),OK)
	assert_eq(ProfileService.collect(),OK)
	return run.journey.report().visit_id


func switch_slot() -> void:
	assert_eq(ProfileService.initialize(false,1),OK)
	assert_eq(ProfileService.open_recon(),OK)
	var store := ProfileService.slots.store
	assert_eq(ProfileService.change(["create","Runa",2,0],store.token()),OK)


func test_other_slot_cannot_revise_active_report() -> void:
	var id := yard()
	assert_eq(state().echoes[id].alert,25)
	switch_slot()
	assert_eq(ProfileService.recon.revise(id,0),ERR_UNAUTHORIZED)


func test_other_slot_cannot_save_or_launch_second_visit() -> void:
	var id := yard()
	assert_eq(ProfileService.recon.revise(id,0),OK)
	switch_slot()
	var run := ProfileService.recon
	var plan: Dictionary = run.slots.store.data.state.draft
	assert_eq(run.journey.save_draft(plan),ERR_UNAUTHORIZED)
	assert_eq(ProfileService.visit(plan,false,true),ERR_UNAUTHORIZED)
	assert_eq(ProfileService.initialize(false,0),OK)
	assert_eq(ProfileService.open_recon(),OK)
	assert_eq(ProfileService.visit(plan,false,true),OK)
	assert_eq(ProfileService.recon.slots.store.data.visits.player.vigilance,25)


func test_reset_freezes_echo_even_after_lost_reply_and_reopen() -> void:
	var id := yard()
	var run := ProfileService.recon
	run.slots.store.cut = "response"
	assert_eq(run.confirm({"kind":"reset"}),OK)
	assert_eq(Echo.snapshot(state(),id,3).contract,"ABANDONED")
	assert_eq(ProfileService.open_recon(),OK)
	var view := Echo.snapshot(state(),id,3)
	assert_eq(view.then.contract,"ACTIVE")
	assert_eq(view.contract,"ABANDONED")
	assert_eq(view.forecast,25)
	assert_eq(view.current,25)


func test_reset_reconciles_after_failed_profile_save_without_extra_closure() -> void:
	var id := yard()
	var before := state().duplicate(true)
	ProfileService.slots.store.cut = "manifest"
	assert_eq(ProfileService.recon.restart(),OK)
	assert_eq(ProfileService.initialize(),OK)
	assert_eq(ProfileService.open_recon(),OK)
	assert_eq(Echo.snapshot(state(),id,7).contract,"ABANDONED")
	assert_eq(state().city,before.city)
	assert_eq(state().profile,before.profile)
	var token := ProfileService.slots.store.token()
	assert_eq(ProfileService.collect(),OK)
	assert_eq(ProfileService.slots.store.token(),token)


func test_alchemy_requires_reputation_even_when_guild_rank_is_retained() -> void:
	var s:=state().duplicate(true)
	s.hero.guild = ProfileService.Player.guild(1,90)
	s.hero.highest = 1
	s.hero.earned = 1
	s.profile.skill_points = 1
	s.profile.reputation = 90
	var stock = preload("res://meta/delivery.gd")
	stock.sync(s,"seed")
	var item: String = s.delivery.items[0]
	assert_true(ProfileService.Player.valid(s))
	assert_true(item in ["potion","herbs"])
	var before := s.duplicate(true)
	assert_false(stock.apply(s,"hold",item))
	assert_eq(s,before)
	s.profile.reputation = 100
	s.profile.gold = 5
	assert_true(stock.apply(s,"hold",item))
	s.profile.reputation = 90
	s.profile.gold = 100
	assert_false(stock.apply(s,"claim",item))
	assert_true(stock.apply(s,"cancel",item))
