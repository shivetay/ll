extends GutTest

const F = preload("key_fixture.gd")


func test_interruption_neither_reveals_nor_advances_roll() -> void:
	var seed := "0000000000000000"
	var reference := F.visit(seed).play("A15","leon","purse")
	var v := F.visit(seed)
	assert_false(v.begin("A15","leon","purse").has("roll"))
	assert_false(v.interrupt(1).has("roll"))
	assert_false(v.trace.front().has("roll"))
	var completed := v.play("A15","leon","purse")
	assert_eq(completed.roll,reference.roll)
	assert_eq(completed.code,"CARD_FAILED")
	assert_eq(v.state.items.purse.owner,"leon")


func test_check_at_zero_precedes_return_in_next_visit() -> void:
	var v := F.visit()
	v.play("A16","hook","iron")
	var next := F.Visit.new(v.state,v.hero,F.SEED)
	next.checks[0] = [{"item":"iron","chance":10000}]
	next.begin("A18","hook","iron")
	assert_eq(next.state.vigilance,30)
	assert_eq(next.finish().code,"OK")
	assert_eq(next.state.vigilance,20)
	assert_eq(next.trace.size(),2)
	assert_eq(next.trace.front().get("tick",-1),0)


func test_replace_only_stale_pattern_without_reserving_another_slot() -> void:
	var v := F.visit()
	v.state.bag.merge({"wax":3,"mass":3,"free":1},true)
	assert_eq(v.play("A17","hook","iron").code,"OK")
	var next := F.Visit.new(v.state,v.hero,F.SEED)
	next.state.items.iron.version = 2
	next.state.locks.vault = 2
	assert_false(next.can_order("iron"))
	next.begin("A17","hook","iron")
	next.interrupt(1)
	assert_eq(next.state.patterns.iron.version,1)
	assert_eq(next.state.bag.wax,1)
	assert_eq(next.play("A17","hook","iron").code,"OK")
	assert_true(next.can_order("iron"))
	assert_eq(next.state.bag,{"mass":1,"free":1,"wax":0,"capacity":10})
	assert_eq(v.play("A17","hook","iron").code,"DUPLICATE")


func test_plan_b_slots_come_from_profile() -> void:
	for slots in [1,2]:
		var v := F.visit()
		v.hero.slots = slots
		v.backup = {"stance":"cautious","rules":[
			{"id":1,"step":0,"when":"RESOURCE","action":["return","east"]},
			{"id":2,"step":1,"when":"KEY","action":["return","east"]}]}
		v.play("A16","hook","iron")
		var result := v.play("A16","hook","iron")
		assert_eq(result.has("alternative"),slots == 2)
		assert_eq(v.control.used.has(2),slots == 2)
		assert_true(v.control.returning)


func test_lost_target_stops_time_before_later_key_check() -> void:
	var v := F.visit()
	v.play("A16","hook","iron")
	v.checks[32] = [{"item":"iron","chance":10000}]
	v.begin("A15","leon","purse")
	v.state.holders.leon.cell = [2,0]
	var result := v.finish()
	assert_eq(result.code,"RANGE")
	assert_eq(result.end_s,31)
	assert_eq(v.control.decisions.front().tick,31)
	assert_false(result.has("roll"))
	assert_eq(v.state.vigilance,0)


func test_mid_action_loss_triggers_plan_b_and_preserves_wax_cost() -> void:
	var v := F.visit()
	v.state.items.iron.owner = "leon"
	v.backup = {"stance":"cautious","rules":[
		{"id":7,"step":0,"when":"CARD_FAILED","action":["return","east"]}]}
	v.begin("A17","leon","iron")
	assert_true(v.advance_to(12).is_empty())
	v.state.holders.leon.available = false
	var result := v.interrupt(40)
	assert_eq(result.code,"UNAVAILABLE")
	assert_eq(result.end_s,13)
	assert_eq(v.control.decisions.front().id,7)
	assert_eq(v.state.bag.wax,0)
	assert_false(v.can_order("iron"))
	assert_false(result.has("roll"))
	assert_eq(v.finish().code,"IDLE")


func test_lost_target_skips_retry_for_unavailable_actor() -> void:
	var v := F.visit()
	v.hero.merge({"slots":2,"tries":2})
	v.backup = {"stance":"cautious","rules":[
		{"id":1,"step":0,"when":"CARD_FAILED","action":["retry",2]},
		{"id":2,"step":0,"when":"CARD_FAILED","action":["return","east"]}]}
	v.begin("A15","leon","purse")
	v.state.holders.leon.available = false
	var result := v.finish()
	assert_eq(result.alternative,["return","east"])
	assert_eq(v.control.decisions.front().id,2)
	assert_false(v.control.used.has(1))
