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


func test_no_starting_xp_daily_limit_and_resume() -> void:
	assert_eq(act(["train","A08"]), OK)
	if not state().has("goods"):
		return
	assert_ne(act(["train","A11"]), OK)
	assert_eq(state().goods.session.xp, 0)
	var time: int = state().minute
	var id: String = state().goods.session.id
	ProfileService.Economy.starts[id] -= 400000
	assert_eq(ProfileService.training_tick(true), OK)
	ProfileService.Economy.starts.clear()
	assert_eq(ProfileService.initialize(), OK)
	assert_between(ProfileService.Economy.left(state().goods.session), 498000, 500000)
	for i in 3:
		if i > 0:
			assert_eq(act(["train","A08"]), OK)
		ProfileService.Economy.starts[state().goods.session.id] -= 900000
		assert_eq(ProfileService.training_tick(), OK)
		assert_eq(ProfileService.training_tick(), OK)
	assert_eq(state().minute, time)
	assert_eq(state().profile.xp, 0)
	assert_eq(state().goods.form.card, "A08")
	assert_ne(act(["train","A08"]), OK)


func test_closed_contract_unlocks_one_payout_and_preserves_newer_form() -> void:
	assert_eq(act(["train","A08"]), OK)
	if not state().has("goods"):
		return
	ProfileService.Economy.starts[state().goods.session.id] -= 900000
	assert_eq(ProfileService.training_tick(), OK)
	assert_eq(ProfileService.open_recon(), OK)
	var run := ProfileService.recon
	assert_eq(run.journey.view.rules.hero.tests.A08, 3)
	var plan: Dictionary = run.journey.scenario.plan.duplicate(true)
	plan.selected = 0
	assert_eq(ProfileService.visit(plan,false,true), OK)
	assert_eq(act(["train","A11"]), OK)
	ProfileService.Economy.starts[state().goods.session.id] -= 900000
	assert_eq(ProfileService.training_tick(), OK)
	assert_eq(Fake.complete(run.journey), OK)
	assert_eq(ProfileService.collect(), OK)
	assert_eq(state().goods.form.card, "A11")
	assert_eq(act(["train","A08"]), OK)
	assert_eq(state().goods.session.xp, 5)
	ProfileService.Economy.starts[state().goods.session.id] -= 900000
	assert_eq(ProfileService.training_tick(), OK)
	assert_eq(ProfileService.initialize(), OK)
	assert_eq(ProfileService.open_recon(), OK)
	assert_eq(state().profile.xp, 53)
	assert_eq(act(["train","A08"]), OK)
	assert_eq(state().goods.session.xp, 0)
