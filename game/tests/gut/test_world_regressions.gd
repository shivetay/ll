extends GutTest

const World = preload("res://sim/maps/world.gd")
const Maps = preload("res://sim/maps/generator.gd")


func test_market_goal_stays_free_during_work() -> void:
	var map := Maps.new().build("market",1,0)
	var w := World.populate(map,1)
	var goal: Vector2i = map.target*12+map.rooms[map.target].stations[0]
	for actor: Dictionary in w.staff:
		assert_ne(actor.post,goal)
		assert_eq(actor.post.distance_squared_to(w.objects[actor.object].cell),1)


func test_required_roles_have_compatible_interactions() -> void:
	var gen := Maps.new()
	for seed_value in [0,1,7,41]:
		for family: String in ["warehouse","castle","manor"]:
			var map := gen.build(family,Maps.FAMILIES[family].min,seed_value)
			var w := World.populate(map,1)
			assert_false(w.is_empty())
			if w.is_empty():
				continue
			var index := 1 if family == "castle" else 0
			var obj: Dictionary = w.objects[w.staff[index].object]
			var allowed: Array = {"warehouse":["E06/I10","E06/I11"],
				"castle":["S02/I13","S02/I09","E05/I08","E05/I09"],
				"manor":["S08/I05","S08/I27"]}[family]
			assert_has(allowed,map.rooms[obj.room].id+"/"+obj.type)


func test_shift_expires_by_clock_without_rebuilding_instance() -> void:
	var w := World.populate(Maps.new().build("market",1,0),1)
	var facts := World.scout(w)
	assert_eq(World.player(w,1439,facts).staff.size(),1)
	var next := World.player(w,1440,facts)
	assert_eq_deep(next,World.player(World.populate(w.map,2),1440,facts))
	assert_true(next.staff.is_empty())
	assert_has(next.entries,w.map.hidden)
	w.staff[0].blocks[1].end -= 60
	assert_true(World.player(w,720,facts).staff.is_empty())


func test_optional_objects_require_site_evidence() -> void:
	var map := Maps.new().build("manor",6,0)
	for ref: String in World.objects(map):
		assert_false(ref.ends_with("I3"))


func test_fourth_slot_requires_matching_proof_in_the_same_room() -> void:
	var gen := Maps.new()
	var cases := [
		["manor",6,"T05","I37",{"original":"a","delivered_replica":"b"},{"delivered_replica":"a"}],
		["warehouse",1,"B05","I38",{"delivery":"receive","shipment":"a","expected_shipment":"a",
			"recipient":"b","expected_recipient":"b"},{"recipient":"c"}],
		["manor",6,"S08","I39",{"hideout":"discoverable"},{"hideout":"missing"}],
		["inn",1,"S01","I40",{"light":"lamp","light_action":true},{"light_action":false}]]
	for sample: Array in cases:
		var map := gen.build(sample[0],sample[1],0)
		var tested := false
		for p: Vector2i in map.rooms:
			if map.rooms[p].id != sample[2]:
				continue
			var key := "%d/%d/I3" % [p.x,p.y]
			var proof: Dictionary = sample[4]
			var items: Dictionary = World.populate(map,1,{p:proof}).objects
			assert_eq(items[key].type,sample[3])
			for ref: String in items:
				if ref.ends_with("I3"):
					assert_eq(ref,key)
			proof.merge(sample[5],true)
			assert_false(World.objects(map,{p:proof}).has(key))
			tested = true
			break
		assert_true(tested)


func test_merchant_without_shop_uses_qualified_support() -> void:
	var w := World.populate(Maps.new().build("merchant",1,10),1)
	assert_false(w.is_empty())
	if not w.is_empty():
		assert_eq(w.staff[1].id,"N16")
		assert_eq(w.objects[w.staff[1].object].type,"I19")


func test_all_interactions_remain_accessible_with_full_staff() -> void:
	var gen := Maps.new()
	for family: String in Maps.FAMILIES:
		var map := gen.build(family,Maps.FAMILIES[family].limit,0)
		var w := World.populate(map,1)
		var reserved := {}
		for actor: Dictionary in w.staff:
			reserved[actor.post] = true
		var reachable := World.Schedule.paths(map,reserved)
		for item: Dictionary in w.objects.values():
			if item.type.begins_with("I"):
				assert_false(reserved.has(item.cell))
				assert_has(reachable,item.cell)
		for actor: Dictionary in w.staff:
			assert_eq(actor.blocks.front().path,World.Schedule.path(reachable,actor.post))
