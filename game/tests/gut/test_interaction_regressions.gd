extends GutTest

const F = preload("interaction_fixture.gd")


func refused_with_retry() -> F.Keys.Visit:
	var v := F.visit("0000000000000000")
	v.hero.charisma = 6
	v.backup = {"stance":"cautious","rules":[
		{"id":7,"step":0,"when":"CARD_FAILED","action":["retry",2]}]}
	assert_true(v.open_dialogue("leon"))
	v.begin("A26","leon","seal")
	assert_eq(v.finish().answer,"REFUSED")
	assert_true(v.control.used.has(7))
	assert_eq(v.state.trust.leon,1)
	return v


func test_unfinished_retry_settles_original_refusal_once() -> void:
	for cause in ["interrupt","lost","late","changed"]:
		var v := refused_with_retry()
		if cause == "late":
			v.wait_until(181)
		var r := v.begin("A26","leon","seal")
		match cause:
			"interrupt": r = v.interrupt(121)
			"lost":
				v.state.holders.leon.cell = [2,0]
				r = v.finish()
			"changed":
				v.state.holders.leon.dialogue.goal = "other"
				r = v.finish()
		assert_false(r.has("roll"))
		assert_eq(v.state.arguments.seal,1 if cause == "late" else 0)
		assert_eq(v.state.trust.leon,0)
		assert_eq(v.state.decisions.get("job/pass"),{"actor":"leon","accepted":false})
		assert_false(v.state.decisions.has("other"))
		assert_eq(r.get("fallback",""),"side")
		assert_false(v.open_dialogue("leon"))
		assert_eq(v.finish().code,"IDLE")
		assert_eq(v.state.trust.leon,0)


func test_future_social_retry_cannot_cancel_earlier_plant_rule() -> void:
	var v := F.visit()
	v.hero.merge({"slots":2,"charisma":6},true)
	v.backup = {"stance":"cautious","rules":[
		{"id":1,"step":0,"when":"CARD_FAILED","action":["wait",5]},
		{"id":2,"step":1,"when":"CARD_FAILED","action":["retry",2]}]}
	v.begin("A22","tray","letter")
	v.state.sites.tray.accepts = false
	assert_eq(v.finish().get("alternative",[]),["wait",5])
	assert_true(v.control.used.has(1))
	assert_false(v.control.used.has(2))
	assert_false(v.control.returning)


func test_goal_resolved_before_final_tick_is_never_overwritten() -> void:
	for retry in [false,true]:
		var v := refused_with_retry() if retry else F.visit("0000000000000007")
		if not retry:
			v.open_dialogue("leon")
		v.begin("A26","leon","seal")
		v.advance_to(v.tick+119)
		var decision := {"actor":"other","accepted":false}
		v.state.decisions["job/pass"] = decision.duplicate()
		var r := v.finish()
		assert_eq(r.code,"RESOLVED")
		assert_false(r.has("roll"))
		assert_eq(v.state.decisions["job/pass"],decision)
		assert_eq(v.state.trust.leon,1)
		assert_eq(v.state.arguments.seal,0 if retry else 1)


func test_strength_five_uses_same_physical_modifier_for_all_cards() -> void:
	for rank in [4,5]:
		var v := F.visit()
		v.hero.dexterity = 1
		v.hero.strength = rank
		v.hero.fatigue = 75
		var plant := v.play("A22","tray","letter")
		var take := v.play("A16","hook","iron")
		assert_eq(plant.end_s,32 if rank == 5 else 33)
		assert_eq(take.end_s - take.start_s,plant.end_s)
		var pocket := v.begin("A15","leon","purse")
		assert_eq(pocket.chance,5200 if rank == 5 else 4900)


func test_other_step_with_three_attempts_does_not_cancel_social_retry() -> void:
	var v := F.visit("0000000000000000")
	v.hero.merge({"slots":2,"tries":3,"charisma":6},true)
	v.backup = {"stance":"cautious","rules":[
		{"id":1,"step":0,"when":"CARD_FAILED","action":["retry",2]},
		{"id":2,"step":1,"when":"CARD_FAILED","action":["retry",3]}]}
	v.open_dialogue("leon")
	var result := v.play("A26","leon","seal")
	assert_eq(v.tick,240)
	assert_eq(v.state.arguments.seal,0)
	assert_eq(v.state.trust.leon,3 if result.code == "OK" else 0)
	assert_eq(v.trace.filter(func(row): return row.has("trust_change")).size(),1)


func test_social_rank_does_not_unlock_physical_retry() -> void:
	var v := F.visit("0000000000000000")
	v.hero.merge({"slots":2,"charisma":6,"dexterity":1},true)
	v.backup = {"stance":"cautious","rules":[
		{"id":1,"step":0,"when":"CARD_FAILED","action":["retry",2]},
		{"id":2,"step":0,"when":"CARD_FAILED","action":["return","east"]}]}
	var r := v.play("A15","leon","purse")
	assert_eq(r.code,"CARD_FAILED")
	assert_eq(v.tick,30)
	assert_false(v.control.used.has(1))
	assert_true(v.control.used.has(2))


func test_strength_flag_and_rank_are_equivalent_for_bait_and_imprint() -> void:
	const Fixture = preload("effect_fixture.gd")
	for legacy in [true,false]:
		var v := Fixture.visit()
		v.hero.strong = legacy
		v.hero.strength = 0 if legacy else 5
		v.hero.fatigue = 90
		v.effects.dogs.rex = Fixture.Dog.new(["....."],Vector2i(4,0))
		assert_eq(v.play("A21","rex","").end_s,7)
		var keys := F.visit()
		keys.hero.strong = legacy
		keys.hero.strength = 0 if legacy else 5
		keys.hero.fatigue = 90
		assert_eq(keys.play("A17","hook","iron").end_s,194)
