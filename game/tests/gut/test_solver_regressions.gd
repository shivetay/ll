extends GutTest

const Search = preload("res://solver/search.gd")
const Level = Search.Level


func test_stale_start_uses_current_minute_without_changing_editor_validation() -> void:
	var data := Level.template()
	data.plan.start_min = 959
	var report := Search.solve(data, 480, 1, 1)
	assert_eq(report.code, "SOLVED")
	if not report.plans.is_empty():
		assert_eq(report.plans[0].plan.start_min, 960)
	assert_eq(data.plan.start_min, 959)
	assert_false(Level.validate(data).is_empty())
	data.contract.deadline_min = 2399
	assert_eq(Search.solve(data).code, "NO_PLAN")


func test_rest_preserves_initial_reports_and_does_not_grant_observations() -> void:
	var data := Level.template()
	data.location.courtyard = 1
	data.profile.fatigue = 100
	var original := Level.Recon.initial(data.world.minute, data.contract.deadline_min)
	var rests := []
	var scouted := false
	for option: Dictionary in Search.Prep.options(data):
		if option.rest == "":
			continue
		assert_eq(option.reports.slice(0, 2), original.notes)
		if option.route.is_empty():
			rests.append(option.rest)
			assert_eq(option.view.minute, option.start)
			assert_eq(option.data.world.minute, option.start)
			for key in ["observed", "routes", "wind_known"]:
				assert_false(option.view.rules.has(key), key)
			if option.rest == "rest":
				assert_eq(option.view.notes.status("recon_2", option.start), "expired")
		else:
			scouted = true
			assert_true(option.view.rules.has("routes"))
			assert_true(option.view.rules.has("wind_known"))
	assert_eq(rests, ["nap", "sleep", "rest"])
	assert_true(scouted)


func test_paid_scout_has_its_own_attempts_for_the_same_method() -> void:
	var data := Level.template()
	data.location.entries = ["south"]
	data.plan.entry = "south"
	data.design.sites[2].cost = 69
	var report := Search.solve(data)
	assert_eq(report.code, "SOLVED")
	assert_eq(report.plans.size(), 1)
	if not report.plans.is_empty():
		var best: Dictionary = report.plans[0]
		assert_eq(best.gold, 69)
		assert_eq(best.route[0].site, "south")
		assert_eq(best.hits, 32)
	assert_eq(data.profile.gold, 120)


func test_exhausted_courtyard_finds_a_free_plan_within_default_budget() -> void:
	var data := Level.template()
	data.location.courtyard = 1
	data.profile.fatigue = 100
	data.profile.heat = 100
	data.profile.gold = 0
	var report := Search.solve(data)
	assert_eq(report.code, "SOLVED")
	assert_lte(report.expanded, 480)
	assert_gt(report.checked, 0)
	assert_lte(report.checked, 14)
	for item: Dictionary in report.plans:
		assert_eq(item.gold, 0)
		assert_eq(item.plan.bag.gold, 0)
		assert_gte(item.hits, 23)
		assert_eq(item.samples.size(), 32)
