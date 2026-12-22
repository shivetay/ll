extends GutTest

const Fake = preload("countdown_clock.gd")
const P = preload("res://meta/player.gd")
var original: String


func before_each() -> void:
	original = SaveService.directory
	SaveService.directory = "user://hero_%s_%s" % [OS.get_process_id(), Time.get_ticks_usec()]
	assert_eq(ProfileService.initialize(), OK)


func after_each() -> void:
	SaveService.directory = original


func test_identity_single_grant_and_stale_purchase() -> void:
	var op := ["create", "Runa", 2, 1]
	var rev := ProfileService.slots.store.token()
	assert_eq(ProfileService.change(op, rev), OK)
	assert_ne(ProfileService.change(op, rev), OK)
	assert_eq(ProfileService.initialize(), OK)
	assert_eq(ProfileService.snapshot().gold, 90)
	var store := ProfileService.slots.store
	var next := store.snapshot()
	P.reward(next.state, 500, 300)
	assert_eq(store.commit(next.ledger.seq + 1, {"test": 1}, next, {}), OK)
	rev = store.token()
	assert_eq(ProfileService.change(["buy", 5, 1], rev), OK)
	assert_ne(ProfileService.change(["buy", 5, 2], rev), OK)
	assert_eq(ProfileService.initialize(), OK)
	assert_eq(ProfileService.snapshot().skill_points, 4)
	assert_eq(ProfileService.slots.store.data.state.ranks[5], 1)


func test_m1_frozen_bonuses_and_only_one_real_payout() -> void:
	assert_eq(ProfileService.change(["create", "Runa", 0, 0], ProfileService.slots.store.token()), OK)
	assert_eq(ProfileService.open_recon(), OK)
	var active := ProfileService.active(true)
	var plan: Dictionary = active.scenario.plan.duplicate(true)
	plan.selected = 0
	assert_eq(active.view.rules.hero.noise, 5)
	assert_eq(ProfileService.visit(plan, false, true), OK)
	assert_eq(ProfileService.collect(), ERR_BUSY)
	assert_eq(Fake.complete(active), OK)
	assert_eq(ProfileService.collect(), OK)
	assert_eq(ProfileService.snapshot().xp, 48)
	assert_eq(ProfileService.snapshot().gold, 127)
	assert_eq(ProfileService.initialize(), OK)
	assert_eq(ProfileService.open_recon(), OK)
	assert_eq(ProfileService.collect(), OK)
	assert_eq(ProfileService.snapshot().xp, 48)
	assert_eq(ProfileService.snapshot().reputation, 9)
	assert_false(ProfileService.active(false).view.rules.has("hero"))


func test_lost_response_and_migration_from_v1() -> void:
	SaveService.directory += "_old"
	var old := preload("res://core/profile.gd").initial()
	old.merge({"gold":127,"xp":54,"level":3,"skill_points":2}, true)
	assert_eq(SaveService.write_slot(old), OK)
	assert_eq(ProfileService.initialize(), OK)
	var store := ProfileService.slots.store
	store.cut = "response"
	assert_eq(ProfileService.change(["create","Marek",2,1],store.token()), OK)
	assert_eq(ProfileService.initialize(), OK)
	assert_eq(ProfileService.snapshot(), old)
	assert_true(ProfileService.slots.store.data.state.hero.legacy)
	assert_eq(ProfileService.change(["buy",7,1],ProfileService.slots.store.token()), OK)
	assert_eq(ProfileService.initialize(), OK)
	assert_eq(ProfileService.snapshot().skill_points, 1)


func test_dry_runs_do_not_award_and_discount_survives_reload() -> void:
	assert_eq(ProfileService.change(["create","Runa",1,1],ProfileService.slots.store.token()), OK)
	var store := ProfileService.slots.store
	var next := store.snapshot()
	P.reward(next.state, 2884, 0)
	P.buy(next.state, 6, 1)
	P.buy(next.state, 7, 1)
	assert_eq(store.commit(next.ledger.seq + 1, {"test": 2}, next, {}), OK)
	assert_eq(ProfileService.open_recon(), OK)
	var run := ProfileService.recon
	var offer := run.offer("FILE")
	assert_eq(offer.price, 13)
	assert_eq(run.apply(offer), OK)
	assert_eq(ProfileService.open_recon(), OK)
	var active := ProfileService.active(true)
	var plan: Dictionary = active.scenario.plan.duplicate(true)
	plan.selected = 0
	var action := preload("res://sim/plan/actions.gd").new(active.view,"seal",plan.start_min)
	assert_eq(action.quote(["A08","pick"]).chance, 6800)
	assert_eq(ProfileService.visit(plan,true,true), OK)
	assert_eq(ProfileService.collect(), OK)
	assert_eq(ProfileService.snapshot().xp, 2884)
	assert_eq(ProfileService.snapshot().gold, 55)


func test_courtyard_frozen_intent_survives_restart_and_pays_once() -> void:
	assert_eq(ProfileService.change(["create","Runa",0,0],ProfileService.slots.store.token()), OK)
	assert_eq(ProfileService.open_recon(), OK)
	var run := ProfileService.recon
	assert_eq(run.apply(run.variant()), OK)
	assert_eq(run.apply(run.trip(["south"],0,60)), OK)
	var active := ProfileService.active(true)
	var plan: Dictionary = active.scenario.plan.duplicate(true)
	plan.selected = 0
	plan.start_min = 1680
	plan.entry = "south"
	plan.steps = [["move", "bell"], ["A05", "sleep"]] + plan.steps
	assert_eq(active.prepare(plan,false), OK)
	assert_eq(ProfileService.initialize(), OK)
	assert_eq(ProfileService.open_recon(), OK)
	var resumed := ProfileService.active(true)
	assert_eq(Fake.complete(resumed), OK)
	assert_true(resumed.report().courtyard)
	assert_eq(resumed.report().contract, "DONE")
	assert_eq(resumed.report().player.origin, 0)
	assert_eq(ProfileService.collect(), OK)
	var first := ProfileService.snapshot()
	assert_eq(first.xp, 44)
	assert_eq(ProfileService.collect(), OK)
	assert_eq(ProfileService.snapshot(), first)


