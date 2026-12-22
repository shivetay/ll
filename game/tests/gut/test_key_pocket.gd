extends GutTest

const F = preload("key_fixture.gd")


func test_roll_moves_exactly_one_item_and_replays_both_branches() -> void:
	var outcomes := {}
	for i in 32:
		var seed := "%016x" % i
		var v := F.visit(seed)
		var r := v.play("A15","leon","purse")
		var other := F.visit(seed)
		other.play("A15","leon","purse")
		assert_eq(v.trace,other.trace)
		assert_eq(v.state,other.state)
		assert_eq(r.chance,5500)
		var won: bool = r.roll < r.chance
		assert_eq(r.code == "OK",won)
		assert_eq(v.state.items.purse.owner,"bag" if won else "leon")
		assert_eq(v.state.bag.mass,3 if won else 1)
		assert_eq(v.state.bag.free,2 if won else 3)
		if won:
			assert_eq(v.state.items.purse.origin,"leon")
			var duplicate := F.Visit.new(v.state,v.hero,seed)
			assert_ne(duplicate.play("A15","leon","purse").code,"OK")
			var back := v.play("A18","leon","purse")
			assert_eq(back.chance,3500)
			assert_eq(v.state.items.purse.owner,"leon" if back.code == "OK" else "bag")
			outcomes[back.code] = true
		else:
			assert_true(v.state.holders.leon.suspicious)
			assert_eq(r.noise,0)
			v = F.visit(seed)
			v.hero.tries = 2
			v.backup = {"stance":"cautious","rules":[
				{"id":1,"step":0,"when":"CARD_FAILED","action":["retry",2]}]}
			var again := v.play("A15","leon","purse")
			assert_eq(v.control.decisions.front().id,1)
			assert_eq(v.trace.size(),2)
			assert_eq(again.chance,3000)
			if again.code == "CARD_FAILED":
				assert_eq(again.noise,800)
				assert_eq(v.alarm,1)
				outcomes["cry"] = true
	assert_eq(outcomes.size(),3)


func test_requirements_and_distance_are_checked_again_at_transfer() -> void:
	var v := F.visit()
	v.hero.dexterity = 0
	assert_eq(v.play("A15","leon","purse").code,"SKILL")
	v = F.visit()
	v.state.bag.free = 0
	assert_eq(v.play("A15","leon","purse").code,"FULL")
	v = F.visit()
	v.state.bag.mass = 9
	assert_eq(v.play("A15","leon","purse").code,"HEAVY")
	v = F.visit()
	assert_eq(v.begin("A15","leon","purse").end_s,30)
	v.state.holders.leon.cell = [2,0]
	assert_eq(v.finish().code,"RANGE")
	assert_eq(v.state.items.purse.owner,"leon")


func test_fatigue_is_frozen_at_start() -> void:
	var v := F.visit()
	v.hero.fatigue = 75
	assert_eq(v.begin("A15","leon","purse").chance,4900)
	assert_eq(v.finish().end_s,33)
	v = F.visit()
	v.hero.merge({"fatigue":75,"strong":true})
	assert_eq(v.begin("A15","leon","purse").chance,5200)
	assert_eq(v.finish().end_s,32)
	v = F.visit()
	v.hero.merge({"fatigue":75,"potion_end":1})
	assert_eq(v.begin("A15","leon","purse").chance,5500)
	assert_eq(v.finish().end_s,30)


func test_retry_limit_and_guard_reaction() -> void:
	for i in 32:
		var v := F.visit("%016x" % i)
		v.state.holders.leon.calls_guard = true
		v.backup = {"stance":"cautious","rules":[
			{"id":2,"step":0,"when":"CARD_FAILED","action":["retry",3]}]}
		var r := v.play("A15","leon","purse")
		if r.code == "CARD_FAILED":
			assert_eq(r.noise,800)
			assert_eq(v.trace.size(),1)
			assert_true(v.control.returning)
			return
	fail_test("Brak scenariusza odmowy")
