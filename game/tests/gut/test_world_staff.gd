extends GutTest

const World = preload("res://sim/maps/world.gd")
const Maps = preload("res://sim/maps/generator.gd")


func test_all_sites_have_reachable_unique_posts_and_continuous_shifts() -> void:
	var gen := Maps.new()
	assert_eq(World.DATA.data.actors.size(),36)
	for id: String in Maps.FAMILIES:
		var map := gen.build(id,Maps.FAMILIES[id].limit,41)
		var w := World.populate(map,7)
		assert_false(w.is_empty(),id)
		if w.is_empty():
			continue
		assert_eq_deep(w,World.populate(map,7))
		var posts := []
		var actors := []
		assert_gte(w.staff.size(),2)
		for a: Dictionary in w.staff:
			assert_false(a.post in posts)
			assert_false(a.id in actors)
			posts.append(a.post)
			actors.append(a.id)
			assert_true(w.objects.has(a.object))
			assert_eq(a.post.distance_squared_to(w.objects[a.object].cell),1)
			var last: int = a.blocks[0].start
			for b: Dictionary in a.blocks:
				assert_eq(b.start,last)
				assert_gt(b.end,b.start)
				last = b.end
				if b.has("path"):
					assert_eq(b.end-b.start,(b.path.size()-1)*World.STEP)
					for i in range(1,b.path.size()):
						assert_eq(b.path[i-1].distance_squared_to(b.path[i]),1)
			assert_eq(World.at(a,last),{})


func test_furniture_collides_and_double_interactions_have_distinct_ids() -> void:
	var gen := Maps.new()
	var pair := false
	for n in 8:
		var w := gen.build("tavern",1,n)
		var items := World.objects(w)
		var positions := []
		for ref: String in items:
			var item: Dictionary = items[ref]
			var local: Vector2i = item.cell-item.room*12
			assert_false(item.cell in positions)
			positions.append(item.cell)
			assert_eq(w.rooms[item.room].rows[local.y][local.x],"#" if item.type.begins_with("M") else ".")
			if ref.ends_with("I2"):
				pair = true
				assert_ne(item.cell,items[ref.left(-1)+"0"].cell)
	assert_true(pair)


func test_required_posts_survive_weekend_and_walk_across_midnight() -> void:
	var map := Maps.new().build("palace",22,7)
	for day in range(1,8):
		var w := World.populate(map,day)
		assert_gte(w.staff.size(),2)
		assert_eq(w.staff[0].blocks[3].end-w.staff[0].blocks[1].start,480*60)
	var blocks := World.Schedule.blocks(1,900,[Vector2i.ZERO,Vector2i.RIGHT],false,0)
	var a := {"id":"night","blocks":blocks}
	assert_eq(World.at(a,19*3600).kind,"work")
	assert_eq(World.at(a,blocks[2].start).kind,"break")
	assert_eq(World.at(a,blocks[2].end).kind,"work")


func test_all_archetypes_can_appear_in_generated_sites() -> void:
	var samples := {
		"market":[[1,0],[1,1],[3,0],[11,0],[11,7]],
		"inn":[[1,0],[2,7],[7,41]],"warehouse":[[1,0],[1,41]],
		"guild":[[6,0],[6,7],[6,41],[7,0],[14,1]],"manor":[[6,0]],
		"townhall":[[11,0],[12,7],[16,1]],"exchange":[[6,0],[8,0]],
		"castle":[[11,0],[11,41],[13,41]],"tavern":[[3,7],[2,1]],"workshop":[[1,0],[1,7]]}
	var gen := Maps.new()
	var seen := {}
	for family: String in samples:
		for pair: Array in samples[family]:
			var w := World.populate(gen.build(family,pair[0],pair[1]),pair[1]+1)
			for actor: Dictionary in w.staff:
				seen[actor.id] = true
	for id: String in World.DATA.data.actors:
		assert_true(seen.has(id),id)
