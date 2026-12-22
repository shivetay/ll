extends GutTest

const F = preload("key_fixture.gd")


func test_inspection_and_return_once_across_visits() -> void:
	var v := F.visit()
	assert_eq(v.play("A16","hook","iron").code,"OK")
	assert_eq(v.state.bag.mass,2)
	assert_false(v.inspect_key("iron",0))
	assert_true(v.inspect_key("iron"))
	assert_false(v.inspect_key("iron"))
	assert_eq(v.state.vigilance,30)
	var next := F.Visit.new(v.state,v.hero,F.SEED)
	assert_eq(F.Visit.new(v.state,v.hero,F.SEED).play("A18","leon","iron").code,"WRONG_OWNER")
	assert_eq(next.play("A18","hook","iron").code,"OK")
	assert_eq(next.state.vigilance,20)
	assert_eq(next.state.bag,F.world().bag)
	assert_eq(F.Visit.new(next.state,v.hero,F.SEED).play("A18","hook","iron").code,"WRONG_OWNER")
	assert_eq(next.state.vigilance,20)
	assert_eq(v.state.vigilance,30)
	assert_eq(next.play("A16","hook","iron").code,"OK")
	assert_true(next.inspect_key("iron"))
	assert_eq(next.state.vigilance,50)


func test_early_return_and_interrupted_transfer() -> void:
	var v := F.visit()
	v.begin("A16","hook","iron")
	v.interrupt(29)
	assert_eq(v.state,F.world())
	assert_eq(v.play("A16","hook","iron").end_s,59)
	assert_eq(v.play("A18","hook","iron").end_s,89)
	assert_false(v.inspect_key("iron"))
	assert_eq(v.state.vigilance,0)


func test_empty_hook_uses_first_matching_rule_once() -> void:
	var v := F.visit()
	v.play("A16","hook","iron")
	v.backup = {"stance":"cautious","rules":[
		{"id":7,"step":1,"when":"KEY","action":["return","east"]}]}
	var r := v.play("A16","hook","iron")
	assert_eq(r.code,"KEY")
	assert_eq(r.alternative,["return","east"])
	assert_eq(v.control.decisions.front().id,7)
	assert_eq(v.state.bag.mass,2)
	assert_true(v.control.returning)


func test_m1_drafts_still_reject_advanced_actions() -> void:
	for id in ["A15","A16","A17","A18"]:
		var schema := preload("res://sim/input/scenario_schema.gd").new()
		schema.cards = true
		schema.check_draft("west",0,[[id,"hook"]])
		assert_false(schema.errors.is_empty(),id)


func test_return_commits_before_simultaneous_inspection() -> void:
	for at in [59,60]:
		var v := F.visit()
		v.checks[at] = [{"item":"iron","chance":10000}]
		v.play("A16","hook","iron")
		v.play("A18","hook","iron")
		assert_eq(v.state.vigilance,20 if at == 59 else 0)
		if at == 59:
			assert_eq(v.trace[1].tick,59)
			assert_eq(v.trace[1].event,"missing")


func test_replaced_lock_invalidates_carried_key_but_allows_return() -> void:
	var v := F.visit()
	assert_false(v.fits_lock("iron","vault"))
	v.play("A16","hook","iron")
	assert_true(v.fits_lock("iron","vault"))
	assert_false(v.fits_lock("iron","cellar"))
	v.state.locks.vault = 2
	assert_false(v.fits_lock("iron","vault"))
	assert_eq(v.play("A18","hook","iron").code,"OK")


func test_busy_hook_does_not_replace_another_key() -> void:
	var v := F.visit()
	v.play("A16","hook","iron")
	v.state.items.new_key = {"owner":"hook","mass":1,"lock":"vault","version":2}
	var before := v.state.duplicate(true)
	assert_eq(v.play("A18","hook","iron").code,"OCCUPIED")
	assert_eq(v.state,before)


func test_invalid_seed_cannot_start_or_spend() -> void:
	var v := F.visit("bad")
	assert_eq(v.play("A17","hook","iron").code,"BLOCKED")
	assert_eq(v.state,F.world())
