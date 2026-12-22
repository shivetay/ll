extends GutTest

const F = preload("effect_fixture.gd")


func test_last_legal_second_of_bear_commits_before_expiry() -> void:
	for end in [905,906,907]:
		var v := F.visit()
		v.state.bag.mass = 10
		v.state.items.iron.mass = 2
		v.play("A20","bear","")
		v.wait_until(end-30)
		var r := v.play("A16","hook","iron")
		assert_eq(r.code,"OK" if end <= 906 else "HEAVY")
		assert_eq(v.state.bag.mass,11 if end <= 906 else 9)
		assert_eq(v.effects.capacity(),11 if end < 906 else 10)
		if end == 906:
			assert_eq(v.trace.back().get("event",""),"expired")


func test_disguise_at_exact_end_allows_roll_then_removes_role() -> void:
	var v := F.visit()
	v.state.outfits.coat.expires = 602
	v.state.holders.leon.crowd = true
	v.hero.sneaking = false
	v.state.bag.free = 1
	v.play("A19","coat","")
	v.wait_until(90)
	var r := v.play("A15","leon","purse")
	assert_true(r.has("roll"))
	assert_eq(r.end_s,120)
	assert_eq(v.effects.outfit,"")


func test_distant_actor_cannot_roll_remember_or_replay_conversation() -> void:
	var v := F.visit()
	v.play("A19","silk","")
	var scene := {"id":"ball","role":"noble","original":true,"version":1}
	v.state.holders.leon.cell = [50,50]
	assert_eq(v.assess_role("leon",scene).code,"RANGE")
	assert_eq(v.trace.size(),1)
	v.state.holders.leon.cell = [1,0]
	var r := v.assess_role("leon",scene)
	assert_true(r.has("roll"))
	v.position = Vector2i(2,1)
	assert_eq(v.assess_role("leon",scene).code,"RANGE")
	scene.identified = true
	assert_eq(v.assess_role("leon",scene).code,"RANGE")
	assert_true(v.effects.memories.is_empty())
	assert_eq(v.trace.size(),2)


func test_spare_outfit_needs_reserved_slot_or_local_source() -> void:
	var sample := F.visit()
	sample.state.outfits.coat.erase("local_at")
	var full := F.Keys.Visit.new(sample.state,sample.hero,F.Keys.SEED)
	assert_eq(full.play("A19","coat","").code,"FULL")
	assert_eq(full.effects.outfit,"")
	sample.state.outfits.coat.local_at = "hall"
	var local := F.Keys.Visit.new(sample.state,sample.hero,F.Keys.SEED)
	assert_eq(local.play("A19","coat","").code,"OK")
	assert_eq(local.state.bag.free,0)
	sample.state.location = "yard"
	var away := F.Keys.Visit.new(sample.state,sample.hero,F.Keys.SEED)
	assert_ne(away.play("A19","coat","").code,"OK")


func test_spare_reserves_once_before_acquisition_and_across_visits() -> void:
	var sample := F.visit()
	sample.state.outfits.coat.erase("local_at")
	sample.state.supplies.erase("tonic")
	sample.state.bag.free = 1
	sample.state.bag.mass -= 1
	var v := F.Keys.Visit.new(sample.state,sample.hero,F.Keys.SEED)
	assert_eq(v.state.bag.free,0)
	for id in ["silk","coat","silk"]:
		assert_eq(v.play("A19",id,"").code,"OK")
		assert_eq(v.state.bag.free,0)
	var next := F.Keys.Visit.new(v.state,v.hero,F.Keys.SEED)
	assert_eq(next.play("A19","coat","").code,"OK")
	assert_eq(next.play("A16","hook","iron").code,"FULL")


func test_rebinding_same_dog_id_does_not_redirect_spent_bait() -> void:
	var v := F.visit()
	var dog := F.Dog.new(["....."],Vector2i(4,0))
	var other := F.Dog.new(["....."],Vector2i(4,0))
	v.effects.dogs.rex = dog
	v.begin("A21","rex","")
	v.advance_to(4)
	v.effects.dogs.rex = other
	var r := v.finish()
	assert_eq(r.code,"UNAVAILABLE")
	assert_eq(r.end_s,5)
	assert_eq(v.state.supplies.bait,1)
	assert_true(dog.advance(10,Vector2i.ZERO,Vector2i.RIGHT))
	assert_true(other.advance(10,Vector2i.ZERO,Vector2i.RIGHT))


func test_freeing_space_during_visit_cannot_fetch_spare_from_storage() -> void:
	var sample := F.visit()
	sample.state.outfits.coat.erase("local_at")
	var v := F.Keys.Visit.new(sample.state,sample.hero,F.Keys.SEED)
	v.play("A20","tonic","")
	assert_eq(v.state.bag.free,1)
	assert_eq(v.play("A19","coat","").code,"FULL")
	var next := F.Keys.Visit.new(v.state,v.hero,F.Keys.SEED)
	assert_eq(next.state.bag.free,0)
	assert_eq(next.play("A19","coat","").code,"OK")
	next.state.packed = ["silk"]
	var unpacked := F.Keys.Visit.new(next.state,next.hero,F.Keys.SEED)
	assert_eq(unpacked.state.bag.free,1)
	assert_false(unpacked.state.bag.has("spare_outfit"))


func test_new_bait_after_interruption_binds_current_dog_only() -> void:
	var v := F.visit()
	var dog := F.Dog.new(["....."],Vector2i(4,0))
	var other := F.Dog.new(["....."],Vector2i(4,0))
	v.effects.dogs.rex = dog
	v.begin("A21","rex","")
	v.interrupt(2)
	v.effects.dogs.rex = other
	assert_eq(v.play("A21","rex","").code,"OK")
	assert_true(dog.advance(10,Vector2i.ZERO,Vector2i.RIGHT))
	assert_false(other.advance(10,Vector2i.ZERO,Vector2i.RIGHT))
	assert_eq(v.state.supplies.bait,0)
