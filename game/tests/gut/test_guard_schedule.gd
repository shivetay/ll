extends GutTest

const Visit = preload("res://sim/ai/guard_visit.gd")
const Schedule = preload("res://sim/ai/guard_schedule.gd")
const Importer = preload("res://sim/input/scenario_import.gd")

var data: Dictionary


func before_each() -> void:
	var importer := Importer.new()
	assert_eq(importer.import_file("res://data/castles/m0.json"), [])
	data = importer.snapshot()


func test_single_shared_boundary_and_known_pcg_samples() -> void:
	for pair in [[42, 59], [1, 60], [3, 61]]:
		data.seed = "%016x" % pair[0]
		var schedule := Schedule.new()
		assert_eq(schedule.prepare(data, true), OK)
		assert_eq(schedule.active(pair[1] - 1), ["g1"])
		assert_eq(schedule.active(pair[1]), ["g2"])
		assert_eq(schedule.active(180), [])
		assert_eq(schedule.choice.boundary, pair[1])
		if pair[0] == 42:
			assert_eq(schedule.choice.sample, 158304867)
	var fixed := Schedule.new()
	assert_eq(fixed.prepare(data), OK)
	assert_eq(fixed.active(59), ["g1"])
	assert_eq(fixed.active(60), ["g2"])
	assert_eq(data.location.guards[0].shift, [0, 60])


func test_patrol_uses_real_edges_and_rejects_impossible_orders() -> void:
	var schedule := Schedule.new()
	assert_eq(schedule.prepare(data, false, {"g1": ["bell", "seal", "tower"]}), OK)
	assert_eq(schedule.routes.g1, [Vector2i(2, 0), Vector2i(2, 1), Vector2i(3, 1),
		Vector2i(2, 1), Vector2i(2, 0)])
	assert_eq(schedule.arrivals.g1, [10, 20, 40])
	assert_eq(Schedule.new().prepare(data, false, {"g1": ["east", "west"]}), ERR_TIMEOUT)
	data.location.grid[1] = "....#.."
	assert_eq(Schedule.new().prepare(data, false, {"g1": ["book"]}), ERR_CANT_RESOLVE)


func test_local_time_has_no_extra_visit_charge() -> void:
	for pair in [[119, "day"], [779, "evening"], [959, "night"], [1439, "dawn"]]:
		data.plan.start_min = pair[0]
		var schedule := Schedule.new()
		assert_eq(schedule.prepare(data), OK)
		assert_ne(schedule.local_time(59).light, pair[1])
		assert_eq(schedule.local_time(60).light, pair[1])
	data.plan.start_min = 1139
	var midnight := Schedule.new()
	assert_eq(midnight.prepare(data), OK)
	assert_eq(midnight.local_time(59).clock, 1439)
	assert_eq(midnight.local_time(60).clock, 0)
	assert_eq(midnight.local_time(60).day, 1)
	assert_eq(data.world.minute, 960)


func test_patrol_must_finish_before_visit_closes() -> void:
	var schedule := Schedule.new()
	assert_eq(Schedule.new().prepare(data, false, {"g2": ["west", "east"]}), ERR_TIMEOUT)
	data.contract.window_s = [0, 95]
	assert_eq(schedule.prepare(data, false, {"g2": ["west"]}), ERR_TIMEOUT)
	data.contract.window_s = [0, 121]
	assert_eq(schedule.prepare(data, false, {"g2": ["west"]}), OK)
	assert_eq(schedule.arrivals.g2, [120])


func test_shift_handover_still_allows_arrival_in_phase_one() -> void:
	var visit := Visit.new()
	assert_eq(visit.prepare(data, false, {"g1": ["east", "book"]}), OK)
	assert_eq(visit.schedule.arrivals.g1, [50, 60])
	for tick in 60:
		visit.advance([])
	assert_eq(visit.positions.g1, Vector2i(6, 1))
	var changes := visit.advance([])
	assert_eq(changes[1][0][3].cell, [5, 1])
	assert_eq(changes[3][0][3].active, ["g2"])
