extends GutTest

const Castle = preload("res://sim/map/castle.gd")
const Importer = preload("res://sim/input/scenario_import.gd")

var data: Dictionary


func before_each() -> void:
	var importer := Importer.new()
	assert_eq(importer.import_file("res://data/castles/m0.json"), [])
	data = importer.snapshot()


func test_both_entries_and_plan_b_cost() -> void:
	assert_eq(data.location.points.size(), 9)
	assert_eq(data.location.entries, ["west", "south"])
	var expected := {
		"west": [[0, 1], [1, 1], [2, 1], [3, 1]],
		"south": [[1, 2], [1, 1], [2, 1], [3, 1]],
	}
	for graph in [Castle.planner(data), Castle.execution(data)]:
		for entry: String in data.location.entries:
			var first: Dictionary = graph.route(entry, "seal")
			assert_eq_deep(first.cells, expected[entry])
			assert_eq(first.seconds, 30)
			var travel: int = first.seconds + graph.route("seal", "book").seconds \
				+ graph.route("book", "east").seconds
			assert_eq(travel + data.rules.use + data.rules.take + data.rules.exit, 90)


func test_guard_boundary_and_fog_groups() -> void:
	assert_eq(data.location.guards.size(), 2)
	assert_eq(data.location.guards[0].point, "tower")
	assert_eq(data.location.guards[1].point, "loft")
	assert_eq(Castle.on_duty(data, 0), ["g1"])
	assert_eq(Castle.on_duty(data, 59), ["g1"])
	assert_eq(Castle.on_duty(data, 60), ["g2"])
	assert_eq(Castle.on_duty(data, 179), ["g2"])
	assert_eq(Castle.on_duty(data, 180), [])
	assert_eq(Castle.FOG_ZONES, [["tower", "loft"], ["plate"]])


func test_trap_details_only_in_execution() -> void:
	var planner := Castle.planner(data)
	for id in ["tower", "loft", "plate", "missing"]:
		assert_eq_deep(planner.route("west", id), {"code": "TARGET_UNAVAILABLE"})
		assert_false(planner.points.has(id))
	var full := Castle.execution(data)
	assert_eq_deep(full.route("west", "plate"), {"code": "BLOCKED", "id": "tile"})
	assert_eq(full.route("west", "loft").code, "BLOCKED")
	data.location.blocked.append("bell")
	assert_eq(Castle.execution(data).route("west", "seal").code, "NO_ROUTE")
	assert_eq_deep(Castle.planner(data).route("west", "seal"), planner.route("west", "seal"))


func test_broken_corridor_rejected_by_both_graphs_and_importer() -> void:
	data.location.grid[1] = "....#.."
	data.knowledge.visible_rows[1] = "....#.."
	for graph in [Castle.planner(data), Castle.execution(data)]:
		assert_eq(graph.route("seal", "book").code, "NO_ROUTE")
	var errors := Importer.new().import_text(JSON.stringify(data), "wall.json")
	assert_eq(errors[0].code, "NO_ROUTE")
	assert_eq(errors[0].path, "/plan/steps/2/1")


func test_importer_accepts_both_starts_until_the_last_second() -> void:
	for entry: String in data.location.entries:
		data.plan.entry = entry
		var copy := data.duplicate(true)
		copy.plan.steps.push_front(["wait", 89])
		var importer := Importer.new()
		assert_eq(importer.import_text(JSON.stringify(copy), entry), [])
		copy.plan.steps[0][1] = 90
		assert_eq(importer.import_text(JSON.stringify(copy), entry)[0].code, "WINDOW_CLOSED")


func test_closed_edge_encodings_and_invalid_input() -> void:
	var graph := Castle.execution(data)
	for edge in [["book", "east"], [[5, 1], [6, 1]], [Vector2i(5, 1), Vector2i(6, 1)]]:
		assert_eq(graph.route("book", "east", edge).code, "NO_ROUTE")
		assert_eq(graph.route("east", "book", edge).code, "NO_ROUTE")
		assert_eq(graph.route("book", "east").seconds, 10)
	for bad in [["book"], ["book", "unknown"], ["book", "seal"], [[5, 1], [7, 1]],
			[[5, 1], [6, 0]], [[5, 1], [6, 1, 0]], ["book", "book"]]:
		assert_eq(graph.route("book", "east", bad).code, "INVALID_EDGE")


func test_visible_floor_does_not_disclose_a_hidden_point() -> void:
	var original := Castle.planner(data)
	data.location.points["hidden_alias"] = [4, 1]
	data.location.points.plate = [4, 1]
	var importer := Importer.new()
	assert_eq(importer.import_text(JSON.stringify(data), "hidden.json"), [])
	var planner := Castle.planner(importer.snapshot())
	assert_eq_deep(planner.points, original.points)
	assert_eq_deep(planner.route("west", "plate"), planner.route("west", "missing"))
	assert_eq_deep(planner.route("seal", "book"), original.route("seal", "book"))
	var full := Castle.execution(importer.snapshot())
	assert_eq_deep(full.route("west", "plate"), {"code": "BLOCKED", "id": "tile"})
	assert_eq(full.route("seal", "book").code, "NO_ROUTE")


func test_shared_blocked_cell_has_stable_diagnostics() -> void:
	data.location.points.tower = [5, 0]
	for iteration in 2:
		var graph := Castle.execution(data)
		assert_eq_deep(graph.route("west", "tower"), {"code": "BLOCKED", "id": "loft"})
		data.location.blocked.reverse()
	data.location.points.plate = [5, 0]
	data.location.objects.append({"id": "wire", "kind": "trap", "point": "loft"})
	for iteration in 2:
		var graph := Castle.execution(data)
		assert_eq_deep(graph.route("west", "loft"), {"code": "BLOCKED", "id": "tile"})
		data.location.blocked.reverse()
		data.location.objects.reverse()
