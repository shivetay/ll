extends GutTest

const Castle = preload("res://sim/map/castle.gd")
const Importer = preload("res://sim/input/scenario_import.gd")
const Reader = preload("res://sim/input/scenario_json.gd")

var data: Dictionary
var cases: Dictionary


func before_each() -> void:
	var importer := Importer.new()
	assert_eq(importer.import_file("res://data/castles/m0.json"), [])
	data = importer.snapshot()
	var reader := Reader.new()
	var source := FileAccess.get_file_as_string("res://tests/gut/ll030_castle.json")
	var spec: Dictionary = reader.read(source)
	assert_eq(reader.errors, [])
	assert_eq(spec.schema, 1)
	assert_eq(spec.content, data.content)
	assert_eq(spec.plan, data.plan.id)
	cases = {}
	for variant: Dictionary in spec.cases:
		cases[variant.id] = variant
	assert_eq(cases.size(), 3)


## Czas dotarcia planu B bez zakłóceń, wyliczony z tras i kosztów paczki.
func _arrival() -> int:
	var graph := Castle.execution(data)
	var elapsed := 0
	var point: String = data.plan.entry
	for step: Array in data.plan.steps:
		if step[0] == "move":
			elapsed += graph.route(point, step[1]).seconds
			point = step[1]
		elif step[0] == "exit":
			assert_eq(point, data.location.exit)
			return elapsed
		else:
			elapsed += data.rules[step[0]]
	fail_test("Brak wyjścia w planie B")
	return -1


## LL-008 sprawdza jednoczesność i warunki kontaktu. Wynik jest wzorcem dla LL-012.
func test_contact_on_exit_boundary() -> void:
	var event: Dictionary = cases.contact_a14.event
	assert_eq(event.tick, _arrival() + data.rules.exit)
	assert_eq(event.phase, 1)
	assert_has(Castle.on_duty(data, event.tick), event.actor)
	assert_eq(event.state, "Chase")
	assert_true(event.authorized)
	assert_eq(event.point, data.location.exit)
	assert_eq_deep(cases.contact_a14.expected,
		{"tick": 90, "state": "CAPTURED", "a14_completed": false, "terminal": true})


func test_closed_edge_with_and_without_detour() -> void:
	for id in ["closed_edge", "detour"]:
		var variant: Dictionary = cases[id]
		var event: Dictionary = variant.event
		var expected: Dictionary = variant.expected
		var copy := data.duplicate(true)
		for cell: Array in variant.get("open_cells", []):
			var x: int = cell[0]
			var y: int = cell[1]
			copy.location.grid[y][x] = "."
			copy.knowledge.visible_rows[y][x] = "."
		assert_eq(event.tick, _arrival())
		assert_eq(event.phase, 1)
		assert_eq(expected.tick, event.tick)
		assert_eq(expected.point, event.edge[0])
		assert_eq(event.edge[1], data.location.exit)
		var graph := Castle.execution(copy)
		var edge := [graph.points[event.edge[0]], graph.points[event.edge[1]]]
		var direct := graph.route(expected.point, data.location.exit)
		assert_eq(direct.seconds, data.rules.move)
		var route := graph.route(expected.point, data.location.exit, edge)
		assert_eq(route.code, expected.state)
		if id == "closed_edge":
			assert_eq(route.code, "NO_ROUTE")
			assert_eq(expected.reason, "path_blocked")
			assert_false(expected.a14_completed)
		else:
			assert_eq_deep(route.cells, expected.cells)
			assert_eq(event.tick + route.seconds, expected.arrival)
			assert_eq(expected.arrival + data.rules.exit, expected.exit)
			assert_lt(expected.exit, data.contract.window_s[1])
			assert_true(expected.a14_completed)
		assert_eq_deep(graph.route(expected.point, data.location.exit), direct)
