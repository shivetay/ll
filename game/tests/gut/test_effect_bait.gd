extends GutTest

const F = preload("effect_fixture.gd")


func test_distract_specific_dog_and_replace_expiry() -> void:
	var v := F.visit()
	var dog := F.Dog.new(["....."],Vector2i(4,0))
	v.effects.dogs.rex = dog
	v.wait_until(4)
	assert_eq(v.play("A21","rex","").until,610)
	v.wait_until(104)
	assert_eq(v.play("A21","rex","").until,710)
	assert_false(dog.advance(610,Vector2i.ZERO,Vector2i.RIGHT))
	assert_false(dog.advance(705,Vector2i.ZERO,Vector2i.RIGHT))
	assert_true(dog.advance(710,Vector2i.ZERO,Vector2i.RIGHT))
	assert_eq(v.state.supplies.bait,0)


func test_unknown_or_absent_dog_and_lost_interaction() -> void:
	for key in ["known","available","bait"]:
		var v := F.visit()
		v.effects.dogs.rex = F.Dog.new(["....."],Vector2i(4,0))
		v.state.dogs.rex[key] = false
		assert_ne(v.play("A21","rex","").code,"OK")
		assert_eq(v.state.supplies.bait,2)
	var v := F.visit()
	v.hero.fatigue = 90
	var dog := F.Dog.new(["....."],Vector2i(4,0))
	v.effects.dogs.rex = dog
	assert_eq(v.begin("A21","rex","").end_s,7)
	v.advance_to(2)
	v.state.dogs.rex.available = false
	assert_eq(v.finish().code,"UNAVAILABLE")
	assert_eq(v.tick,3)
	assert_eq(v.state.supplies.bait,1)
	assert_true(dog.advance(5,Vector2i.ZERO,Vector2i.RIGHT))


func test_cards_remain_outside_release_deck() -> void:
	for id in ["A19","A20","A21"]:
		var schema := preload("res://sim/input/scenario_schema.gd").new()
		schema.cards = true
		schema.check_draft("west",0,[[id,"rex"]])
		assert_false(schema.errors.is_empty(),id)


func test_interruption_spends_one_bait_without_distracting_either_dog() -> void:
	var v := F.visit()
	var dog := F.Dog.new(["....."],Vector2i(4,0))
	var other := F.Dog.new(["....."],Vector2i(4,0))
	v.effects.dogs = {"rex":dog,"other":other}
	v.begin("A21","rex","")
	v.interrupt(5)
	assert_eq(v.state.supplies.bait,1)
	assert_true(dog.advance(5,Vector2i.ZERO,Vector2i.RIGHT))
	assert_eq(v.play("A21","rex","").code,"OK")
	assert_false(dog.advance(15,Vector2i.ZERO,Vector2i.RIGHT))
	assert_true(other.advance(15,Vector2i.ZERO,Vector2i.RIGHT))
