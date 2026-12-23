extends GutTest

const Profiles = preload("res://solver/map_profiles.gd")
const World = preload("res://sim/maps/world.gd")


func _state() -> Dictionary:
	return {"profile":{"level":2,"gold":0,"reputation":0},"hero":{"guild":0,"kit":{}},"minute":960,"fatigue":0}


func test_every_family_keeps_reference_separate_from_free_player_path() -> void:
	var gen := World.Maps.new()
	for family: String in gen.FAMILIES:
		var k: int = gen.FAMILIES[family].get("min",1)
		var w := World.populate(gen.build(family,k,41),1)
		var before := w.duplicate(true)
		var s := _state()
		s.profile.level = k
		s.hero.guild = 5
		s.profile.reputation = 3000
		s.fatigue = 100
		s.profile.heat = 100
		var copy := s.duplicate(true)
		var report := Profiles.compare(w,s,3120)
		assert_eq_deep(w,before)
		assert_eq_deep(s,copy)
		assert_eq_deep(report.reference,Profiles.Access.run(w,{"scout":true,"uses":1}))
		if family == "market":
			assert_false(report.available)
			assert_eq(report.player.code,"NO_DOOR")
			continue
		assert_true(report.available,family)
		assert_true(report.reference.threshold.met)
		assert_gt(report.player.eligible,0)
		assert_eq(report.player.cost,0)
		assert_eq(report.player.start_min,1680)
		assert_eq(report.player.finish_min,3120)
		for plan: Dictionary in report.player.plans:
			assert_eq(plan.method,"key")
			assert_eq(plan.samples.size(),32)
		assert_true(report.player.threshold.met)
		assert_eq(report.player.threshold.methods,1)
		assert_eq(report.player.missing,0)
		if k == 1:
			assert_eq(report.reference.threshold.methods,4)
			assert_lt(report.player.eligible,4)
		print("LL041 profiles ",family," K",k," reference=",report.reference.threshold.eligible,
			" player=",report.player.eligible)


func test_level_and_retained_rank_are_independent() -> void:
	var w := World.populate(World.Maps.new().build("guild",6,41),1)
	var s := _state()
	s.profile.level = 30
	assert_eq(Profiles.compare(w,s,3120).player.code,"RANK_LIMIT")
	s.hero.guild = 2
	s.profile.reputation = 260
	s.profile.level = 2
	assert_eq(Profiles.compare(w,s,3120).player.code,"LEVEL_LIMIT")
	s.profile.level = 3
	assert_true(Profiles.compare(w,s,3120).available)
	s.hero.guild = -1
	assert_eq(Profiles.compare(w,s,3120).player.code,"BAD_PROFILE")
	assert_false(Profiles.compare(w,{},3120).available)


func test_only_equipped_working_tool_is_simulated_and_never_charged() -> void:
	var w := World.populate(World.Maps.new().build("tavern",1,41),1)
	var s := _state()
	s.hero.kit.picks = 1
	s.goods = Profiles.Economy.stock(s)
	s.goods.tools["1"].hp = 9
	var broken := Profiles.compare(w,s,3120)
	assert_eq(broken.player.rejected[0].reason,"NO_TOOL")
	s.goods.tools["1"].hp = 10
	assert_eq(Profiles.compare(w,s,3120).player.rejected[0].reason,"NO_TOOL")
	s.goods.selected = "1"
	var original := s.duplicate(true)
	var ready := Profiles.compare(w,s,3120)
	assert_eq_deep(ready.reference,broken.reference)
	var mixed: Array = ready.reference.plans+ready.player.plans
	assert_eq(Profiles.Access.Trials.summary(mixed,1).threshold.eligible,0)
	assert_eq(Profiles.Access.Trials.summary(mixed,1,true).threshold.eligible,0)
	assert_eq(Profiles.Access.Trials.summary(ready.player.plans,1).threshold.eligible,0)
	assert_eq(ready.player.plans[1].method,"force")
	assert_eq(ready.player.plans[1].hp_after,5)
	assert_eq(ready.player.plans[0].hp_after,10)
	assert_eq_deep(s,original)
	assert_eq_deep(ready,Profiles.compare(w,s,3120))


func test_fatigue_at_entry_affects_both_route_and_simulation() -> void:
	var w := World.populate(World.Maps.new().build("tavern",1,41),1)
	var s := _state()
	s.fatigue = 43
	var before: Dictionary = Profiles.compare(w,s,3120).player.plans[0]
	s.fatigue += 1
	var after: Dictionary = Profiles.compare(w,s,3120).player.plans[0]
	assert_eq(after.elapsed_s,before.elapsed_s+2)
	assert_eq(after.samples[0].tick,before.samples[0].tick+2)


func test_new_hero_can_use_key_without_activating_legacy_stock_or_origin_bonus() -> void:
	var w := World.populate(World.Maps.new().build("tavern",1,41),1)
	var s := {"profile":Profiles.Player.Profile.initial(),"identity":"technical",
		"ranks":[0,0,0,0,0,0,0,0,0],"minute":960,"fatigue":0}
	assert_true(Profiles.Player.create(s,"Runa",1,0))
	var original := s.duplicate(true)
	var result := Profiles.compare(w,s,3120)
	assert_true(result.available)
	assert_eq(result.player.rejected[0].reason,"NO_TOOL")
	assert_eq_deep(s,original)
