extends GutTest

const Fake = preload("countdown_clock.gd")
var old: String


func before_each() -> void:
	old = SaveService.directory
	SaveService.directory = "user://study_%s_%s" % [OS.get_process_id(),Time.get_ticks_usec()]
	assert_eq(ProfileService.initialize(),OK)
	var store := ProfileService.slots.store
	assert_eq(ProfileService.change(["create","Runa",2,0],store.token()),OK)
	assert_ne(act("buy",0),OK)
	var next := store.snapshot()
	next.state.trained = true
	ProfileService.Player.reward(next.state,200000,1600,30000)
	assert_eq(store.commit(2,{"test":"trained"},next,{}),OK)
	assert_eq(ProfileService.open_recon(),OK)


func after_each() -> void:
	SaveService.directory = old


func act(op: String, id: int, sign := -1) -> Error:
	return ProfileService.change(["study",op,id,sign],ProfileService.slots.store.token())


func state() -> Dictionary:
	return ProfileService.slots.store.data.state


func test_failed_commit_lost_response_and_duplicate_read() -> void:
	var gold: int = state().profile.gold
	ProfileService.slots.store.cut = "manifest"
	assert_ne(act("buy",0),OK)
	assert_eq(state().profile.gold,gold)
	assert_eq(ProfileService.initialize(),OK)
	assert_eq(ProfileService.open_recon(),OK)
	ProfileService.slots.store.cut = "response"
	assert_eq(act("buy",0),OK)
	assert_ne(act("buy",0),OK)
	assert_eq(state().profile.gold,gold-200)
	assert_eq(act("read",0),OK)
	assert_ne(act("read",0),OK)
	assert_ne(act("research",0),OK)
	assert_eq(act("build",1),OK)
	assert_eq(act("research",0),OK)
	assert_eq(ProfileService.initialize(),OK)
	assert_eq(ProfileService.open_recon(),OK)
	assert_ne(act("research",0),OK)
	assert_eq(state().profile.gold,gold-700)


func test_one_real_contract_finishes_reading_room_once() -> void:
	for i in [1,2,3]:
		assert_eq(act("build",i),OK)
	assert_eq(state().study.level,2)
	assert_eq(ProfileService.change(["city","room"],ProfileService.slots.store.token()),OK)
	assert_eq(state().study.remaining,1)
	var run := ProfileService.recon
	var plan: Dictionary = run.journey.scenario.plan.duplicate(true)
	plan.selected = 0
	assert_eq(ProfileService.visit(plan,false,true),OK)
	assert_ne(act("buy",0),OK)
	assert_eq(Fake.complete(run.journey),OK)
	assert_eq(ProfileService.collect(),OK)
	assert_eq(state().study.level,3)
	assert_eq(act("build",4),OK)
	assert_eq(ProfileService.collect(),OK)
	assert_eq(state().study.remaining,2)
	assert_eq(ProfileService.initialize(),OK)
	assert_eq(ProfileService.open_recon(),OK)
	assert_eq(state().study.remaining,2)


func test_archive_bonus_frozen_in_new_rumour_and_plan_quote() -> void:
	var run := ProfileService.recon
	var stale := run.offer("MAP")
	var store := ProfileService.slots.store
	var next := store.snapshot()
	var study = ProfileService.Player.Study
	for i in range(1,6):
		assert_true(study.apply(next.state,"build",i))
		for j in study.Data.STEPS[i]:
			study.advance(next.state,"DONE")
	for op in ["buy","read"]:
		assert_true(study.apply(next.state,op,3))
	assert_eq(store.commit(3,{"test":"archive"},next,{}),OK)
	assert_ne(run.confirm(stale),OK)
	assert_eq(run.offer("MAP").price,19)
	assert_eq(run.map_after_study(),17)
	assert_eq(act("research",3),OK)
	assert_eq(run.offer("MAP").price,17)
	assert_eq(run.confirm(run.offer("RUMOUR")),OK)
	var panel := run.panel()
	assert_eq(panel.notes.back().until,panel.deadline)
	assert_eq(panel.notes[1].until,1680)
	assert_eq(ProfileService.initialize(),OK)
	assert_eq(ProfileService.open_recon(),OK)
	assert_eq_deep(ProfileService.recon.panel(),panel)


func test_interrupted_translation_and_research_cannot_charge_twice() -> void:
	assert_eq(act("build",1),OK)
	assert_eq(act("buy",0),OK)
	assert_eq(act("read",0),OK)
	var before: int = state().profile.gold
	for op in ["research","translate"]:
		ProfileService.slots.store.cut = "response"
		assert_eq(act(op,0),OK)
		assert_eq(ProfileService.initialize(),OK)
		assert_eq(ProfileService.open_recon(),OK)
		assert_ne(act(op,0),OK)
	assert_eq(state().profile.gold,before-450)
