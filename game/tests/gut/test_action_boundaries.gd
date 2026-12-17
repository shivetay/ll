extends GutTest

const Importer = preload("res://sim/input/scenario_import.gd")
const Castle = preload("res://sim/map/castle.gd")
const Preview = preload("res://sim/plan/plan_preview.gd")
const Editor = preload("res://sim/plan/plan_editor.gd")
const Heist = preload("res://sim/visit/heist.gd")
var data: Dictionary


func before_each() -> void:
	var importer := Importer.new()
	assert_eq(importer.import_file("res://data/castles/m1.json"), [])
	data = importer.snapshot()


func test_timeout_stops_forecast_before_unreachable_steps() -> void:
	var editor := Editor.new(Castle.project(data))
	editor.insert_step(["A01", "limit"])
	assert_eq(editor.result.forecast.warning, "TIMEOUT")
	assert_eq(editor.result.forecast.end_s, 30)
	assert_eq(editor.result.trial.size(), 1)
	assert_eq(editor.result.forecast.get("failure_step"), 1)
	editor.selected = -1
	editor.insert_step(["wait", 30])
	assert_eq(editor.result.forecast.warning, "")
	assert_eq(editor.result.forecast.end_s, 136)


func test_moved_objects_reject_stale_plan_and_auto_route_follows_them() -> void:
	for i in [0, 1]:
		var moved := data.duplicate(true)
		moved.location.objects[i].point = "west"
		var importer := Importer.new()
		assert_false(importer.import_text(JSON.stringify(moved), "moved").is_empty())
		assert_ne(Heist.execute(moved).code, "SUCCESS")
		var editor := Editor.new(Castle.project(moved))
		assert_eq(editor.result.errors, [])
		moved.plan.steps = editor.steps
		assert_eq(Heist.execute(moved).code, "SUCCESS")


func test_bribe_cannot_transfer_to_a_different_watch() -> void:
	data.seed = "0000000000000000"
	data.plan.steps = [["move", "bell"], ["A06", "offer"]] + data.plan.steps
	var r := Heist.execute(data, 80)
	assert_eq(r.code, "RETREAT")
	assert_eq(r.decisions[0].reason, "SHIFT_END")
	assert_eq(r.kit.gold, 120)
	assert_false(r.get("effects", {}).has("offer"))
	var view := Castle.project(data)
	var forecast := Preview.new(view).evaluate("west", 960, data.plan.steps)
	assert_eq(forecast.get("forecast", {}).get("warning"), "SHIFT_END")
	data.plan.steps.push_front(["wait", 60])
	var accepted := Heist.execute(data)
	assert_eq(accepted.code, "SUCCESS")
	assert_eq(accepted.kit.gold, 100)
	assert_eq(accepted.effects.get("offer"), {"guard": "g2", "until": 1800})


func test_run_and_lure_have_independent_signals() -> void:
	## Śmiała postawa kontynuuje drugi krok po wykryciu biegu w świetle.
	data.plan.backup = {"stance": "bold", "rules": []}
	data.plan.steps = [["run", "bell"], ["A04", "lure"]] + data.plan.steps
	var r := Heist.execute(data)
	var ids := []
	for frame: Array in JSON.parse_string(r.trace):
		if frame[1] != 4:
			continue
		for change: Array in frame[2]:
			for fact: Dictionary in change[3].observations:
				if fact.kind == "noise":
					ids.append(fact.origin_id)
	assert_eq(ids.size(), 2)
	if ids.size() == 2:
		assert_ne(ids[0], ids[1])
	assert_eq(Heist.execute(data).digest, r.digest)


func test_blocked_climb_stops_before_rope_or_stamp() -> void:
	data.plan.entry = "south"
	data.plan.steps[0] = ["A09", "rope"]
	data.location.blocked.append("seal")
	var view := Castle.project(data)
	assert_eq(Heist.rehearse(view, data.plan).code, "SUCCESS")
	var result := Heist.execute(data)
	assert_eq(result.code, "NO_ROUTE")
	assert_eq(result.tick, 0)
	assert_eq(result.kit.rope, 1)
	assert_eq(result.timeline, [])
	assert_false(result.effects.has("stamp"))


func test_offer_belongs_to_one_guard_only_and_is_rechecked_at_completion() -> void:
	var state := preload("res://sim/plan/actions.gd").new(Castle.project(data), "bell", 960)
	state.shifts = {"first": [0, 100], "second": [100, 1800]}
	var offer := state.quote(["A06", "offer"])
	state.begin(offer)
	assert_eq(state.finish(offer), "")
	assert_true(state.neutralized(99))
	assert_false(state.neutralized(100))
	state.tick = 100
	var next := state.quote(["A06", "offer"])
	state.begin(next)
	state.shifts = {"replacement": [100, 1800]}
	assert_eq(state.finish(next), "SHIFT_END")
	assert_false(state.neutralized(160))
	assert_eq(state.kit.gold, 80)


func test_missing_climb_endpoint_is_not_a_valid_connection() -> void:
	var view := Castle.project(data)
	view.points.erase("seal")
	var state := preload("res://sim/plan/actions.gd").new(view, "south", 960)
	var climb := state.quote(["A09", "rope"])
	assert_eq(climb.error, "NO_ROUTE")
	state.begin(climb)
	assert_eq(state.kit.rope, 1)
