extends GutTest

const Maps = preload("res://sim/maps/generator.gd")
const RANGES := {"market":[1,15],"inn":[1,10],"warehouse":[1,30],"guild":[6,30],
	"manor":[6,30],"townhall":[11,30],"exchange":[6,30],"palace":[16,30],"castle":[11,30]}


func test_new_families_boundaries_and_repeatability() -> void:
	var gen := Maps.new()
	assert_eq(Maps.FAMILIES.size(),12)
	for id: String in RANGES:
		var low: int = RANGES[id][0]
		var high: int = RANGES[id][1]
		assert_true(gen.build(id,low-1,41).is_empty())
		assert_true(gen.build(id,high+1,41).is_empty())
		for k in [low,high]:
			var w := gen.build(id,k,41)
			assert_false(w.is_empty(),id+str(k))
			if w.is_empty():
				continue
			assert_eq(gen.check(w),"")
			assert_eq_deep(w,gen.build(id,k,41))
			assert_ne(w.routes[0],w.routes[1])
			assert_eq(w.entries.size(),3 if k <= 10 else 2)
			assert_eq(w.rooms[w.target].id,Maps.FAMILIES[id].goal)
			if id == "castle":
				assert_gte(w.edges-w.rooms.size()+1,2)
