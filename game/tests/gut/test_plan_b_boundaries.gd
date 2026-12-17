extends GutTest

const Importer = preload("res://sim/input/scenario_import.gd")
const Castle = preload("res://sim/map/castle.gd")
const Preview = preload("res://sim/plan/plan_preview.gd")
const Heist = preload("res://sim/visit/heist.gd")
var data: Dictionary


func before_each() -> void:
	var importer := Importer.new()
	assert_eq(importer.import_file("res://data/castles/m1.json"), [])
	data = importer.snapshot()


func _rule(trigger: String, action := ["return", "east"]) -> void:
	data.plan.backup = {"stance": "bold", "rules": [
		{"id": 1, "step": 0, "when": trigger, "action": action}]}


func _preview() -> Dictionary:
	return Preview.new(Castle.project(data)).evaluate("west", 960, data.plan.steps, data.plan.get("backup",
		{"stance": "cautious", "rules": []}))


func test_detection_belongs_to_arriving_step_until_its_last_tick() -> void:
	_rule("DETECTED")
	for tick in [2, 3]:
		var result := Heist.execute(data, tick)
		assert_eq(result.decisions.front().kind, "B")
		assert_eq(result.decisions.front().step, 1)
		assert_false(result.effects.has("ledger"))
	assert_eq(Heist.execute(data, 4).decisions.front().step, 2)


func test_failed_sneak_can_trigger_backup_without_undoing_move() -> void:
	data.seed = "0000000000000000"
	data.plan.steps[0] = ["A03", "seal"]
	assert_eq(Heist.execute(data).code, "SUCCESS")
	_rule("CARD_FAILED")
	var result := Heist.execute(data)
	assert_gte(result.timeline[0].roll, result.timeline[0].chance)
	assert_eq(result.code, "RETREAT")
	assert_eq(result.timeline[1].cells.slice(0, 1), [[3, 1]])
	assert_eq(result.decisions.size(), 2)
	assert_eq(result.digest, Heist.execute(data).digest)


func test_forced_return_stops_before_loot() -> void:
	data.plan.steps.push_front(["A01", 971])
	var plan := _preview()
	assert_eq(plan.forecast.end_s, 605)
	assert_eq(plan.forecast.remaining.slot, 4)
	assert_eq(plan.trial.size(), 2)
	assert_eq(plan.trial.front().end_s, 600)
	assert_eq(plan.trial.back().action, "move")
	assert_eq(plan.forecast.end_s, Heist.execute(data).tick)


func test_explicit_return_includes_route_after_timeout() -> void:
	data.plan.steps.push_front(["A01", "limit"])
	_rule("TIMEOUT")
	var plan := _preview()
	assert_eq(plan.forecast.end_s, 35)
	assert_eq(plan.trial.back().target, "east")
	assert_eq(plan.forecast.end_s, Heist.execute(data).tick)


func test_forced_return_from_partial_move_uses_last_reached_cell() -> void:
	data.plan.steps = [["A01", 969], ["wait", 59]] + data.plan.steps
	var plan := _preview()
	var result := Heist.execute(data)
	assert_eq(plan.forecast.end_s, 605)
	assert_eq(plan.forecast.end_s, result.tick)
	assert_eq(plan.trial[-2].cells, [[0, 1], [1, 1]])
	assert_eq(plan.trial.back().cells, result.timeline.back().cells)
	assert_eq(plan.trial.back().start_s, 600)
	assert_eq(plan.forecast.remaining, result.kit)


func test_exit_at_cutoff_wins_and_interrupted_loot_keeps_cost_only() -> void:
	var steps: Array = data.plan.steps
	data.plan.steps = [["A01", 968], ["wait", 44]] + steps
	var plan := _preview()
	assert_eq(plan.forecast.warning, "")
	assert_eq(plan.forecast.end_s, 600)
	assert_eq(Heist.execute(data).code, "SUCCESS")
	data.plan.steps = [["A01", 969], ["wait", 30]] + steps
	plan = _preview()
	var result := Heist.execute(data)
	assert_eq(plan.forecast.warning, "B_FORCED")
	assert_eq(plan.forecast.remaining.slot, 3)
	assert_eq(plan.forecast.remaining.mass, 0)
	assert_eq(plan.forecast.remaining, result.kit)
	assert_eq(plan.forecast.end_s, result.tick)


func test_failed_sneak_backup_continues_at_next_step_once() -> void:
	data.seed = "0000000000000000"
	data.plan.steps[0] = ["A03", "seal"]
	_rule("CARD_FAILED", ["A04", "lure"])
	var result := Heist.execute(data)
	assert_eq(result.code, "SUCCESS")
	assert_eq(result.decisions.size(), 1)
	assert_eq(result.timeline[1].action, "A04")
	assert_eq(result.timeline[2].action, "use")
	assert_eq(result.kit.lure, 0)


func test_short_shift_return_starts_at_bell_without_charge() -> void:
	data.plan.steps = [["move", "bell"], ["A06", "offer"]] + data.plan.steps
	_rule("SHIFT_END")
	data.plan.backup.rules[0].step = 1
	var plan := _preview()
	assert_eq(plan.trial.back().start_s, 2)
	assert_eq(plan.forecast.end_s, 6)
	assert_eq(plan.forecast.end_s, Heist.execute(data).tick)
	assert_eq(plan.forecast.remaining.gold, 120)


func test_forced_return_during_backup_keeps_one_timeline_slot() -> void:
	data.plan.steps.push_front(["A01", "limit"])
	_rule("TIMEOUT", ["A01", 971])
	var plan := _preview()
	assert_eq(plan.forecast.warning, "B_FORCED")
	assert_eq(plan.trial.size(), 2)
	assert_eq(plan.trial[0].start_s, 0)
	assert_eq(plan.trial[0].end_s, 600)
	assert_eq(plan.forecast.end_s, Heist.execute(data).tick)
