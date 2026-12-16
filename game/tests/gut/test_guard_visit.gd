extends GutTest

const Visit = preload("res://sim/ai/guard_visit.gd")
const Importer = preload("res://sim/input/scenario_import.gd")
const Clock = preload("res://sim/time/visit_clock.gd")

var data: Dictionary


func before_each() -> void:
	var importer := Importer.new()
	assert_eq(importer.import_file("res://data/castles/m0.json"), [])
	data = importer.snapshot()


func test_control_plan_and_sight_at_bell() -> void:
	var visit := Visit.new()
	assert_eq(visit.prepare(data), OK)
	var event := {"origin_id": "b1", "cell": Vector2i(2, 1), "kind": "allowed", "person": "p1"}
	visit.advance([event])
	assert_eq(visit.memory.g1.state, "Routine")
	assert_eq(visit.memory.g1.last, {})
	event.kind = "violation"
	var phases := visit.advance([event, event])
	assert_eq(visit.memory.g1.state, "Alert")
	assert_eq(visit.memory.g1.last.size(), 1)
	assert_eq(visit.memory.g1.last["person:p1"].origin_id, "b1")
	assert_eq(phases[4][0][3].observations.size(), 1)
	var wall := Visit.new()
	data.location.grid = ["##.##.#", "#######", "##.####"]
	assert_eq(wall.prepare(data), OK)
	event.cell = Vector2i(2, 2)
	wall.advance([event])
	assert_eq(wall.memory.g1.last, {})


func test_handover_delivers_once_without_identification() -> void:
	var visit := Visit.new()
	assert_eq(visit.prepare(data), OK)
	for tick in 59:
		visit.advance([])
	var noise := {"origin_id": "n1", "kind": "noise", "cell": Vector2i(2, 1),
		"volume": 500, "person": "p1", "recipient": "g2"}
	visit.advance([noise])
	assert_eq(visit.memory.g1.state, "Investigate")
	assert_eq(visit.memory.g2.last, {})
	var phases := visit.advance([])
	assert_eq(phases[3][0][3].active, ["g2"])
	var report: Dictionary = visit.memory.g2.last["place:2,1"]
	assert_eq(report.origin_id, "n1")
	assert_eq(report.person, "")
	assert_eq(report.tick, 60)
	assert_eq(report.observed_at, 59)
	assert_eq(visit.memory.g2.state, "Suspicious")
	visit.advance([])
	assert_eq(visit.memory.g2.last.size(), 1)


func test_patrol_position_pause_and_resume() -> void:
	var visit := Visit.new()
	assert_eq(visit.prepare(data, false, {"g1": ["bell", "seal"], "g2": ["book", "east"]}), OK)
	for tick in 10:
		visit.advance([])
	assert_eq(visit.positions.g1, Vector2i(2, 0))
	visit.advance([])
	assert_eq(visit.positions.g1, Vector2i(2, 1))
	for tick in range(11, 60):
		visit.advance([])
	assert_eq(visit.positions.g1, Vector2i(3, 1))
	visit.advance([{"origin_id": "n", "kind": "noise", "cell": Vector2i(5, 1), "volume": 600}])
	for tick in range(61, 110):
		visit.advance([])
	assert_eq(visit.positions.g2, Vector2i(5, 0))
	for tick in range(110, 137):
		visit.advance([])
	assert_eq(visit.memory.g2.state, "Routine")
	assert_eq(visit.positions.g2, Vector2i(6, 1))


func _trace(reverse_order: bool) -> String:
	var visit := Visit.new()
	assert_eq(visit.prepare(data, true, {"g1": ["bell", "seal", "tower"]}), OK)
	var clock := Clock.new()
	for tick in 180:
		var events := []
		if tick == 10:
			events = [{"origin_id": "a", "kind": "weak", "cell": Vector2i(3, 1)},
				{"origin_id": "b", "kind": "conflict", "cell": Vector2i(3, 1)}]
			if reverse_order:
				events.reverse()
		var phases := visit.advance(events)
		for phase in range(1, 8):
			if not clock.record(phase, phases.get(phase, [])):
				fail_test("Tik %d, faza %d, zmiany %s" % [tick, phase, phases.get(phase, [])])
				return ""
	assert_true(clock.trace_json().contains('"origin_id":"b"'))
	assert_true(clock.trace_json().contains('"sample":158304867'))
	return clock.trace_json().sha256_text()


func test_identical_trace_for_reordered_events() -> void:
	var digest := _trace(false)
	assert_eq(digest, _trace(true))
	assert_eq(digest, "24c08dc6f4c73624955bc8bfd2e6487a3d1b9fb4e7a592b031e7a1f897559437")
	print("LL009 ", Engine.get_architecture_name(), " ", digest)
