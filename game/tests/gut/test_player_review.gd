extends GutTest

const Slots = preload("res://core/offline/slots.gd")
const Fake = preload("countdown_clock.gd")
const Player = preload("res://meta/player.gd")
var old: String


func before_each() -> void:
	old = SaveService.directory
	SaveService.directory = "user://player_review_%d" % Time.get_ticks_usec()
	assert_eq(ProfileService.initialize(), OK)


func after_each() -> void:
	SaveService.directory = old


func test_stale_command_cannot_cross_slots_at_same_revision() -> void:
	var cmd = ["create", "Slot Zero", 0, 1]
	var rev = ProfileService.slots.store.token()
	assert_eq(ProfileService.initialize(false, 1), OK)
	var result = ProfileService.change(cmd, rev)
	assert_eq(result, ERR_BUSY)
	assert_false(ProfileService.slots.store.data.state.has("hero"))


func test_recovery_does_not_recreate_deleted_slot() -> void:
	var s = ProfileService.slots.store
	var other = Slots.new(SaveService)
	assert_eq(other.open(0), OK)
	assert_eq(other.erase(0, s.id), OK)
	var result = ProfileService.change(["create", "Runa", 0, 0], s.token())
	var check = Slots.new(SaveService)
	assert_eq(check._index(), OK)
	assert_eq(result, ERR_BUSY)
	assert_eq(check.index.slots[0].status, "deleted")


func test_existing_backup_rules_survive_hero_creation() -> void:
	assert_eq(ProfileService.open_recon(), OK)
	var s = ProfileService.recon.slots.store
	var data = s.snapshot()
	data.state.ranks[1] = 3
	data.state.ranks[5] = 6
	assert_eq(s.commit(data.ledger.seq + 1, {"test":1}, data, {}), OK)
	assert_eq(ProfileService.open_recon(), OK)
	var a = ProfileService.active(true)
	var plan = a.scenario.plan.duplicate(true)
	plan.selected = 0
	plan.backup = {"stance":"bold", "rules":[
		{"id":1, "step":0, "when":"DETECTED", "action":["return", "east"]},
		{"id":2, "step":1, "when":"DETECTED", "action":["return", "east"]}]}
	assert_eq(a.save_draft(plan), OK)
	var before = a.view.rules.slots
	assert_eq(ProfileService.change(["create", "Runa", 0, 1], ProfileService.slots.store.token()), OK)
	assert_eq(ProfileService.open_recon(), OK)
	a = ProfileService.active(true)
	assert_eq(before, 4)
	assert_eq(a.view.rules.slots, before)
	assert_eq(a.prepare(plan, false), OK)
	assert_eq(ProfileService.open_recon(), OK)
	assert_eq(Fake.complete(ProfileService.active(true)), OK)
	assert_eq(ProfileService.recon.restart(), OK)
	assert_eq(ProfileService.active(true).view.rules.slots, 1)


func test_failed_recon_open_cannot_pay_completed_visit() -> void:
	assert_eq(ProfileService.change(["create", "Runa", 0, 1], ProfileService.slots.store.token()), OK)
	assert_eq(ProfileService.open_recon(), OK)
	var a = ProfileService.active(true)
	var plan = a.scenario.plan.duplicate(true)
	plan.selected = 0
	assert_eq(ProfileService.visit(plan, false, true), OK)
	assert_eq(Fake.complete(a), OK)
	var s = a.store
	var bad = s.snapshot()
	bad.state.scenario.seed = "invalid"
	assert_eq(s.commit(bad.ledger.seq + 1, {"test":2}, bad, {}), OK)
	assert_eq(ProfileService.initialize(), OK)
	var opened = ProfileService.open_recon()
	var before = ProfileService.snapshot().gold
	var result = ProfileService.collect()
	assert_eq(opened, ERR_FILE_CORRUPT)
	assert_null(ProfileService.active(true))
	assert_eq(ProfileService.visit(plan, true, true), ERR_UNCONFIGURED)
	assert_eq(result, OK)
	assert_eq(ProfileService.snapshot().gold, before)


func test_legacy_rank_recovery_cannot_duplicate_points() -> void:
	var p = preload("res://core/profile.gd").initial()
	p.skill_points = 1
	p.reputation = 84
	var s = {"profile":p, "ranks":[0, 0, 0, 0, 0, 0, 0, 0, 0], "identity":"incomplete"}
	Player.create(s, "Runa", 0, 0)
	Player.reward(s, 0, 16)
	assert_eq(s.hero.guild, 1)
	assert_eq(s.profile.skill_points, 1)
	assert_eq(s.hero.pending_ranks, 1)
	Player.reward(s, 100, -16)
	Player.reward(s, 0, 16)
	assert_eq(s.hero.pending_ranks, 1)
	assert_eq(s.profile.skill_points, 2)
	assert_true(Player.valid(s))
