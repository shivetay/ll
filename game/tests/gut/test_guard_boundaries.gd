extends GutTest

const Visit = preload("res://sim/ai/guard_visit.gd")
const Importer = preload("res://sim/input/scenario_import.gd")
const Clock = preload("res://sim/time/visit_clock.gd")

var visit: Visit


func before_each() -> void:
	var importer := Importer.new()
	assert_eq(importer.import_file("res://data/castles/m0.json"), [])
	visit = Visit.new()
	assert_eq(visit.prepare(importer.snapshot()), OK)


func test_trace_edits_cannot_move_a_pending_report() -> void:
	for tick in 59:
		visit.advance([])
	var phases := visit.advance([{"kind": "noise", "origin_id": "n1", "volume": 500,
		"cell": Vector2i(2, 1), "recipient": "g2"}])
	phases[4][0][3].observations[0].cell[0] = 99
	var delivered := visit.advance([])
	assert_eq(delivered[3][1][3].received[0].cell, [2, 1])
	assert_eq(visit.memory.g1.last["place:2,1"].cell, [2, 1])
	assert_eq(visit.memory.g2.last.keys(), ["place:2,1"])


func test_string_name_ids_produce_a_serializable_trace() -> void:
	var phases := visit.advance([{"kind": &"violation", "origin_id": &"v1",
		"cell": Vector2i(2, 1), "person": &"p1", "recipient": &"g2"}])
	var clock := Clock.new()
	for phase in range(1, 8):
		assert_true(clock.record(phase, phases.get(phase, [])))
	assert_true(clock.trace_json().contains('"origin_id":"v1"'))
	assert_eq(visit.memory.g1.state, "Alert")


func test_lost_confirmation_is_not_decay() -> void:
	visit.advance([{"kind": "violation", "origin_id": "v1",
		"cell": Vector2i(2, 1), "person": "p1"}])
	var change: Dictionary = visit.advance([])[4][0][3]
	assert_eq(change.before, "Alert")
	assert_eq(change.state, "Investigate")
	assert_eq(change.reason, "lost_confirmation")
	assert_eq(visit.memory.g1.scores["person:p1"], 1000)
	for tick in range(2, 41):
		visit.advance([])
	change = visit.advance([])[4][0][3]
	assert_eq(visit.memory.g1.scores["person:p1"], 690)
	assert_eq(change.state, "Suspicious")
	assert_eq(change.reason, "decay")
