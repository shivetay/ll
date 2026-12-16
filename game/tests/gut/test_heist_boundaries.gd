extends GutTest

const Importer = preload("res://sim/input/scenario_import.gd")
const Heist = preload("res://sim/visit/heist.gd")

var importer: Importer
var data: Dictionary


func before_each() -> void:
	importer = Importer.new()
	assert_eq(importer.import_file("res://data/castles/m0.json"), [])
	data = importer.snapshot()


func test_world_can_block_but_only_revealed_detour_can_be_used() -> void:
	data.location.grid[0] = "##....#"
	data.knowledge.visible_rows[0] = "##????#"
	data.location.points["barrier"] = [4, 1]
	data.location.blocked = ["plate", "barrier"]
	assert_eq(importer.import_text(JSON.stringify(data), "secret.json"), [])
	var dry := Heist.rehearse(importer.knowledge_view(), data.plan)
	assert_eq(dry.tick, 90)
	var hidden := Heist.execute(importer.snapshot())
	assert_eq(hidden.code, "NO_ROUTE")
	assert_eq(hidden.tick, 40)
	data.knowledge.visible_rows[0] = "##?...#"
	assert_eq(importer.import_text(JSON.stringify(data), "revealed.json"), [])
	var known := Heist.execute(importer.snapshot())
	assert_eq(known.code, "SUCCESS")
	assert_eq(known.tick, 110)
	assert_eq_deep(known.timeline[2].cells, [[3, 1], [3, 0], [4, 0], [5, 0], [5, 1]])


func test_trace_identifies_entry_even_when_routes_converge() -> void:
	var west := Heist.execute(data)
	var dry := Heist.rehearse(importer.knowledge_view(), data.plan)
	data.plan.entry = "south"
	var south := Heist.execute(data)
	assert_ne(west.digest, south.digest)
	assert_ne(dry.digest, Heist.rehearse(importer.knowledge_view(), data.plan).digest)
	assert_eq(south.digest, Heist.execute(data).digest)
	var frames: Array = JSON.parse_string(south.trace)
	assert_false(frames[0][2].is_empty())
	if not frames[0][2].is_empty():
		var initial: Dictionary = frames[0][2][0][3]
		assert_eq(initial.entry, "south")
		assert_eq(initial.cell, [1.0, 2.0])
		assert_eq(int(initial.start_min), 960)


func test_guards_advance_but_player_enters_only_when_window_opens() -> void:
	data.contract.window_s = [30, 180]
	data.location.grid[0] = ".#.##.#"
	data.knowledge.visible_rows[0] = "?#?##?#"
	data.location.points.tower = [0, 0]
	assert_eq(importer.import_text(JSON.stringify(data), "later.json"), [])
	var world := importer.snapshot()
	var early := Heist.execute(world, 29)
	assert_eq(early.code, "SUCCESS")
	assert_eq(early.digest, Heist.execute(world).digest)
	var at_open := Heist.execute(world, 30)
	assert_eq(at_open.code, "DETECTED")
	assert_eq(at_open.cause.observed_at, 30)
	var frames: Array = JSON.parse_string(at_open.trace)
	assert_eq(frames[29 * 7][2], [])
	assert_eq(frames[29 * 7 + 2][2][0][3].active, ["g1"])
	assert_false(frames[30 * 7][2].is_empty())
