extends GutTest

const F = preload("key_fixture.gd")


func test_last_wax_frees_slot_and_pattern_expires_on_lock_change() -> void:
	var v := F.visit()
	v.state.bag.free = 0
	var r := v.play("A17","hook","iron")
	assert_eq(r.end_s,180)
	assert_eq(r.code,"OK")
	assert_eq(v.state.items.iron.owner,"hook")
	assert_eq(v.state.bag.free,0)
	assert_eq(v.state.bag.wax,0)
	assert_false(v.inspect_key("iron"))
	var next := F.Visit.new(v.state,v.hero,F.SEED)
	assert_true(next.can_order("iron"))
	next.state.locks.vault = 2
	assert_false(next.can_order("iron"))
	assert_eq(next.play("A17","hook","iron").code,"NEED_WAX")


func test_stack_capacity_talent_and_interruption() -> void:
	var v := F.visit()
	v.state.bag.merge({"wax":2,"mass":2,"free":0},true)
	assert_eq(v.play("A17","hook","iron").code,"FULL")
	assert_eq(v.state.bag.wax,2)
	v = F.Visit.new(v.state,v.hero,F.SEED)
	v.state.bag.free = 1
	v.hero.fast_imprint = true
	assert_eq(v.begin("A17","hook","iron").end_s,60)
	v.interrupt(59)
	assert_eq(v.state.bag.wax,1)
	assert_eq(v.state.bag.mass,1)
	assert_false(v.can_order("iron"))
	assert_eq(v.play("A17","hook","iron").code,"OK")
	assert_true(v.can_order("iron"))


func test_unknown_hook_and_stale_lock_never_grant_pattern() -> void:
	var v := F.visit()
	v.state.holders.hook.known = false
	assert_ne(v.play("A17","hook","iron").code,"OK")
	assert_eq(v.state.bag.wax,1)
	v = F.visit()
	v.begin("A17","hook","iron")
	v.state.locks.vault = 2
	assert_eq(v.finish().code,"STALE_INFO")
	assert_false(v.can_order("iron"))
	assert_eq(v.state.bag.wax,0)


func test_pocket_imprint_keeps_original_on_both_outcomes() -> void:
	var outcomes := {}
	for i in 24:
		var v := F.visit("%016x" % i)
		v.state.items.iron.owner = "leon"
		var r := v.play("A17","leon","iron")
		assert_eq(v.state.items.iron.owner,"leon")
		assert_eq(v.state.bag.wax,0)
		assert_eq(v.can_order("iron"),r.code == "OK")
		outcomes[r.code] = true
	assert_eq(outcomes.size(),2)


func test_pattern_is_bound_to_the_key_version_at_start() -> void:
	var v := F.visit()
	v.begin("A17","hook","iron")
	v.state.items.iron.version = 2
	v.state.locks.vault = 2
	assert_eq(v.finish().code,"STALE_INFO")
	assert_false(v.can_order("iron"))
