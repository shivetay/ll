extends GutTest

const Memory = preload("res://sim/ai/guard_memory.gd")


func _signal(id: String, kind: String, person := "") -> Dictionary:
	return {"origin_id": id, "kind": kind, "person": person, "cell": [2, 1], "source": "g1"}


func test_strongest_per_subject_tie_and_deduplication() -> void:
	var memory := Memory.new()
	var events := [_signal("z", "conflict"), _signal("a", "conflict"), _signal("b", "weak")]
	var trace := memory.apply(0, events)
	assert_eq(memory.scores["place:2,1"], 250)
	assert_eq(memory.last["place:2,1"].origin_id, "a")
	assert_eq(trace.size(), 3)
	assert_eq(memory.apply(1, events), [])
	assert_eq(memory.scores["place:2,1"], 250)
	for tick in range(2, 5):
		memory.apply(tick, [_signal(str(tick), "conflict")])
	assert_eq(memory.scores["place:2,1"], 1000)
	assert_eq(memory.state, "Investigate")
	assert_false(memory.scores.has("person:p1"))


func test_thresholds_decay_and_return() -> void:
	var memory := Memory.new()
	for i in 4:
		memory.apply(i, [_signal(str(i), "weak", "p1")])
	assert_eq(memory.state, "Suspicious")
	for tick in range(4, 14):
		memory.apply(tick, [])
	assert_eq(memory.scores["person:p1"], 400)
	memory.apply(14, [])
	assert_eq(memory.scores["person:p1"], 390)
	for tick in range(15, 30):
		memory.apply(tick, [])
	assert_eq(memory.state, "Routine")
	assert_eq(memory.last["person:p1"].tick, 3)


func test_recognition_requires_person_and_current_evidence() -> void:
	var memory := Memory.new()
	memory.apply(0, [_signal("sound", "noise")])
	assert_eq(memory.state, "Investigate")
	memory.apply(1, [_signal("sight", "violation", "p1")])
	assert_eq(memory.scores["person:p1"], 1000)
	assert_eq(memory.state, "Alert")
	memory.apply(2, [])
	assert_eq(memory.state, "Investigate")
	assert_eq(memory.last["person:p1"].cell, [2, 1])


func test_identified_conflict_needs_continuity_at_full_score() -> void:
	var memory := Memory.new()
	for i in 3:
		memory.apply(i, [_signal(str(i), "conflict", "p1")])
	assert_eq(memory.state, "Investigate")
	memory.apply(3, [])
	memory.apply(4, [_signal("again", "conflict", "p1")])
	assert_eq(memory.scores["person:p1"], 1000)
	assert_eq(memory.state, "Investigate")
	memory.apply(5, [_signal("continued", "conflict", "p1")])
	assert_eq(memory.state, "Alert")


func test_current_direct_observation_precedes_an_older_report() -> void:
	var memory := Memory.new()
	var old := _signal("message", "report")
	old["observed_at"] = 0
	var current := _signal("own", "weak")
	current["observed_at"] = 1
	memory.apply(1, [old, current])
	assert_eq(memory.last["place:2,1"].origin_id, "own")
	assert_eq(memory.scores["place:2,1"], 400)
