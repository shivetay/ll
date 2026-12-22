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


func start_session() -> void:
	assert_eq(act(["train","A08"]), OK)


func due() -> void:
	ProfileService.Economy.starts[state().goods.session.id] -= 900001


func boot_plan() -> Control:
	var b = preload("res://ui/boot/boot.tscn").instantiate()
	add_child_autofree(b)
	b._open_recon()
	b._open_plan(true)
	return b


func test_bonus_after_memory_trial_matches_execution() -> void:
	start_session()
	var b := boot_plan()
	b.screen.editor.steps.insert(1,["A08","pick"])
	b.screen._refresh()
	b.screen._request(true, b.screen._next_operation)
	assert_false(b.screen._report.is_empty())
	due()
	b._process(1.0)
	b.screen._back()
	var a = preload("res://sim/plan/actions.gd").new(b.screen.board.view,"seal",960)
	var chance: int = a.quote(["A08","pick"]).chance
	assert_eq(chance, 6300)
	b._visit({},false,2)
	assert_eq(ProfileService.recon.slots.store.data.visits.pending.report.timeline[1].chance, chance)


func test_completion_preserves_unsaved_time() -> void:
	start_session()
	var b := boot_plan()
	b.screen.tools.open_time(1234)
	b.screen._refresh()
	due()
	b._process(1.0)
	assert_eq(b.screen.tools.panel, "time")
	assert_eq(b.screen.tools.minute, 1234)


func test_failed_collection_cannot_reuse_form_after_reset() -> void:
	start_session()
	due()
	assert_eq(ProfileService.training_tick(), OK)
	var b := boot_plan()
	## Odtwórz zaległe rozliczenie wcześniejszego zapisu. Nowy licznik
	## blokuje przejście do resetu do czasu udanego zapisu profilu.
	var run := ProfileService.recon
	assert_eq(ProfileService.visit(b.screen.draft(),false,true),OK)
	assert_eq(Fake.complete(run.journey),OK)
	ProfileService.slots.store.cut = "manifest"
	assert_ne(ProfileService.collect(),OK)
	assert_false(state().goods.form.is_empty())
	ProfileService.slots.store.cut = ""
	b._close_plan()
	b.notebook._ask({"kind":"reset"})
	b.notebook._commit()
	b._open_plan(true)
	ProfileService.slots.store.cut = "manifest"
	assert_ne(ProfileService.visit(b.screen.draft(), false, true), OK)
	assert_eq(run.slots.store.data.visits.phase, "draft")
	ProfileService.slots.store.cut = ""
	b._visit({},false,1)
	assert_null(b.countdown)
	assert_eq(b.screen.tools.panel, "bag")
	b._visit({},false,2)
	assert_not_null(b.countdown)
	assert_true(run.slots.store.data.visits.player.gear.form.is_empty())
	assert_true(state().goods.form.is_empty())


func test_unearned_session_xp_is_rejected() -> void:
	start_session()
	var store := ProfileService.slots.store
	var next := store.snapshot()
	next.state.goods.session.xp = 150
	next.state.goods.sessions = 1
	assert_ne(store.commit(next.ledger.seq + 1,{"bad":1},next,{}), OK)


func test_direct_visit_finishes_due_training() -> void:
	start_session()
	assert_eq(ProfileService.open_recon(), OK)
	var run := ProfileService.recon
	var plan: Dictionary = run.journey.scenario.plan.duplicate(true)
	plan.selected = 0
	due()
	var result = ProfileService.visit(plan,false,true)
	assert_eq(result, OK)
	assert_eq(run.slots.store.data.visits.player.gear.form.get("card"), "A08")


func test_session_reservation_and_legacy_amount_bounds() -> void:
	start_session()
	var s: Dictionary = state().duplicate(true)
	var session: Dictionary = s.goods.session
	s.goods.settled["previous"] = true
	s.profile.level = 2
	session.xp = 5
	assert_false(ProfileService.Economy.valid(s))
	session.reserved = true
	assert_true(ProfileService.Economy.valid(s))
	session.xp = 10
	assert_false(ProfileService.Economy.valid(s))
	session.erase("reserved")
	assert_false(ProfileService.Economy.valid(s))
	session.erase("start_level")
	assert_true(ProfileService.Economy.valid(s))
	session.xp = 15
	assert_false(ProfileService.Economy.valid(s))
