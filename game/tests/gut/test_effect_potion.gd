extends GutTest

const F = preload("effect_fixture.gd")


func test_cost_at_start_interruption_and_no_free_activation() -> void:
	var v := F.visit()
	v.hero.fatigue = 90
	var q := v.begin("A20","dragon","")
	assert_eq(q.get("end_s",-1),6)
	assert_eq(q.get("noise",-1),50)
	assert_eq(v.state.supplies.dragon,1)
	assert_eq(v.state.bag.mass,5)
	assert_eq(v.state.bag.free,0)
	v.interrupt(5)
	assert_true(v.effects.active.is_empty())
	var r := v.play("A20","dragon","")
	assert_eq(r.until,611)
	assert_eq(v.state.bag.free,1)
	assert_eq(v.hero.fatigue,90)


func test_conflict_refresh_and_two_effects() -> void:
	var v := F.visit()
	v.play("A20","dragon","")
	assert_eq(v.play("A20","tonic","").code,"CONFLICT")
	assert_eq(v.state.supplies.tonic,1)
	v = F.visit()
	v.hero.alchemy = 5
	assert_eq(v.play("A20","dragon","").until,756)
	assert_eq(v.play("A20","dragon","refresh").until,762)
	assert_eq(v.play("A20","tonic","").until,1143)
	assert_eq(v.play("A20","bear","").code,"CONFLICT")
	assert_eq(v.state.supplies.bear,1)
	assert_eq(v.effects.active.size(),2)


func test_dragon_applies_at_start_and_reverts_to_strength_five() -> void:
	for strong in [false,true]:
		for start in [605,606]:
			var v := F.visit()
			v.state.bag.free = 1
			v.hero.strong = strong
			v.hero.fatigue = 75
			v.play("A20","dragon","")
			v.wait_until(start)
			var r := v.play("A15","leon","purse")
			assert_eq(r.chance,5500 if start == 605 else (5200 if strong else 4900))
			assert_eq(r.end_s-start,30 if start == 605 else (32 if strong else 33))
			assert_eq(v.hero.fatigue,75)
			assert_false(v.effects.active.has("dragon"))


func test_bear_expiry_keeps_contents_and_tonic_changes_roll_threshold() -> void:
	var v := F.visit()
	v.state.bag.mass = 10
	v.state.items.iron.mass = 2
	v.play("A20","bear","")
	assert_eq(v.play("A16","hook","iron").code,"OK")
	v.wait_until(906)
	assert_eq(v.state.bag.mass,11)
	assert_eq(v.state.bag.capacity,10)
	assert_eq(v.state.items.iron.owner,"bag")
	assert_eq(v.play("A18","hook","iron").code,"OK")
	v = F.visit()
	v.play("A20","tonic","")
	assert_eq(v.play("A15","leon","purse").chance,7000)


func test_no_implicit_refresh_or_carry_over_between_visits() -> void:
	var v := F.visit()
	v.play("A20","dragon","")
	assert_eq(v.play("A20","dragon","").code,"REFRESH_REQUIRED")
	assert_eq(v.state.supplies.dragon,1)
	var next := F.Keys.Visit.new(v.state,v.hero,F.Keys.SEED)
	assert_true(next.effects.active.is_empty())
	assert_eq(next.state.supplies.dragon,1)


func test_full_trace_repeats_and_legacy_flags_cannot_double_effects() -> void:
	var traces := []
	for i in 2:
		var v := F.visit()
		v.hero.merge({"potion_end":9999,"fatigue":75,"alchemy":2},true)
		v.state.bag.free = 1
		v.play("A19","silk","")
		v.assess_role("leon",{"id":"ball","version":1})
		var r := v.play("A20","dragon","")
		assert_eq(r.until,816)
		v.wait_until(816)
		assert_eq(v.play("A16","hook","iron").end_s,849)
		traces.append(v.trace)
	assert_eq(traces[0],traces[1])


func test_empty_stack_and_lost_time_on_refresh() -> void:
	var v := F.visit()
	v.state.supplies.tonic = 0
	var before := v.state.duplicate(true)
	assert_eq(v.play("A20","tonic","").code,"RESOURCE")
	assert_eq(v.state,before)
	v = F.visit()
	v.play("A20","dragon","")
	v.wait_until(100)
	var result := v.play("A20","dragon","refresh")
	assert_eq(result.replaced_s,500)
	assert_eq(result.until,706)
	v.wait_until(706)
	assert_eq(v.trace.filter(func(row): return row.get("event") == "expired").size(),1)
