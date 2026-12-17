extends GutTest

const Civilian = preload("res://sim/ai/civilian.gd")
const Profile = preload("res://data/courtyard.gd")
const Importer = preload("res://sim/input/scenario_import.gd")
const Guards = preload("res://sim/ai/guard_visit.gd")
var data: Dictionary


func before_each() -> void:
	var importer := Importer.new()
	assert_eq(importer.import_file("res://data/castles/m1.json"), [])
	data = importer.snapshot()


func test_service_interruption_resumes_current_block_without_teleport() -> void:
	var clerk := Civilian.new(Profile.PEOPLE[1], data.location)
	assert_true(clerk.reserve("client", "copy"))
	assert_false(clerk.reserve("other", "copy"))
	clerk.interrupt(85, 15)
	assert_true(clerk.service.is_empty())
	clerk.advance(99)
	assert_eq(clerk.activity, "interrupted")
	clerk.advance(100)
	assert_eq(clerk.activity, "walk")
	assert_eq(clerk.cell, Vector2i(3, 1))
	for tick in range(101, 116):
		clerk.advance(tick)
	assert_eq(clerk.cell, Vector2i(0, 1))
	assert_eq(clerk.activity, "break")
	assert_false(clerk.reserve("client", "copy"))


func test_keeper_needs_actual_sight_and_anonymous_report_only_carries_place() -> void:
	var keeper := Civilian.new(Profile.PEOPLE[2], data.location)
	assert_true(keeper.observe(0, []).is_empty())
	var signal_data := {"kind": "violation", "cell": Vector2i(5, 0), "origin_id": "entry", "person": "player"}
	assert_true(keeper.observe(1, [signal_data]).is_empty())
	signal_data.cell = Vector2i(1, 1)
	var fact := keeper.observe(2, [signal_data])
	assert_eq(fact.source, "ada")
	assert_true(keeper.observe(3, [signal_data]).is_empty())
	var guards := Guards.new()
	assert_eq(guards.prepare(data), OK)
	for tick in 3:
		guards.advance([])
	assert_true(guards.receive(fact))
	guards.advance([])
	assert_false(guards.memory.g1.scores.has("person:player"))
	assert_eq(guards.memory.g1.last["place:1,1"].observed_at, 2)
	assert_true(guards.memory.g2.last.is_empty())


func test_report_cannot_arrive_in_same_tick_and_keeps_last_visible_location() -> void:
	var maid := Civilian.new(Profile.PEOPLE[0], data.location)
	var guards := Guards.new()
	assert_eq(guards.prepare(data), OK)
	var event := {"kind": "violation", "cell": Vector2i(5, 1), "origin_id": "loot", "person": "player"}
	var fact := maid.observe(0, [event])
	assert_false(guards.receive(fact))
	guards.advance([])
	event.cell = Vector2i(1, 2)
	assert_true(guards.receive(fact))
	guards.advance([])
	assert_true(guards.memory.g1.last.has("place:5,1"))
	assert_false(guards.memory.g1.last.has("place:1,2"))
	assert_false(guards.memory.g1.last.has("person:player"))


func test_listed_arrival_requires_sight_and_unlisted_arrival_is_reported() -> void:
	var keeper := Civilian.new(Profile.PEOPLE[2], data.location)
	var arrival := {"kind": "arrival", "origin_id": "door", "person": "marta", "cell": Vector2i(5, 0)}
	assert_true(keeper.observe(0, [arrival]).is_empty())
	assert_true(keeper.arrivals.is_empty())
	arrival.cell = Vector2i(1, 2)
	assert_true(keeper.observe(1, [arrival]).is_empty())
	assert_eq(keeper.arrivals, {"marta": 1})
	arrival.origin_id = "other"
	arrival.person = "player"
	assert_eq(keeper.observe(2, [arrival]).get("person"), "player")
	assert_false(keeper.arrivals.has("player"))


func test_meeting_requires_both_people_and_interruption_releases_station() -> void:
	var yard := preload("res://sim/ai/courtyard.gd").new(data.location, 960)
	var guards := Guards.new()
	assert_eq(guards.prepare(data), OK)
	var alarm := preload("res://sim/ai/visit_security.gd").new()
	for tick in range(216):
		yard.advance(tick, [Vector2i(0, 1)], [], false, guards, alarm, false)
		if tick == 200:
			assert_true(yard.people.leon.service.is_empty())
	assert_eq(yard.people.leon.service.get("participant"), "marta")
	yard.people.marta.interrupt(216, 5)
	yard.advance(216, [Vector2i(0, 1)], [], false, guards, alarm, false)
	assert_true(yard.people.leon.service.is_empty())
