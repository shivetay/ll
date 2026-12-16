extends GutTest

const Importer = preload("res://sim/input/scenario_import.gd")
const Preview = preload("res://sim/plan/plan_preview.gd")

var importer: Importer
var data: Dictionary


func before_each() -> void:
	importer = Importer.new()
	assert_eq(importer.import_file("res://data/castles/m0.json"), [])
	data = importer.snapshot()


func test_trial_and_warning_are_based_on_known_steps() -> void:
	var preview := Preview.new(importer.knowledge_view())
	var plan_b: Array = data.plan.steps
	var b := preview.evaluate("south", 960, plan_b)
	assert_eq(b.errors, [])
	assert_eq(b.forecast.warning, "")
	assert_true(b.forecast.fog)
	assert_eq(b.forecast.end_s, 90)
	assert_eq(b.forecast.return_min, 2400)
	assert_eq_deep(b.trial[0].cells, [[1, 2], [1, 1], [2, 1], [3, 1]])
	assert_eq(b.trial[1].start_s, 30)
	assert_eq(b.trial[1].end_s, 40)
	plan_b.remove_at(1)
	var a := preview.evaluate("west", 960, plan_b)
	assert_eq(a.forecast.warning, "MISSING_STAMP")
	assert_eq(a.forecast.end_s, 80)
	assert_eq(importer.snapshot().plan.steps.size(), 6)


func test_expiry_during_wait_and_action() -> void:
	data.knowledge.facts[0].expires_min = 961
	assert_eq(importer.import_text(JSON.stringify(data), "expiry.json"), [])
	var preview := Preview.new(importer.knowledge_view())
	var steps: Array = data.plan.steps
	steps.push_front(["wait", 20])
	var exact := preview.evaluate("west", 960, steps)
	assert_eq_deep(exact.forecast.facts[0].uses, [{"step": 3, "current": true, "confirmed": true}])
	steps[0][1] = 21
	var late := preview.evaluate("west", 960, steps)
	assert_eq_deep(late.forecast.facts[0].uses, [{"step": 3, "current": false, "confirmed": false}])
	assert_eq(late.forecast.facts[0].at_start, "confirmed")
	steps[0][1] = 30
	var expired := preview.evaluate("west", 960, steps)
	assert_false(expired.forecast.facts[0].uses[0].current)


func test_rumour_never_becomes_confirmed_in_preview() -> void:
	var preview := Preview.new(importer.knowledge_view())
	data.plan.steps.push_front(["move", "bell"])
	var result := preview.evaluate("west", 960, data.plan.steps)
	assert_eq(result.forecast.facts[1].at_start, "rumour")
	assert_eq_deep(result.forecast.facts[1].uses, [{"step": 1, "current": true, "confirmed": false}])


func test_available_actions_and_errors_hide_unknown_targets() -> void:
	var preview := Preview.new(importer.knowledge_view())
	assert_has(preview.available("seal"), ["use", "desk"])
	assert_has(preview.available("book"), ["take", "ledger"])
	assert_does_not_have(preview.available("book", true), ["take", "ledger"])
	assert_does_not_have(preview.available("east"), ["exit", "east"])
	assert_has(preview.available("east", true), ["exit", "east"])
	assert_eq(preview.available("plate"), [])
	var unknown := preview.evaluate("west", 960, [["move", "missing"]])
	assert_eq(unknown.errors[0].code, "TARGET_UNAVAILABLE")
	for id in ["plate", "tower", "loft", "g2"]:
		assert_eq_deep(preview.evaluate("west", 960, [["move", id]]), unknown)
	assert_eq(preview.evaluate("west", 960, [["wait", 0]]).errors[0].code, "RANGE_SECONDS")


func test_bell_on_route_uses_arrival_time_even_without_explicit_stop() -> void:
	data.knowledge.facts[1].expires_min = 961
	assert_eq(importer.import_text(JSON.stringify(data), "bell.json"), [])
	var preview := Preview.new(importer.knowledge_view())
	for delay in [40, 41]:
		var steps: Array = data.plan.steps.duplicate(true)
		steps.push_front(["wait", delay])
		var direct := preview.evaluate("west", 960, steps)
		steps.insert(1, ["move", "bell"])
		var split := preview.evaluate("west", 960, steps)
		assert_eq(direct.forecast.end_s, split.forecast.end_s)
		var uses: Array = direct.forecast.facts[1].uses
		assert_eq_deep(uses, [{"step": 2, "current": delay == 40, "confirmed": false}])
		assert_eq_deep(uses, split.forecast.facts[1].uses)


func test_move_to_current_cell_is_unavailable_even_under_another_name() -> void:
	var view := importer.knowledge_view()
	view.points.bell = view.points.west.duplicate()
	var preview := Preview.new(view)
	for id in ["west", "bell"]:
		assert_does_not_have(preview.available("west"), ["move", id])
		var steps: Array = data.plan.steps.duplicate(true)
		steps.push_front(["move", id])
		var result := preview.evaluate("west", 960, steps)
		assert_eq_deep(result.errors, [{"path": "/plan/steps/0/1",
			"code": "ALREADY_AT_TARGET", "expected": "different cell"}])
