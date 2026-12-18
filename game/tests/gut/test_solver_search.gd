extends GutTest

const Level = preload("res://addons/ll_levels/level.gd")
const Search = preload("res://solver/search.gd")
var data: Dictionary


func before_each() -> void:
	data = Level.template()


func test_budget_is_not_a_proof_and_bad_world_is_not_a_blocked_goal() -> void:
	assert_eq(Search.solve(data, 0).code, "SEARCH_LIMIT")
	assert_eq(Search.solve(data, 1).code, "SEARCH_LIMIT")
	data.location.blocked.append("book")
	assert_eq(Search.solve(data).code, "NO_PLAN")
	data.location.points.book = [12, 0]
	assert_eq(Search.solve(data).code, "INVALID_DATA")


func test_missing_or_expiring_proof_is_not_impossibility() -> void:
	data.knowledge.facts.clear()
	assert_eq(Search.solve(data).code, "INSUFFICIENT_KNOWLEDGE")
	data = Level.template()
	data.plan.start_min += 60
	data.knowledge.facts[0].expires_min = data.plan.start_min
	assert_eq(Search.solve(data).code, "INSUFFICIENT_KNOWLEDGE")


func test_search_ignores_control_plan_and_keeps_source_unchanged() -> void:
	data.plan.steps.clear()
	data.profile.gold = 0
	data.profile.heat = 100
	data.profile.fatigue = 100
	var original := data.duplicate(true)
	var report := Search.solve(data, 300, 10, 1)
	assert_eq(report.code, "SOLVED")
	assert_eq(data, original)
	assert_eq(report.threshold.methods, 3)
	assert_eq(report.threshold.minutes, 4)
	assert_false(report.threshold.met)
	if not report.plans.is_empty():
		var best: Dictionary = report.plans[0]
		assert_eq(best.gold, 0)
		assert_eq(best.samples.size(), 32)
		assert_gte(best.hits, 23)
		assert_lte(best.tests, 3)
		assert_lte(best.plan.steps.size(), 30)
		assert_eq(best.plan.steps.back()[0], "A14")
		assert_eq(best.plan.bag.gold, 0)
		assert_eq(Search.solve(data, 300, 10, 1), report)


func test_restart_discards_previous_search_and_samples() -> void:
	var search := Search.new()
	search.start(data, 480, 1, 1)
	while search.report.code == "":
		search.advance()
	assert_eq(search.report.code, "SOLVED")
	data.location.blocked.append("book")
	search.start(data)
	assert_eq(search.report.code, "NO_PLAN")
	assert_eq(search.report.plans, [])
	assert_eq(search.report.checked, 0)
