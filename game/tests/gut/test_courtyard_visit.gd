extends GutTest

const Importer = preload("res://sim/input/scenario_import.gd")
const Castle = preload("res://sim/map/castle.gd")
const Heist = preload("res://sim/visit/heist.gd")
var data: Dictionary


func before_each() -> void:
	var importer := Importer.new()
	assert_eq(importer.import_file("res://data/castles/m1.json"), [])
	data = importer.snapshot()


func test_optional_profile_is_private_until_execution_and_deterministic() -> void:
	var simple := Heist.execute(data)
	assert_eq(simple.security, [])
	data.location.courtyard = 1
	var trial := Heist.rehearse(Castle.project(data), data.plan)
	assert_false(trial.has("security"))
	var result := Heist.execute(data)
	assert_true(result.security.any(func(e): return e.kind == "BARK" and e.tick == 5))
	assert_true(result.security.any(func(e): return e.kind == "WITNESS" and e.tick == 16))
	assert_true(result.security.any(func(e): return e.kind == "REPORTED" and e.tick == 17))
	assert_eq(result.alarm, 2)
	assert_eq(result.digest, Heist.execute(data).digest)
	assert_ne(result.digest, simple.digest)


func test_civilian_report_can_trigger_plan_b_before_loot() -> void:
	data.location.courtyard = 1
	data.plan.backup = {"stance": "cautious", "rules": [
		{"id": 1, "step": 3, "when": "ALARM", "action": ["return", "east"]}]}
	var result := Heist.execute(data)
	assert_eq(result.code, "RETREAT")
	assert_false(result.effects.has("ledger"))


func test_later_start_changes_bark_and_guard_checks_only_reported_place() -> void:
	data.location.courtyard = 1
	var early := Heist.execute(data)
	assert_true(early.trace.contains("investigate_place"))
	assert_false(early.security.any(func(e): return e.kind == "CHASE" and e.tick <= 17))
	assert_true(early.security.any(func(e): return e.kind == "SEEN" and e.tick == 25))
	assert_eq(early.code, "RETREAT")
	assert_eq(early.tick, 26)
	data.plan.start_min += 1
	var late := Heist.execute(data)
	assert_false(late.security.any(func(e): return e.kind == "BARK" and e.tick == 5))
	assert_true(late.security.any(func(e): return e.kind == "REPORTED" and e.tick == 17))
	assert_true(late.security.any(func(e): return e.kind == "SEEN" and e.tick == 35))
	assert_false(late.security.any(func(e): return e.kind == "CONTACT"))


func test_delaying_theft_until_break_avoids_witness() -> void:
	data.location.courtyard = 1
	data.plan.start_min += 1
	data.plan.steps.insert(3, ["wait", 60])
	var result := Heist.execute(data)
	assert_eq(result.code, "RETREAT")
	assert_true(result.security.any(func(e): return e.kind == "SEEN" and e.tick == 76))
	assert_false(result.security.any(func(e): return e.kind == "WITNESS"))
	## Przy tej samej godzinie kradzieży A05 wyłącza obserwację drugiej warty.
	data.plan.steps[3][1] = 30
	data.plan.steps = [["move", "bell"], ["A05", "sleep"]] + data.plan.steps
	result = Heist.execute(data)
	assert_eq(result.code, "SUCCESS")
	assert_eq(result.tick, 136)
	assert_false(result.security.any(func(e): return e.kind == "WITNESS"))


func test_courtyard_version_is_validated_and_a21_is_not_a_card() -> void:
	var importer := Importer.new()
	data.location.courtyard = 2
	assert_false(importer.import_text(JSON.stringify(data), "test").is_empty())
	data.location.courtyard = 1
	data.plan.steps.push_front(["A21", "bait"])
	assert_false(importer.import_text(JSON.stringify(data), "test").is_empty())


func test_south_entry_is_checked_only_in_execution() -> void:
	data.location.courtyard = 1
	data.plan.entry = "south"
	var trial := Heist.rehearse(Castle.project(data), data.plan)
	assert_false(trial.has("security"))
	var result := Heist.execute(data)
	assert_true(result.security.any(func(e): return e.kind == "WITNESS" and e.tick == 0))
	assert_true(result.security.any(func(e): return e.kind == "REPORTED" and e.tick == 1))
	assert_eq(result.discoveries, ["wire"])
