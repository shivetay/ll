extends GutTest

const Fake = preload("countdown_clock.gd")
var old: String


func before_each() -> void:
	old = SaveService.directory
	SaveService.directory = "user://inbox_%s_%s" % [OS.get_process_id(), Time.get_ticks_usec()]
	assert_eq(ProfileService.initialize(), OK)
	assert_eq(ProfileService.open_recon(), OK)


func after_each() -> void:
	SaveService.directory = old


func mark(id: String) -> Error:
	return ProfileService.mark_read(id, ProfileService.slots.store.token())


func test_only_revealed_real_visits_are_mail_and_read_is_idempotent() -> void:
	var run := ProfileService.recon
	var plan: Dictionary = run.journey.scenario.plan.duplicate(true)
	plan.selected = 0
	assert_eq(ProfileService.visit(plan, true, true), OK)
	assert_eq(run.unread(), 0)
	assert_eq(mark(run.slots.store.data.visits.id), ERR_DOES_NOT_EXIST)
	assert_eq(run.journey.save_draft(plan), OK)
	assert_eq(ProfileService.visit(plan, false, true), OK)
	var id: String = run.slots.store.data.visits.id
	assert_eq(mark(id), ERR_BUSY)
	assert_eq(run.unread(), 0)
	assert_eq(Fake.complete(run.journey), OK)
	assert_eq(run.unread(), 1)
	assert_eq(mark("invalid"), ERR_DOES_NOT_EXIST)
	assert_eq(mark(id), OK)
	var rev: int = ProfileService.slots.store.rev
	assert_eq(mark(id), OK)
	assert_eq(ProfileService.slots.store.rev, rev)
	assert_eq(ProfileService.initialize(), OK)
	assert_eq(ProfileService.open_recon(), OK)
	assert_eq(ProfileService.recon.unread(), 0)
	assert_eq(ProfileService.recon.journey.archive().size(), 1)


func test_lost_read_response_does_not_repeat_or_lose_the_next_job() -> void:
	var run := ProfileService.recon
	var plan: Dictionary = run.journey.scenario.plan.duplicate(true)
	plan.selected = 0
	assert_eq(ProfileService.visit(plan, false, true), OK)
	assert_eq(Fake.complete(run.journey), OK)
	var id: String = run.slots.store.data.visits.id
	ProfileService.slots.store.cut = "response"
	assert_eq(mark(id), OK)
	assert_same(run.journey.owner, ProfileService.slots.store)
	assert_eq(run.unread(), 0)
	assert_eq(run.restart(), OK)
	assert_eq(run.journey.archive()[0].id, id)
	assert_true(run.journey.archive()[0].read)


func test_stale_mail_and_separate_read_state_for_each_slot() -> void:
	var run := ProfileService.recon
	var plan: Dictionary = run.journey.scenario.plan.duplicate(true)
	plan.selected = 0
	assert_eq(ProfileService.visit(plan, false, true), OK)
	assert_eq(Fake.complete(run.journey), OK)
	var id: String = run.slots.store.data.visits.id
	var snapshot := run.slots.store.snapshot()
	var stale := ProfileService.slots.store.token()
	assert_eq(mark(id), OK)
	assert_eq_deep(run.slots.store.snapshot(), snapshot)
	assert_eq(ProfileService.initialize(false, 1), OK)
	assert_eq(ProfileService.open_recon(), OK)
	assert_eq(ProfileService.mark_read(id, stale), ERR_BUSY)
	assert_eq(ProfileService.recon.unread(), 1)
	assert_eq(ProfileService.initialize(), OK)
	assert_eq(ProfileService.open_recon(), OK)
	assert_eq(ProfileService.recon.unread(), 0)
