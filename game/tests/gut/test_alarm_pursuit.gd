extends GutTest

const Alarm = preload("res://sim/ai/visit_security.gd")
const Guards = preload("res://sim/ai/guard_visit.gd")
const Importer = preload("res://sim/input/scenario_import.gd")
const Heist = preload("res://sim/visit/heist.gd")
var data: Dictionary


func before_each() -> void:
	var importer := Importer.new()
	assert_eq(importer.import_file("res://data/castles/m1.json"), [])
	data = importer.snapshot()


func test_report_occupies_guard_before_first_full_chase_edge() -> void:
	var alarm := Alarm.new()
	var guards := Guards.new()
	assert_eq(guards.prepare(data), OK)
	alarm.setup(data.location)
	var bell := Vector2i(2, 1)
	alarm.detect(10, "g1", bell)
	for tick in range(11, 26):
		if tick == 12:
			alarm.detect(tick, "g1", bell)
		alarm.advance(tick, 1800, guards)
		var caught := alarm.pursue(tick, guards, [bell], false, false, [])
		assert_eq(caught, tick == 25)
		if tick < 25:
			assert_eq(guards.positions.g1, Vector2i(2, 0))
	assert_eq(alarm.events.map(func(e): return e.kind), ["SEEN", "ALARM", "REPORTED", "ALARM", "CHASE", "CONTACT"])
	assert_eq(alarm.events[4].tick, 15)


func test_alarm_already_raised_last_edge_completes_before_shift_change() -> void:
	for seen in [49, 50, 51]:
		var alarm := Alarm.new()
		var guards := Guards.new()
		assert_eq(guards.prepare(data), OK)
		alarm.setup(data.location)
		alarm.raise_to(30, 2)
		var bell := Vector2i(2, 1)
		alarm.detect(seen, "g1", bell)
		var contacts := []
		for tick in range(seen + 1, 63):
			alarm.advance(tick, 1800, guards)
			if alarm.pursue(tick, guards, [bell], false, false, []):
				contacts.append(tick)
				break
		assert_eq(contacts, [seen + 10] if seen <= 50 else [])
		assert_eq(alarm.t2, 30)


func test_report_then_contact_on_last_second_of_watch() -> void:
	data.plan.backup = {"stance": "bold", "rules": []}
	data.plan.steps = [["wait", 44], ["run", "bell"], ["wait", 30]] + data.plan.steps
	var result := Heist.execute(data)
	assert_eq(result.code, "CAUGHT")
	assert_eq(result.tick, 60)
	assert_eq(result.digest, Heist.execute(data).digest)
