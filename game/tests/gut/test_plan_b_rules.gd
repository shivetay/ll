extends GutTest

const Backup = preload("res://sim/plan/backup.gd")
const Editor = preload("res://sim/plan/plan_editor.gd")
const Importer = preload("res://sim/input/scenario_import.gd")
const STEPS := [["A08", "pick"]]


func _config() -> Dictionary:
	return {"stance": "cautious", "rules": [
		{"id": 8, "step": 0, "when": "CARD_FAILED", "action": ["A08", "force"]},
		{"id": 2, "step": 0, "when": "DETECTED", "action": ["return", "east"]}]}


func test_priority_once_and_slot_loss() -> void:
	var rules := _config()
	assert_true(Backup.valid(rules, STEPS))
	assert_false(Backup.allowed(rules, {"slots": 1}))
	assert_true(Backup.allowed(rules, {"slots": 2}))
	var control := Backup.new()
	assert_eq(control.first(rules, 0, ["DETECTED", "CARD_FAILED"]).id, 8)
	assert_eq(control.first(rules, 0, ["CARD_FAILED"]), {})
	assert_eq(control.first(rules, 0, ["DETECTED"]).id, 2)


func test_reject_cycles_duplicate_ids_and_retry_without_bonus() -> void:
	var rules := _config()
	for action in [["goto", 0], ["retry", 4], ["retry", 0], ["A08", "pick"], ["A15", "test"]]:
		rules.rules[0].action = action
		assert_false(Backup.valid(rules, STEPS))
	rules.rules[0].action = ["retry", 3]
	assert_true(Backup.valid(rules, STEPS))
	assert_false(Backup.allowed(rules, {"slots": 2}))
	assert_true(Backup.allowed(rules, {"slots": 2, "tries": 3}))
	rules.rules[1].id = 8
	assert_false(Backup.valid(rules, STEPS))


func test_s06_one_reaction_until_three_calm_seconds() -> void:
	var control := Backup.new()
	for score in [399, 0]:
		assert_false(control.episode(score))
	assert_true(control.episode(400))
	for score in [400, 249, 249, 500, 249, 249, 249]:
		assert_false(control.episode(score))
	assert_true(control.episode(400))


func test_rule_follows_edits_and_survives_lost_slot() -> void:
	var loader := Importer.new()
	assert_eq(loader.import_file("res://data/castles/m1.json"), [])
	var editor := Editor.new(loader.knowledge_view())
	editor.configure(_config())
	assert_eq(editor.result.errors.front().code, "B_INVALID")
	editor.insert_step(["wait", 5])
	assert_eq(editor.backup.rules[0].step, 1)
	editor.shift(1)
	assert_eq(editor.backup.rules[0].step, 0)
	editor.selected = 0
	editor.remove_step()
	assert_eq(editor.backup.rules, [])
	editor.undo()
	assert_eq_deep(editor.backup, _config())


func test_cunning_and_intelligence_share_one_cap() -> void:
	assert_eq(Backup.limits(0, 0).slots, 1)
	assert_eq(Backup.limits(1, 0).slots, 2)
	assert_eq(Backup.limits(0, 1).slots, 2)
	assert_eq(Backup.limits(1, 1).slots, 3)
	assert_eq(Backup.limits(2, 3, 5), {"slots": 4, "tries": 3})
