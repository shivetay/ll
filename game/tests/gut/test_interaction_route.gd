extends GutTest

const F = preload("interaction_fixture.gd")


func test_move_reopens_route_and_preserves_static_grid() -> void:
	var v := F.visit()
	v.hero.fatigue = 75
	assert_eq(v.interactions.route("west","east").code,"NO_ROUTE")
	var r := v.play("A24","crate","")
	assert_eq(r.code,"OK")
	assert_eq(r.end_s,99)
	assert_eq(r.noise,400)
	assert_eq(v.state.rows,["...","#.#"])
	assert_eq(v.state.sites.crate.cell,[1,1])
	var next := F.Keys.Visit.new(v.state,v.hero,F.Keys.SEED)
	assert_eq(next.interactions.route("west","east").cells,[[0,0],[1,0],[2,0]])
	assert_ne(next.play("A24","crate","").code,"OK")


func test_blocked_destination_or_changed_prefab_keeps_route_closed() -> void:
	for change in ["occupied","wall","changed","interrupt"]:
		var v := F.visit()
		v.begin("A24","crate","")
		match change:
			"occupied": v.state.holders.leon.cell = [1,1]
			"wall": v.state.rows[1] = "###"
			"changed": v.state.sites.crate.to = [2,0]
		var r := v.interrupt(89) if change == "interrupt" else v.finish()
		assert_ne(r.code,"OK")
		assert_eq(v.state.sites.crate.cell,[1,0])
		assert_eq(v.interactions.route("west","east").code,"NO_ROUTE")


func test_move_requires_strength_and_approved_adjacent_floor() -> void:
	for change in ["skill","wall","range","unknown"]:
		var v := F.visit()
		match change:
			"skill": v.hero.strength = 2
			"wall": v.state.rows[1] = "###"
			"range": v.position = Vector2i(1,1)
			"unknown": v.state.sites.crate.known = false
		assert_ne(v.play("A24","crate","").code,"OK")
		assert_eq(v.tick,0)
