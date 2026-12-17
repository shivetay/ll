extends GutTest

const Importer = preload("res://sim/input/scenario_import.gd")
const Heist = preload("res://sim/visit/heist.gd")
const Memory = preload("res://sim/ai/guard_memory.gd")
var data: Dictionary


func before_each() -> void:
	var importer := Importer.new()
	assert_eq(importer.import_file("res://data/castles/m1.json"), [])
	data = importer.snapshot()
	data.location.courtyard = 1


func _ticks(result: Dictionary, kind: String) -> Array:
	var ticks := []
	for event: Dictionary in result.get("security", []):
		if event.kind == kind:
			ticks.append(event.tick)
	return ticks


func test_guard_sees_ongoing_theft_after_investigating_bark() -> void:
	data.plan.steps.insert(3, ["wait", 10])
	var result := Heist.execute(data)
	assert_eq(result.code, "RETREAT")
	assert_false(result.effects.has("ledger"))
	assert_eq(_ticks(result, "SEEN"), [26])
	assert_eq(_ticks(result, "CHASE"), [])
	data.plan.backup = {"stance": "bold", "rules": []}
	result = Heist.execute(data)
	assert_eq(result.code, "CAUGHT")
	assert_eq(_ticks(result, "CHASE"), [31])
	assert_eq(_ticks(result, "CONTACT"), [51])
	assert_eq(result.digest, Heist.execute(data).digest)


func test_report_does_not_consume_first_direct_observation() -> void:
	var memory := Memory.new()
	var report := {"kind": "report", "origin_id": "loot", "person": "", "cell": [5, 1]}
	var sight := {"kind": "violation", "origin_id": "loot", "person": "player", "cell": [5, 1]}
	memory.apply(1, [report])
	assert_false(memory.scores.has("person:player"))
	assert_eq(memory.apply(2, [report]), [])
	memory.apply(3, [sight])
	assert_eq(memory.state, "Alert")
	assert_eq(memory.apply(4, [sight, report]), [])


func test_maid_returning_during_theft_calls_once_even_with_guard_asleep() -> void:
	data.plan.start_min += 1
	data.plan.steps = [["move", "bell"], ["A05", "sleep"]] + data.plan.steps
	data.plan.steps.insert(5, ["wait", 120])
	data.plan.steps.insert(5, ["wait", 90])
	var result := Heist.execute(data)
	assert_eq(result.code, "SUCCESS")
	assert_eq(_ticks(result, "WITNESS"), [270])
	assert_eq(_ticks(result, "REPORTED"), [])
	assert_eq(_ticks(result, "SEEN"), [])


func test_south_report_starts_inspection_despite_louder_wire() -> void:
	data.plan.entry = "south"
	data.plan.start_min += 1
	data.plan.steps.insert(1, ["wait", 60])
	var result := Heist.execute(data)
	assert_eq(_ticks(result, "WIRE"), [1])
	assert_eq(_ticks(result, "REPORTED"), [1])
	var moves := []
	for frame: Array in JSON.parse_string(result.trace):
		for change: Array in frame[2]:
			if change[1] == "g1" and change[3].get("reason") == "investigate_place":
				moves.append([int(frame[0]), int(change[3].cell[0]), int(change[3].cell[1])])
	assert_eq_deep(moves, [[11, 2, 1], [21, 1, 1], [31, 1, 2]])


func test_optional_plate_does_not_disable_courtyard_or_wire() -> void:
	data.location.objects = data.location.objects.filter(func(o): return o.id != "tile")
	data.location.points.erase("plate")
	var importer := Importer.new()
	assert_eq(importer.import_text(JSON.stringify(data), "test"), [])
	var view := importer.knowledge_view()
	assert_false(view.points.has("passage"))
	assert_true(view.rules.has("security"))
	assert_true(view.rules.has("courtyard"))
	var result := Heist.execute(importer.snapshot())
	assert_has(_ticks(result, "BARK"), 5)
	data.plan.entry = "south"
	assert_eq(_ticks(Heist.execute(data), "WIRE"), [1])


func test_last_occupied_second_is_visible_but_finished_loot_is_not() -> void:
	data.plan.start_min += 1
	data.plan.steps = [["move", "bell"], ["A05", "sleep"]] + data.plan.steps
	data.plan.steps.insert(5, ["wait", 120])
	data.plan.steps.insert(5, ["wait", 75])
	var result := Heist.execute(data)
	assert_eq(_ticks(result, "WITNESS"), [270])
	data.plan.steps[5][1] = 74
	result = Heist.execute(data)
	assert_eq(result.code, "SUCCESS")
	assert_eq(_ticks(result, "WITNESS"), [])
