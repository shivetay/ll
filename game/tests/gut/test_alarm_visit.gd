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


func test_unknown_wire_only_appears_in_execution() -> void:
	data.plan.entry = "south"
	var trial := Heist.rehearse(Castle.project(data), data.plan)
	assert_eq(trial.get("security", []), [])
	var result := Heist.execute(data)
	assert_eq(result.get("discoveries", []), ["wire"])
	assert_true(result.get("security", []).any(func(e): return e.kind == "WIRE" and e.volume == 900))
	assert_eq(result.digest, Heist.execute(data).digest)


func test_plate_is_reachable_through_locked_passage() -> void:
	data.knowledge.visible_rows[2] = "#.##.##"
	var view := Castle.project(data)
	assert_true(view.points.has("passage"))
	data.plan.steps.insert(1, ["move", "passage"])
	data.plan.steps.insert(2, ["move", "seal"])
	assert_eq(Heist.execute(data).code, "INVALID")
	data.plan.steps.insert(1, ["A08", "key"])
	assert_eq(Heist.rehearse(view, data.plan).code, "SUCCESS")
	assert_eq(Heist.execute(data).get("discoveries", []), ["tile"])


func test_run_in_torchlight_can_be_seen() -> void:
	data.plan.steps.push_front(["run", "bell"])
	var result := Heist.execute(data)
	assert_eq(result.code, "RETREAT")
	assert_true(result.get("security", []).any(func(e): return e.kind == "SEEN"))


func test_darkness_and_cover_require_real_objects() -> void:
	data.plan.steps = [["move", "bell"], ["A10", "torch"], ["move", "west"], ["run", "bell"]] + data.plan.steps
	var result := Heist.execute(data)
	assert_eq(result.code, "SUCCESS")
	assert_true(result.effects.dark)
	assert_false(result.security.any(func(e): return e.kind == "SEEN"))
	data.location.objects = data.location.objects.filter(func(o): return o.kind not in ["light", "cover"])
	assert_eq(Heist.execute(data).code, "INVALID")
	assert_false(Preview.new(Castle.project(data)).available("west").has(["A02", "30s"]))


func test_wrong_key_is_private_and_force_can_replace_it() -> void:
	data.plan.steps.insert(1, ["A08", "key"])
	data.location.objects.back().id = "lock_2"
	assert_eq(Heist.rehearse(Castle.project(data), data.plan).code, "SUCCESS")
	var result := Heist.execute(data)
	assert_eq(result.code, "RETREAT")
	assert_eq(result.decisions.front().reason, "KEY")
	data.plan.backup = {"stance": "cautious", "rules": [
		{"id": 1, "step": 1, "when": "KEY", "action": ["A08", "force"]}]}
	result = Heist.execute(data)
	assert_eq(result.code, "SUCCESS")
	assert_eq(result.kit.tool, 1)
	assert_eq(result.alarm, 1)


func test_chase_and_contact_interrupt_bold_loot_once() -> void:
	data.plan.backup = {"stance": "bold", "rules": []}
	var escape := Heist.execute(data, 4)
	assert_eq(escape.code, "RETREAT")
	assert_eq(escape.tick, 46)
	assert_true(escape.effects.has("ledger"))
	assert_false(escape.security.any(func(e): return e.kind == "CONTACT"))
	data.plan.steps.insert(3, ["wait", 10])
	var result := Heist.execute(data, 4)
	assert_eq(result.code, "CAUGHT")
	assert_eq(result.tick, 49)
	assert_eq(result.unfinished.action, "A13")
	assert_false(result.effects.has("ledger"))
	assert_eq(result.security.filter(func(e): return e.kind == "CONTACT").size(), 1)
	assert_true(result.security.any(func(e): return e.kind == "REPORTED" and e.tick == 9))
	assert_eq(result.digest, Heist.execute(data, 4).digest)


func test_gate_closes_exactly_on_exit_and_plan_b_uses_rope() -> void:
	data.knowledge.visible_rows[2] = "#.##.##"
	data.plan.steps = [["move", "seal"], ["A08", "key"], ["move", "passage"], ["move", "seal"],
		["wait", 105]] + data.plan.steps.slice(1)
	data.plan.backup = {"stance": "cautious", "rules": [
		{"id": 7, "step": data.plan.steps.size() - 1, "when": "GATE_CLOSED", "action": ["A14", "vertical"]}]}
	var result := Heist.execute(data)
	assert_eq(result.code, "SUCCESS")
	assert_eq(result.kit.rope, 0)
	assert_eq(result.decisions.size(), 1)
	if not result.decisions.is_empty():
		assert_eq(result.decisions.front().tick, 215)
	assert_eq(result.tick, 335)
	data.plan.backup.rules.clear()
	result = Heist.execute(data)
	assert_eq(result.code, "CAUGHT")
	assert_eq(result.tick, 1980)
	assert_eq(result.alarm, 3)
	assert_true(result.security.any(func(e): return e.kind == "OVERTIME" and e.tick == 1800))
	data.plan.steps[4][1] = 104
	result = Heist.execute(data)
	assert_eq(result.tick, 214)
	assert_eq(result.kit.rope, 1)


func test_alarm_from_plate_selects_return_at_arrival() -> void:
	data.knowledge.visible_rows[2] = "#.##.##"
	data.plan.steps.insert(1, ["A08", "key"])
	data.plan.steps.insert(2, ["move", "passage"])
	data.plan.steps.insert(3, ["move", "seal"])
	data.plan.backup = {"stance": "cautious", "rules": [
		{"id": 1, "step": 2, "when": "ALARM", "action": ["return", "east"]}]}
	var result := Heist.execute(data)
	assert_eq(result.code, "RETREAT")
	assert_false(result.effects.has("ledger"))
	assert_eq(result.decisions.front().tick, 35)
	assert_eq(result.decisions.front().reason, "ALARM")


func test_corridor_bypass_crosses_same_wire_as_walking_but_rope_avoids_it() -> void:
	data.plan.entry = "south"
	var walk := Heist.execute(data)
	data.plan.steps[0] = ["A12", "bypass"]
	var corridor := Heist.execute(data)
	assert_eq(corridor.timeline[0].cells, walk.timeline[0].cells)
	assert_eq(corridor.discoveries, ["wire"])
	assert_eq_deep(corridor.security, walk.security)
	data.plan.steps[0] = ["A09", "rope"]
	var climb := Heist.execute(data)
	assert_eq(climb.code, "SUCCESS")
	assert_eq(climb.discoveries, [])
	assert_eq(climb.alarm, 0)