func test_level_penalty_and_stale_report_rejected_after_reload() -> void:
	var store := ProfileService.slots.store
	assert_eq(ProfileService.change(["create","Runa",3,1],store.token()), OK)
	var next := store.snapshot()
	P.reward(next.state, 694, 0)
	assert_eq(store.commit(next.ledger.seq + 1, {"test": 4}, next, {}), OK)
	assert_eq(ProfileService.open_recon(), OK)
	var active := ProfileService.active(true)
	var plan: Dictionary = active.scenario.plan.duplicate(true)
	plan.selected = 0
	assert_eq(ProfileService.visit(plan,false,true), OK)
	assert_eq(Fake.complete(active), OK)
	store.cut = "response"
	assert_eq(ProfileService.collect(), OK)
	assert_eq(ProfileService.initialize(), OK)
	assert_eq(ProfileService.open_recon(), OK)
	assert_eq(ProfileService.snapshot().xp, 718)
	assert_eq(ProfileService.snapshot().gold, 98)
	assert_eq(ProfileService.snapshot().reputation, 4)
	var copy := ProfileService.recon.slots.store.snapshot()
	copy.visits.history[0].report.player.origin = 10
	assert_eq(ProfileService.recon.slots.store.commit(copy.ledger.seq + 1, {"invalid":1}, copy, {}), ERR_INVALID_DATA)


func test_pre_billing_report_keeps_legacy_amount_across_reopen() -> void:
	assert_eq(ProfileService.change(["create","Runa",0,0],ProfileService.slots.store.token()),OK)
	assert_eq(ProfileService.open_recon(),OK)
	var run := ProfileService.active(true)
	var plan: Dictionary = run.scenario.plan.duplicate(true)
	plan.selected = 0
	assert_eq(ProfileService.visit(plan,false,true),OK)
	assert_eq(Fake.complete(run),OK)
	var next := run.store.snapshot()
	next.visits.history.back().report.player.erase("billing")
	next.visits.player.erase("billing")
	assert_eq(run.store.commit(next.ledger.seq+1,{"legacy":true},next,{}),OK)
	for i in 2:
		assert_eq(ProfileService.initialize(),OK)
		assert_eq(ProfileService.open_recon(),OK)
		assert_eq(ProfileService.snapshot().xp,42)
		assert_eq(ProfileService.snapshot().gold,120)
		assert_false(ProfileService.slots.store.data.state.has("billing"))


func test_two_scouts_count_a_day_and_grant_one_xp_bonus() -> void:
	assert_eq(ProfileService.change(["create","Runa",0,0],ProfileService.slots.store.token()),OK)
	var store := ProfileService.slots.store
	var next := store.snapshot()
	next.state.profile.heat = 50
	assert_eq(store.commit(next.ledger.seq+1,{"test":"heat"},next,{}),OK)
	assert_eq(ProfileService.open_recon(),OK)
	var run := ProfileService.recon
	for site in ["south","bell"]:
		assert_eq(run.apply(run.trip([site],0,60)),OK)
	var plan: Dictionary = run.journey.scenario.plan.duplicate(true)
	plan.selected = 0
	plan.start_min = 2400
	assert_eq(ProfileService.visit(plan,false,true),OK)
	assert_eq(Fake.complete(run.journey),OK)
	assert_eq(ProfileService.collect(),OK)
	assert_eq(ProfileService.initialize(),OK)
	assert_eq(ProfileService.open_recon(),OK)
	assert_eq(ProfileService.slots.store.data.state.billing.minutes,0)
	assert_eq(ProfileService.snapshot().heat,36)
	assert_eq(ProfileService.snapshot().xp,53)


func test_cold_reopen_waits_for_profile_commit_after_reveal() -> void:
	assert_eq(ProfileService.change(["create","Runa",0,0],ProfileService.slots.store.token()),OK)
	assert_eq(ProfileService.open_recon(),OK)
	var run := ProfileService.recon
	var plan: Dictionary = run.journey.scenario.plan.duplicate(true)
	plan.selected = 0
	assert_eq(ProfileService.visit(plan,false,true),OK)
	var id: String = run.slots.store.data.visits.id
	Fake.elapse(run.journey)
	ProfileService.slots.store.cut = "manifest"
	assert_ne(ProfileService.reveal_recon(run,id),OK)
	assert_eq(ProfileService.initialize(),OK)
	ProfileService.slots.store.cut = "manifest"
	assert_ne(ProfileService.open_recon(),OK)
	assert_null(ProfileService.recon)
	assert_eq(ProfileService.snapshot().gold,55)
	ProfileService.slots.store.cut = ""
	assert_eq(ProfileService.open_recon(),OK)
	assert_eq(ProfileService.recon.journey.report().visit_id,id)
	assert_eq(ProfileService.snapshot().gold,127)
	assert_eq(ProfileService.collect(),OK)
	assert_eq(ProfileService.snapshot().gold,127)
