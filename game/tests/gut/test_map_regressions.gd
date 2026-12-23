extends GutTest

const Maps = preload("res://sim/maps/generator.gd")
var g := Maps.new()


func test_missing_and_mistyped_data_fail_closed() -> void:
	var world := g.build("merchant",1,41)
	for key: String in world:
		var bad := world.duplicate(true)
		bad.erase(key)
		assert_ne(g.check(bad),"",key)
		bad[key] = null
		assert_ne(g.check(bad),"",key)
	for key: String in world.rooms[world.target]:
		var bad := world.duplicate(true)
		bad.rooms[world.target].erase(key)
		assert_ne(g.check(bad),"",key)
		bad.rooms[world.target][key] = null
		assert_ne(g.check(bad),"",key)


func test_weighing_room_requires_a_compatible_open_neighbor() -> void:
	for n in [0,41]:
		var w := g.build("workshop",1,n)
		var neighbors := []
		for side in 4:
			if w.rooms[w.target].ports[side] != "I":
				continue
			var q: Vector2i = w.target+Maps.Kit.DIR[side]
			var r: Dictionary = w.rooms[q]
			neighbors.append(r.id)
			if r.id in ["B05","S07","T02"]:
				w.rooms[q] = g.kit.room("B04","A",0,r.ports)
		assert_true(neighbors.has("B05") or neighbors.has("S07") or neighbors.has("T02"))
		assert_eq(g.check(w),"BAD_NEIGHBOR")


func test_fixed_kitchen_participates_in_target_selection() -> void:
	var w := g.build("tavern",6,5)
	assert_eq(w.target,Vector2i(2,0))
	assert_eq(w.rooms[Vector2i(0,1)].id,"B01")
	var graph := {}
	for p: Vector2i in w.rooms:
		graph[p] = w.rooms[p].ports
	var depth := Maps.Audit.distances(graph,w.entries)
	for p: Vector2i in w.rooms:
		if w.rooms[p].id == "B01":
			assert_gte(depth[w.target],depth[p])
	w.target = Vector2i(0,1)
	w.routes = Maps.Audit.routes(graph,w.routes[0][0],w.target)
	assert_eq(g.check(w),"MISSING_TARGET")
	var original := g.build("tavern",6,3)
	assert_eq(g.check(original),"")


func test_unordered_rooms_and_entries() -> void:
	var w := g.build("tavern",1,41)
	var keys: Array = w.rooms.keys()
	keys.reverse()
	var rooms := {}
	for p: Vector2i in keys:
		rooms[p] = w.rooms[p]
	w.rooms = rooms
	assert_eq(g.check(w),"")
	w.entries.reverse()
	assert_eq(g.check(w),"")
	w.entries[1] = w.entries[0]
	assert_eq(g.check(w),"BAD_ENTRY")


func test_scale_version_and_signature_are_verified() -> void:
	var w := g.build("merchant",1,41)
	for key in ["signature","seed","version","attempt","k"]:
		var bad := w.duplicate(true)
		bad[key] = {"signature":"bad","seed":42,"version":"old","attempt":8,"k":22}[key]
		assert_ne(g.check(bad),"",key)
	var altered := w.duplicate(true)
	altered.signature = "0".repeat(64)
	assert_eq(g.check(altered),"BAD_SIGNATURE")
	w.k = 22
	assert_eq(g.check(w),"BAD_SCALE")
