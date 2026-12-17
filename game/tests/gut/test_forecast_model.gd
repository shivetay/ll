extends GutTest

const Importer = preload("res://sim/input/scenario_import.gd")
const Castle = preload("res://sim/map/castle.gd")
const Session = preload("res://sim/visit/heist_session.gd")
const Model = preload("res://sim/plan/forecast.gd")
var data: Dictionary


func before_each() -> void:
	var importer := Importer.new()
	assert_eq(importer.import_file("res://data/castles/m1.json"), [])
	data = importer.snapshot()
	data.location.patrol_version = 1


func test_samples_share_rolls_across_plans_and_never_read_private_state() -> void:
	data.plan.steps.insert(1, ["A08", "pick"])
	var snapshot := Castle.project(data).snapshot()
	var other: Dictionary = data.plan.duplicate(true)
	other.steps.push_front(["wait", 10])
	var rolls := {}
	for i in 16:
		var a := Model.sample(snapshot, data.plan, i)
		var b := Model.sample(snapshot, other, i)
		assert_eq(a.timeline[1].roll, b.timeline[2].roll)
		rolls[a.timeline[1].roll] = true
	assert_gt(rolls.size(), 1)
	var before := Model.sample(snapshot, data.plan, 0)
	data.seed = "ffffffffffffffff"
	data.location.guards[1].point = "west"
	data.location.objects[2].point = "book"
	var after := Model.sample(Castle.project(data).snapshot(), data.plan, 0)
	assert_eq_deep(before, after)
	assert_false(after.has("trace"))
	assert_false(after.has("seed"))
	assert_false(after.timeline[0].has("watch"))


func test_both_profiles_use_known_actors_and_keep_existing_execution() -> void:
	data.world.minute = 1680
	data.plan.start_min = 1680
	for yard in [false, true]:
		if yard:
			data.location.courtyard = 1
		var session := Session.new(data)
		var original := session.play(data.plan, false, 1)
		var state := Castle.project(data).snapshot()
		var result := Model.sample(state, data.plan, 0)
		assert_eq(result.security.any(func(e): return e.kind == "BARK"), yard)
		assert_eq_deep(result, Model.sample(state, data.plan, 0))
		assert_eq_deep(Session.new(data).play(data.plan, false, 1), original)
		assert_eq_deep(state, Castle.project(data).snapshot())


func test_statistics_distinguish_retreat_capture_and_incomplete_knowledge() -> void:
	var samples := []
	for i in 16:
		samples.append({"code": "SUCCESS" if i < 14 else ("CAUGHT" if i == 14 else "RETREAT"),
			"tick": 100 + i, "decisions": [{"kind": "B", "step": 2, "reason": "CARD_FAILED"}] if i == 0 else [],
			"timeline": [], "kit": {"gold": 120}})
	var summary := Model.summarize(Castle.project(data).snapshot(), data.plan, samples)
	assert_eq(summary.success, 14)
	assert_eq(summary.caught, -1)
	assert_eq(summary.backup, 1)
	assert_eq(summary.saved, 1)
	data.world.minute = 1680
	data.plan.start_min = 1680
	summary = Model.summarize(Castle.project(data).snapshot(), data.plan, samples)
	assert_eq(summary.caught, 1)
	assert_eq(summary.latest, 115)
	assert_eq(Model.interval(15, 16), [72, 99])


func test_fatigue_thresholds_on_copies() -> void:
	var state := Castle.project(data).snapshot()
	for f in [49, 50, 89, 90]:
		state.rules.fatigue = f
		var result := Model.sample(state, data.plan, 0)
		var loot: Dictionary = result.timeline[3]
		assert_eq(loot.end_s - loot.start_s, {49: 30, 50: 32, 89: 33, 90: 35}[f])
		assert_eq(state.rules.fatigue, f)


func test_observed_patrol_can_capture_a_runner_and_a_retreat_is_distinct() -> void:
	data.world.minute = 1680
	data.plan.start_min = 1687
	data.plan.backup = {"stance": "bold", "rules": []}
	data.plan.steps.push_front(["run", "bell"])
	data.plan.steps.insert(1, ["wait", 30])
	var state := Castle.project(data).snapshot()
	var caught := Model.sample(state, data.plan, 0)
	assert_eq(caught.code, "CAUGHT")
	assert_true(caught.security.any(func(e): return e.kind == "CONTACT"))
	data.plan.backup.stance = "cautious"
	var retreat := Model.sample(state, data.plan, 0)
	assert_eq(retreat.code, "RETREAT")
	assert_eq(Model.summarize(state, data.plan, [caught, retreat]).caught, 1)


func test_actual_branch_costs_and_elapsed_time_contribute_to_forecast() -> void:
	data.plan.steps.insert(1, ["A08", "pick"])
	data.plan.backup = {"stance": "cautious", "rules": [
		{"id": 1, "step": 1, "when": "CARD_FAILED", "action": ["A08", "key"]}]}
	var snapshot := Castle.project(data).snapshot()
	var reports := []
	for i in 16:
		var result := Model.sample(snapshot, data.plan, i)
		reports.append(result)
		assert_eq(result.kit.tool, 1)
		assert_eq(result.tick, 196 if result.decisions.is_empty() else 226)
	var stats := Model.summarize(snapshot, data.plan, reports)
	assert_gt(stats.saved, 0)
	assert_lt(stats.saved, 16)
	assert_eq(stats.success, 16)
	assert_eq(stats.causes[0].reason, "CARD_FAILED")
	assert_eq(stats.causes[0].step, 2)
