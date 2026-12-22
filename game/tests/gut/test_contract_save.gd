extends GutTest

const Fake = preload("countdown_clock.gd")
var old: String


func before_each() -> void:
	old = SaveService.directory
	SaveService.directory = "user://k4_%s_%s" % [OS.get_process_id(),Time.get_ticks_usec()]
	assert_eq(ProfileService.initialize(),OK)
	var store := ProfileService.slots.store
	assert_eq(ProfileService.change(["create","Runa",2,0],store.token()),OK)
	assert_ne(act("accept","K4.1"),OK)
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


func change(key: String, yard := false) -> Error:
	return ProfileService.change(["library",key,yard],ProfileService.slots.store.token())


func act(op: String, id: String) -> Error:
	return ProfileService.change(["contract",op,id],ProfileService.slots.store.token())


func test_m1_blocks_acceptance_during_countdown_report_and_continuation() -> void:
	var run := ProfileService.recon
	assert_eq(run.apply(run.variant()),OK)
	var plan: Dictionary = run.journey.scenario.plan.duplicate(true)
	plan.selected = 0
	assert_eq(ProfileService.visit(plan,false,true),OK)
	assert_ne(act("accept","K4.1"),OK)
	assert_eq(Fake.complete(run.journey),OK)
	assert_eq(ProfileService.collect(),OK)
	assert_eq(run.journey.report().contract,"ACTIVE")
	assert_ne(act("accept","K4.1"),OK)
	assert_eq(run.revise(run.journey.report().visit_id,0),OK)
	assert_ne(act("accept","K4.1"),OK)


func test_shared_clock_independent_slots_and_recovery() -> void:
	assert_eq(change("job"),OK)
	var token := ProfileService.slots.store.token()
	assert_ne(act("accept","K4.0"),OK)
	ProfileService.slots.store.cut = "response"
	assert_eq(act("accept","K4.1"),OK)
	if not state().has("contract"):
		return
	var c: Dictionary = state().contract
	assert_eq(c.deadline,state().minute+3600)
	assert_eq(state().library.job.until,state().minute+2880)
	assert_eq(ProfileService.initialize(),OK)
	assert_eq(ProfileService.open_recon(),OK)
	assert_eq(state().contract,c)
	assert_ne(act("accept","K4.1"),OK)
	assert_ne(ProfileService.change(["contract","abandon",c.id],token),OK)
	assert_ne(ProfileService.visit(ProfileService.recon.journey.scenario.plan,false,true),OK)
	assert_eq(act("abandon",c.id),OK)
	assert_eq(state().contract.receipt,c.key)
	assert_eq(state().billing.entries[c.id].reason,"abandoned")
	assert_eq(state().billing.losses,0)
	assert_ne(act("abandon",c.id),OK)
	assert_eq(ProfileService.Player.Library.status(state(),"job"),"active")


func test_failed_commit_does_not_issue_key() -> void:
	ProfileService.slots.store.cut = "manifest"
	assert_ne(act("accept","K4.1"),OK)
	assert_false(state().has("contract"))
	assert_eq(ProfileService.initialize(),OK)
	assert_eq(ProfileService.open_recon(),OK)
	assert_eq(act("accept","K4.1"),OK)


func test_city_clock_expires_hugo_first_and_returns_key_once() -> void:
	assert_eq(act("accept","K4.1"),OK)
	assert_eq(change("job"),OK)
	var id: String = state().contract.id
	assert_eq(act("scout",id),OK)
	assert_ne(act("scout",id),OK)
	for i in 2:
		assert_eq(ProfileService.change(["city","room"],ProfileService.slots.store.token()),OK)
	assert_eq(ProfileService.Player.Library.status(state(),"job"),"expired")
	assert_eq(state().contract.status,"active")
	assert_eq(ProfileService.change(["city","room"],ProfileService.slots.store.token()),OK)
	assert_eq(ProfileService.initialize(),OK)
	assert_eq(state().contract.status,"expired")
	assert_eq(state().contract.closed,state().contract.deadline)
	assert_eq(state().contract.receipt,state().contract.key)
	assert_eq(state().billing.entries[state().contract.id].reason,"expired")
	assert_eq(state().billing.losses,0)
	assert_ne(act("accept","K4.1"),OK)


func test_stage_survives_reload_and_rejects_tampering() -> void:
	assert_eq(act("accept","K4.1"),OK)
	var store := ProfileService.slots.store
	var next := store.snapshot()
	var id: String = next.state.contract.id
	assert_true(ProfileService.Player.Contract.record(next.state,id,"v1","signature",1920,60,""))
	assert_eq(store.commit(next.ledger.seq+1,{"test":"stage"},next,{}),OK)
	assert_eq(ProfileService.initialize(),OK)
	assert_eq(state().contract.proofs[0].visit,"v1")
	var altered := state().duplicate(true)
	altered.contract.terms.base[0] += 1
	assert_false(ProfileService.Player.valid(altered))
	altered = state().duplicate(true)
	altered.contract.proofs[0].entry += 60
	assert_false(ProfileService.Player.valid(altered))
