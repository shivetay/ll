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


func test_timeout_runs_backup_then_continues() -> void:
	data.plan.steps.push_front(["A01", "limit"])
	data.plan.backup = {"stance": "cautious", "rules": [
		{"id": 1, "step": 0, "when": "TIMEOUT", "action": ["A04", "lure"]}]}
	var result := Heist.execute(data)
	assert_eq(result.code, "SUCCESS")
	assert_eq(result.tick, 112)
	assert_eq(result.get("kit", {}).get("lure"), 0)
	assert_eq(result.get("digest"), Heist.execute(data).get("digest"))


func test_return_interrupts_wait_at_ten_minutes() -> void:
	data.plan.steps.push_front(["A01", 971])
	var result := Heist.execute(data)
	assert_eq(result.code, "RETREAT")
	assert_eq(result.get("decisions", [{}])[0].get("tick"), 600)
	assert_false(result.effects.has("ledger"))


func test_forced_return_beats_timeout_rule_and_spends_nothing() -> void:
	data.plan.steps.push_front(["A01", 970])
	data.plan.backup = {"stance": "bold", "rules": [
		{"id": 1, "step": 1, "when": "DETECTED", "action": ["A04", "lure"]}]}
	var result := Heist.execute(data, 600)
	assert_eq(result.code, "RETREAT")
	assert_eq(result.decisions.size(), 1)
	assert_eq(result.decisions[0].kind, "FORCED")
	assert_eq(result.kit.lure, 1)


func test_failed_pick_uses_force_once_or_retreats() -> void:
	data.plan.steps.insert(1, ["A08", "pick"])
	for i in 32:
		data.seed = "%016x" % i
		var failed := Heist.execute(data)
		if failed.code == "SUCCESS":
			continue
		assert_eq(failed.code, "RETREAT")
		assert_eq(failed.decisions[0].reason, "CARD_FAILED")
		assert_eq(failed.kit.tool, 1)
		data.plan.backup = {"stance": "cautious", "rules": [
			{"id": 1, "step": 1, "when": "CARD_FAILED", "action": ["A08", "force"]}]}
		var result := Heist.execute(data)
		assert_eq(result.code, "SUCCESS")
		assert_eq(result.kit.tool, 0)
		assert_eq(result.timeline[2].target, "force")
		assert_eq(result.decisions.size(), 1)
		return
	fail_test("Brak nieudanej próby")


func test_bold_finishes_goal_before_retreat_and_player_overrides_it() -> void:
	## Pierwotny zapis LL-018 bez pościgu. Kontakt w nowym M1 sprawdza test_alarm_visit.
	data.location.erase("security_version")
	data.location.objects.resize(3)
	data.location.blocked.append("plate")
	data.plan.backup = {"stance": "bold", "rules": []}
	var result := Heist.execute(data, 4)
	assert_eq(result.code, "RETREAT")
	assert_true(result.effects.has("ledger"))
	assert_eq(result.decisions[0].kind, "bold")
	data.plan.backup.rules.append({"id": 1, "step": 1, "when": "DETECTED", "action": ["return", "east"]})
	result = Heist.execute(data, 4)
	assert_eq(result.code, "RETREAT")
	assert_false(result.effects.has("ledger"))
	assert_eq(result.decisions[0].kind, "B")


func test_explicit_return_on_timeout_is_a_valid_plan() -> void:
	data.plan.steps.push_front(["A01", "limit"])
	data.plan.backup = {"stance": "bold", "rules": [
		{"id": 6, "step": 0, "when": "TIMEOUT", "action": ["return", "east"]}]}
	var view := Castle.project(data)
	var forecast := Preview.new(view).evaluate("west", 960, data.plan.steps, data.plan.backup)
	assert_eq(forecast.forecast.failure_step, 0)
	assert_eq(forecast.forecast.warning, "RETREAT")
	var trial := Heist.rehearse(view, data.plan)
	assert_eq(trial.code, "RETREAT")
	assert_eq(trial.decisions[0].tick, 30)
	assert_eq(trial.timeline.back().target, "east")


func test_retry_never_creates_a_third_tool_or_an_extra_roll() -> void:
	data.plan.steps.insert(1, ["A08", "pick"])
	data.plan.backup = {"stance": "cautious", "rules": [
		{"id": 4, "step": 1, "when": "CARD_FAILED", "action": ["retry", 3]}]}
	assert_eq(Heist.execute(data).code, "INVALID")
	for i in 64:
		data.seed = "%016x" % i
		var result := Heist.execute(data, -1, [], {"tries": 3})
		if result.code == "SUCCESS":
			continue
		assert_eq(result.code, "RETREAT")
		assert_eq(result.kit.tool, 0)
		assert_eq(result.decisions.back().reason, "RESOURCE")
		assert_eq(result.timeline.filter(func(q): return q.action == "A08").size(), 2)
		return
	fail_test("Brak dwóch kolejnych porażek")


func test_lost_resource_substitutes_without_refunding_first_cost() -> void:
	data.plan.steps = [["A04", "lure"], ["A04", "lure"]] + data.plan.steps
	data.plan.backup = {"stance": "cautious", "rules": [
		{"id": 3, "step": 1, "when": "RESOURCE", "action": ["wait", 10]}]}
	var result := Heist.execute(data)
	assert_eq(result.code, "SUCCESS")
	assert_eq(result.kit.lure, 0)
	assert_eq(result.timeline[1].action, "wait")
	assert_eq(result.tick, 92)


func test_two_rules_only_first_spends_and_no_hidden_guard_in_report() -> void:
	data.plan.steps.push_front(["A01", "limit"])
	data.plan.backup = {"stance": "cautious", "rules": [
		{"id": 6, "step": 0, "when": "TIMEOUT", "action": ["wait", 10]},
		{"id": 5, "step": 0, "when": "TIMEOUT", "action": ["A04", "lure"]}]}
	var session := preload("res://sim/visit/heist_session.gd").new(data)
	session.limits = preload("res://sim/plan/backup.gd").limits(1, 0)
	var report := session.play(data.plan, false, 1)
	assert_eq(report.code, "SUCCESS")
	assert_eq(report.decisions.size(), 1)
	assert_eq(report.decisions[0].id, 6)
	assert_eq(report.kit.lure, 1)
	assert_false(JSON.stringify(report).contains("g2"))
	data.plan.backup.rules.reverse()
	assert_eq(session.play(data.plan, false, 1), {})
