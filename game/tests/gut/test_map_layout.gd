extends GutTest

const Maps = preload("res://sim/maps/generator.gd")


const K1 := {
	"tavern":"830661283d15dda07112d741f37f02d4d79b111101f65f3c8556ea5201f2f7bb",
	"merchant":"ff7283fec3e232bbdcf6fb3ebfcae0759976c7102501ec01d1ca62c703cb35ce",
	"workshop":"f9781d3633b7846f187e20271d3d63afba6b50901847ca090db89f10afe9d1ae"}


func test_families_repeat_and_scale() -> void:
	var g := Maps.new()
	for family: String in Maps.FAMILIES:
		for k in [1,5,6,10,11,15,16,22]:
			if k > Maps.FAMILIES[family].limit:
				assert_true(g.build(family,k,41).is_empty())
				continue
			var hashes := {}
			for seed_value in [0,41,99999]:
				var world := g.build(family,k,seed_value)
				assert_false(world.is_empty(),family)
				if world.is_empty():
					return
				assert_eq(g.check(world),"")
				assert_eq_deep(world,g.build(family,k,seed_value))
				assert_gte(world.entries.size(),2)
				assert_gte(world.edges,world.rooms.size())
				assert_ne(world.routes[0],world.routes[1])
				for route: Array in world.routes:
					assert_ne(route.front(),world.hidden)
					assert_eq(route.back(),world.target)
					for i in range(1,route.size()):
						var side := Maps.Kit.DIR.find(route[i]-route[i-1])
						assert_gte(side,0)
						assert_true(world.rooms[route[i-1]].ports[side] in ["P","I"])
				assert_true(world.rooms.has(world.target))
				hashes[world.signature] = true
				if k == 1 and seed_value == 41:
					assert_eq(world.signature,K1[family])
			assert_eq(hashes.size(),3)
	assert_true(g.build("unknown",1,41).is_empty())
	assert_true(g.build("tavern",0,41).is_empty())


func test_corrupt_socket_wall_and_goal_are_rejected() -> void:
	var g := Maps.new()
	var world := g.build("tavern",1,41)
	var broken := world.duplicate(true)
	broken.rooms[world.target].ports = "----"
	assert_eq(g.check(broken),"BAD_SOCKET")
	broken = world.duplicate(true)
	broken.rooms[world.target].rows[5] = "#".repeat(12)
	assert_eq(g.check(broken),"BAD_TILE")
	broken = world.duplicate(true)
	broken.routes[1] = broken.routes[0]
	assert_eq(g.check(broken),"NO_ALTERNATIVE")
	broken = world.duplicate(true)
	broken.target = Vector2i(-50,-50)
	assert_eq(g.check(broken),"MISSING_TARGET")


func test_family_roles_attempts_and_stream_isolation() -> void:
	var g := Maps.new()
	for family: String in Maps.FAMILIES:
		var world := g.build(family,1,41)
		var rooms: Dictionary = world.rooms
		assert_eq(rooms.size(),9)
		assert_eq(world.entries.size(),3)
		match family:
			"merchant":
				assert_eq(rooms[Vector2i.ONE].id,"P03")
			"tavern":
				assert_eq(rooms[Vector2i.RIGHT].id,"S01")
			"workshop":
				assert_eq(rooms[Vector2i.ZERO].id,"B04")
				assert_eq(rooms[Vector2i.RIGHT].id,"B05")
				assert_eq(rooms[Vector2i(2,0)].id,"B04")
		assert_ne(g.build(family,1,41,7).signature,world.signature)
		assert_true(g.build(family,1,41,8).is_empty())
		var shuffled := g.kit.cards.keys()
		shuffled.reverse()
		var second := Maps.new()
		second.kit.cards = {}
		for id: String in shuffled:
			second.kit.cards[id] = g.kit.cards[id]
		assert_eq_deep(second.build(family,1,41),world)
