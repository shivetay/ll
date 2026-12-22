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


func test_dry_resume_and_return_to_draft() -> void:
	seed_losses(3)
	var run := ProfileService.recon
	assert_eq(run.confirm(run.storm_offer(false)),OK)
	var plan: Dictionary = run.journey.scenario.plan.duplicate(true)
	plan.selected = 0
	assert_eq(run.journey.prepare(plan,true),OK)
	assert_eq(run.slots.store.data.visits.phase,"intent")
	assert_eq(ProfileService.open_recon(),OK)
	run = ProfileService.recon
	if run == null:
		return
	assert_eq(run.journey.save_draft(plan),OK)
	assert_eq(ProfileService.visit(plan,true,true),OK)
	assert_eq(run.slots.store.data.visits.phase,"revealed")
	assert_eq(ProfileService.open_recon(),OK)
	run = ProfileService.recon
	if run == null:
		return
	assert_eq(run.journey.save_draft(plan),OK)
	assert_eq(state().billing.losses,3)
	assert_true(state().billing.entries.is_empty())
	assert_eq(ProfileService.visit(plan,false,true),OK)
	assert_eq(Clock.complete(run.journey),OK)
	assert_eq(ProfileService.collect(),OK)
	assert_eq(state().billing.entries.size(),1)


func test_foreign_profile_can_start_after_closed_visit() -> void:
	seed_losses(3)
	var run := ProfileService.recon
	assert_eq(run.confirm(run.storm_offer(false)),OK)
	var plan: Dictionary = run.journey.scenario.plan.duplicate(true)
	plan.selected = 0
	assert_eq(ProfileService.visit(plan,false,true),OK)
	assert_eq(Clock.complete(run.journey),OK)
	assert_eq(ProfileService.collect(),OK)
	assert_eq(run.journey.report().contract,"DONE")
	assert_eq(ProfileService.initialize(false,1),OK)
	assert_eq(ProfileService.change(["create","Marek",0,0],ProfileService.slots.store.token()),OK)
	assert_eq(ProfileService.open_recon(),OK)
	run = ProfileService.recon
	assert_eq(run.restart(),OK)
	assert_true(run.journey.can_edit())
	assert_false(run.journey.view.rules.has("storm"))
	assert_eq(run.journey.archive().size(),1)
	assert_eq(ProfileService.snapshot().gold,55)
	assert_eq(ProfileService.visit(plan,false,true),OK)
	assert_eq(Clock.complete(run.journey),OK)


func test_advice_matches_executed_moves() -> void:
	seed_losses(1)
	var run := ProfileService.recon
	assert_eq(run.apply(run.variant()),OK)
	assert_eq(run.apply(run.trip(["south"],0,60)),OK)
	var plan: Dictionary = run.journey.scenario.plan.duplicate(true)
	plan.selected = 0
	assert_eq(ProfileService.visit(plan,false,true),OK)
	assert_eq(Clock.complete(run.journey),OK)
	assert_eq(ProfileService.collect(),OK)
	var r := run.journey.report()
	const Panel = preload("res://ui/plan/report_panel.gd")
	assert_eq(r.contract,"FAILED")
	assert_gte(r.peak_alarm,2)
	assert_eq(Panel.advice(r),"STORM_ALARM")
	var report := {"code":"CAUGHT","security":[{"level":2,"tick":10}],
		"timeline":[{"action":"run","start_s":12}]}
	assert_eq(Panel.advice(report),"STORM_ALARM")
	report.timeline[0].start_s = 2
	assert_eq(Panel.advice(report),"STORM_QUIET")


func test_draft_cannot_upgrade_kit_and_owner_can_cancel_stale_offer() -> void:
	seed_losses(3)
	var run := ProfileService.recon
	assert_eq(run.confirm(run.storm_offer(false)),OK)
	var bad := run.slots.store.snapshot()
	bad.state.storm.tier = 5
	assert_eq(run.slots.store.commit(bad.ledger.seq+1,{"bad":"tier"},bad,{}),ERR_INVALID_DATA)
	assert_eq(ProfileService.open_recon(),OK)
	assert_false(ProfileService.recon.journey.view.rules.training_kit)
	seed_losses(2)
	assert_eq(ProfileService.open_recon(),OK)
	run = ProfileService.recon
	assert_false(run.journey.can_edit())
	assert_false(run.journey.view.rules.has("storm"))
	assert_eq(run.confirm(run.storm_offer(false,true)),OK)
	assert_true(run.journey.can_edit())
