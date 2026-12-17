extends GutTest

const Importer = preload("res://sim/input/scenario_import.gd")
const Castle = preload("res://sim/map/castle.gd")
const Guards = preload("res://sim/ai/guard_visit.gd")
const Editor = preload("res://sim/plan/plan_editor.gd")
const Recon = preload("res://sim/recon/recon.gd")
const Heist = preload("res://sim/visit/heist.gd")
const Planner = preload("res://ui/plan/planner.gd")
var data: Dictionary


func before_each() -> void:
	var importer := Importer.new()
	assert_eq(importer.import_file("res://data/castles/m1.json"), [])
	data = importer.snapshot()
	data.location.patrol_version = 1
	data.world.minute = 1680


func test_same_world_time_same_sight_after_return_to_post() -> void:
	var event := {"cell": Vector2i(5, 1), "kind": "violation", "origin_id": "v", "person": "player"}
	for minute in [1742, 1744]:
		data.plan.start_min = minute
		var guards := Guards.new()
		assert_eq(guards.prepare(data), OK)
		for t in ((1744 - minute) * 60):
			guards.advance([])
		assert_eq(guards.positions.g2, Vector2i(5, 0))
		guards.advance([event])
		assert_true(guards.memory.g2.scores.has("person:player"), str(minute))


func test_timeout_stays_at_entry_until_alternative_starts() -> void:
	data.plan.start_min = 1737
	data.plan.steps[0] = ["A01", "limit"]
	data.plan.backup = {"stance": "cautious", "rules": [
		{"id": 1, "step": 0, "when": "TIMEOUT", "action": ["move", "seal"]}]}
	var view := Castle.project(data)
	var editor := Editor.new(view)
	editor.edit_copy(data.plan)
	var result := Heist.rehearse(view, data.plan)
	assert_eq(result.timeline[1].start_s, 30)
	assert_eq(result.timeline[1].end_s, 33)
	assert_eq(editor.result.trial.size(), data.plan.steps.size())
	assert_eq(editor.result.trial[0].start_s, 0)
	assert_eq(editor.result.trial[0].get("action_start_s"), 30)
	assert_eq(editor.conflicts.get(0), {"point": "seal", "tick": 33})


func test_patrol_and_player_cross_same_edge_in_opposite_directions() -> void:
	var editor := Editor.new(Castle.project(data))
	editor.choose("west", 1740)
	editor.clear_steps()
	for id in ["seal", "west", "seal", "bell"]:
		editor.insert_step(["move", id])
	assert_eq(editor.patrol_at(9), "bell")
	assert_eq(editor.patrol_at(10), "seal")
	assert_eq(editor.conflicts.get(3), {"point": "seal", "tick": 10})


func test_wire_proof_must_cover_whole_action_to_replace_expired_rumour() -> void:
	for until in [3840, 1681]:
		var book := Recon.initial(960, 3840)
		Recon.record(book, Recon.note("wire", "SOUTH", "SCOUT", "watch_1050", true, 1050, until))
		var view := Castle.project(data)
		view.notes.add_reports(book.notes)
		var p := Planner.new()
		p.setup(view)
		add_child_autofree(p)
		p.editor.choose("south", 1680)
		p.editor.insert_step(["wait", 10])
		p.editor.insert_step(["A11", "wire"])
		assert_eq(p.editor.result.errors, [])
		assert_eq(p.tools.warning(p, 1), "" if until == 3840 else tr("PLAN_STALE"))
