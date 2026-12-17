extends GutTest

const Importer = preload("res://sim/input/scenario_import.gd")
const Castle = preload("res://sim/map/castle.gd")
const Heist = preload("res://sim/visit/heist.gd")
const Model = preload("res://sim/plan/forecast.gd")
var data: Dictionary


func before_each() -> void:
	var importer := Importer.new()
	assert_eq(importer.import_file("res://data/castles/m1.json"), [])
	data = importer.snapshot()
	data.location.patrol_version = 1


func _forecast_stats() -> Dictionary:
	var snapshot := Castle.project(data).snapshot()
	var reports := []
	for i in 16:
		reports.append(Model.sample(snapshot, data.plan, i))
	return Model.summarize(snapshot, data.plan, reports)


func test_other_sneak_target_keeps_shared_rolls() -> void:
	var snapshot := Castle.project(data).snapshot()
	var a: Dictionary = data.plan.duplicate(true)
	var b: Dictionary = data.plan.duplicate(true)
	var suffix: Array = [["move", "west"], ["A03", "seal"]] + data.plan.steps.slice(1)
	a.steps = [["move", "south"], ["move", "bell"]] + suffix
	b.steps = [["A03", "south"]] + suffix
	for i in 16:
		var first: Dictionary = Model.sample(snapshot, a, i).timeline[3]
		var second: Dictionary = Model.sample(snapshot, b, i).timeline[2]
		assert_eq(first.start_s, second.start_s)
		assert_eq(first.roll, second.roll)


func test_recovered_timeout_does_not_hide_failed_pick() -> void:
	data.plan.steps.push_front(["A01", "limit"])
	data.plan.steps.insert(2, ["A08", "pick"])
	data.plan.backup = {"stance": "cautious", "rules": [
		{"id": 1, "step": 0, "when": "TIMEOUT", "action": ["A01", "shift"]}]}
	var stats := _forecast_stats()
	assert_eq(stats.backup, 16)
	assert_eq(stats.saved, 10)
	assert_eq_deep(stats.causes[0], {"category": "F_FAILURE", "reason": "CARD_FAILED", "step": 3, "count": 6})
	assert_true(stats.causes.has({"category": "B", "reason": "TIMEOUT", "step": 1, "count": 16}))


func test_success_keeps_courtyard_warnings_once_per_sample() -> void:
	data.world.minute = 1680
	data.plan.start_min = 1680
	data.location.courtyard = 1
	var stats := _forecast_stats()
	assert_eq(stats.success, 16)
	var warnings := {}
	for cause: Dictionary in stats.causes:
		assert_eq(cause.category, "F_WARNING")
		warnings[cause.reason] = cause.count
	assert_eq_deep(warnings, {"ALARM": 16, "BARK": 16, "WITNESS": 16})


func test_timeout_forecast_includes_return_to_exit() -> void:
	data.plan.steps.push_front(["A01", "limit"])
	var result := Model.sample(Castle.project(data).snapshot(), data.plan, 0)
	var actual := Heist.execute(data)
	assert_eq(actual.code, "RETREAT")
	assert_eq(actual.tick, 35)
	assert_eq(result.code, actual.code)
	assert_eq(result.tick, actual.tick)
