extends GutTest

const Fake = preload("countdown_clock.gd")
var old: String


func before_each() -> void:
	old = SaveService.directory
	SaveService.directory = "user://goods_%s_%s" % [OS.get_process_id(), Time.get_ticks_usec()]
	assert_eq(ProfileService.initialize(), OK)
	assert_eq(act(["create","Runa",0,0]), OK)


func after_each() -> void:
	SaveService.directory = old


func act(command: Array) -> Error:
	return ProfileService.change(command, ProfileService.slots.store.token())


func state() -> Dictionary:
	return ProfileService.slots.store.data.state


func test_optional_pick_reserved_used_and_repaired_once_for_both_variants() -> void:
	assert_eq(act(["equip","1"]), OK)
	for yard in [false,true]:
		assert_eq(state().goods.selected, "1")
		assert_eq(ProfileService.open_recon(), OK)
		var run := ProfileService.recon
		if run.complete():
			assert_eq(run.restart(), OK)
		if yard:
			assert_eq(run.apply(run.variant()), OK)
		var plan: Dictionary = run.journey.scenario.plan.duplicate(true)
		plan.selected = 0
		plan.steps.insert(1, ["A08","pick"])
		assert_eq(run.panel().gold, 120)
		assert_eq(ProfileService.visit(plan,false,true), OK)
		assert_ne(act(["sell","1"]), OK)
		assert_ne(act(["repair","1"]), OK)
		assert_eq(act(["sell","2" if not yard else "3"]), OK)
		assert_eq(ProfileService.initialize(), OK)
		assert_eq(ProfileService.open_recon(), OK)
		assert_eq(Fake.complete(ProfileService.recon.journey), OK)
		assert_eq(ProfileService.collect(), OK)
		assert_eq(ProfileService.collect(), OK)
		assert_eq(state().goods.tools["1"].hp, 95)
		var gold: int = state().profile.gold
		assert_eq(act(["repair","1"]), OK)
		assert_eq(state().profile.gold, gold - 1)
		assert_eq(state().goods.tools["1"].hp, 100)


func test_no_tool_and_dry_run_never_wear_or_pay() -> void:
	assert_eq(act(["equip","1"]), OK)
	if not state().has("goods"):
		return
	assert_eq(ProfileService.open_recon(), OK)
	var run := ProfileService.recon
	var plan: Dictionary = run.journey.scenario.plan.duplicate(true)
	plan.selected = 0
	assert_eq(ProfileService.visit(plan,true,true), OK)
	assert_eq(run.journey.save_draft(plan), OK)
	assert_eq(state().profile.gold, 55)
	assert_eq(ProfileService.visit(plan,false,true), OK)
	assert_eq(run.slots.store.data.visits.player.gear.pick, "")
	assert_eq(Fake.complete(run.journey), OK)
	assert_eq(ProfileService.collect(), OK)
	assert_eq(state().goods.tools["1"].hp, 100)
	assert_eq(state().profile.gold, 127)


func test_failure_renews_training_credit_only_when_closed() -> void:
	assert_eq(ProfileService.open_recon(), OK)
	var run := ProfileService.recon
	assert_eq(run.apply(run.variant()), OK)
	var plan: Dictionary = run.journey.scenario.plan.duplicate(true)
	plan.selected = 0
	assert_eq(ProfileService.visit(plan,false,true), OK)
	assert_eq(Fake.complete(run.journey), OK)
	assert_eq(run.journey.report().contract, "ACTIVE")
	assert_eq(ProfileService.collect(), OK)
	assert_false(state().goods.credit)
	assert_eq(run.revise(run.journey.report().visit_id, 0), OK)
	assert_eq(ProfileService.visit(run.slots.store.data.state.draft,false,true), OK)
	assert_eq(Fake.complete(run.journey), OK)
	assert_eq(run.journey.report().contract, "FAILED")
	assert_eq(ProfileService.collect(), OK)
	assert_true(state().goods.credit)
	assert_eq(state().profile.gold, 55)
