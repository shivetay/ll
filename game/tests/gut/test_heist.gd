extends GutTest

const Importer = preload("res://sim/input/scenario_import.gd")
const Heist = preload("res://sim/visit/heist.gd")

var data: Dictionary


func before_each() -> void:
	var importer := Importer.new()
	assert_eq(importer.import_file("res://data/castles/m0.json"), [])
	data = importer.snapshot()


func test_control_routes_are_repeatable_and_charge_only_the_copy() -> void:
	for stamp in [true, false]:
		if not stamp:
			data.plan.steps.remove_at(1)
		var original := data.duplicate(true)
		var first := Heist.execute(data)
		var second := Heist.execute(data)
		assert_eq(first.get("code"), "SUCCESS" if stamp else "MISSING_STAMP")
		assert_true(first.has("trace"))
		assert_eq(first.tick, 90 if stamp else 80)
		assert_eq(first.timeline.map(func(row: Dictionary): return row.end_s),
			[30, 40, 60, 70, 80, 90] if stamp else [30, 50, 60, 70, 80])
		assert_eq(first.return_min, 2400)
		assert_eq(first.fatigue, 16)
		assert_eq(first.trace, second.trace)
		assert_eq(first.digest, first.trace.sha256_text())
		assert_eq_deep(data, original)
		print("LL012 ", Engine.get_architecture_name(), " ", first.code, " ", first.digest)


func test_last_second_and_terminal_phase() -> void:
	data.plan.steps.push_front(["wait", 89])
	var before := Heist.execute(data)
	assert_eq(before.code, "SUCCESS")
	assert_eq(before.tick, 179)
	assert_string_contains(before.trace, "[179,2,")
	data.plan.steps[0][1] = 90
	var closed := Heist.execute(data)
	assert_eq(closed.code, "WINDOW_CLOSED")
	assert_true(closed.has("trace"))
	if closed.has("trace"):
		assert_eq(closed.tick, 180)
		assert_eq(closed.timeline.back().action, "move")
		assert_string_contains(closed.trace, "[180,1,")
		assert_false(closed.trace.contains("[180,2,"))


func test_south_entry_arrives_before_change_of_shift() -> void:
	data.plan.entry = "south"
	var result := Heist.execute(data)
	assert_eq(result.tick, 90)
	assert_eq(result.timeline[0].cells[0], [1, 2])
	var trace: Array = JSON.parse_string(result.trace)
	assert_eq(trace[60 * 7][2][0][3].cell, [5.0, 1.0])
	assert_eq(trace[60 * 7 + 1][2][0][3].completed, "move")
	assert_eq(trace[60 * 7 + 2][2][0][3].active, ["g2"])


func test_hidden_block_changes_execution_only() -> void:
	var castle := preload("res://sim/map/castle.gd")
	var dry := Heist.rehearse(castle.project(data), data.plan)
	assert_eq(dry.code, "SUCCESS")
	assert_false(dry.has("fatigue"))
	assert_false(dry.trace.contains("g2"))
	data.location.blocked.append("book")
	var again := Heist.rehearse(castle.project(data), data.plan)
	assert_eq_deep(dry, again)
	var result := Heist.execute(data)
	assert_eq(result.code, "NO_ROUTE")
	assert_eq(result.tick, 40)


func test_observed_violation_stops_at_bell_and_records_cause() -> void:
	var result := Heist.execute(data, 20)
	assert_eq(result.code, "DETECTED")
	assert_true(result.has("cause"))
	if result.has("cause"):
		assert_eq(result.tick, 20)
		assert_eq(result.cause.source, "g1")
		assert_eq(result.cause.observed_at, 20)
		assert_eq(result.cause.kind, "violation")
		assert_eq(result.timeline.size(), 0)
		assert_false(result.trace.contains("[20,6,"))
