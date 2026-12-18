extends GutTest

const Level = preload("res://addons/ll_levels/level.gd")
const Editor = preload("res://sim/plan/plan_editor.gd")
const Guards = preload("res://sim/ai/guard_visit.gd")
var data: Dictionary


func before_each() -> void:
	data = Level.template()


func test_template_and_original_m1_produce_same_outcomes() -> void:
	var original: Dictionary = Level.Reader.new().read(FileAccess.get_file_as_string(Level.SOURCE))
	original.location.patrol_version = 1
	var results := Level.simulate(data)
	assert_eq(results, Level.simulate(original))
	assert_eq(results.trial.code, "SUCCESS")
	assert_eq(results.execution.tick, 76)


func test_start_view_isolated_from_hidden_map_traps_and_second_watch() -> void:
	var before := Level.preview(data, 1, 120)
	var full := Level.preview(data, 0, 120)
	data.location.objects[2].point = "bell"
	data.location.guards[1].id = "private"
	data.design.routes[1][0].face = "W"
	data.location.grid[2] = "#.##..#"
	data.knowledge.visible_rows[2] = "#.##??#"
	var after := Level.preview(data, 1, 120)
	assert_ne(full, Level.preview(data, 0, 120))
	assert_false(after.is_empty())
	assert_eq(after.objects, before.objects)
	assert_eq(after.facts, before.facts)
	assert_false(after.has("guard"))
	assert_false(JSON.stringify(after).contains("private"))
	var hidden := after.duplicate(true)
	data.location.grid[2] = "#.##.##"
	assert_eq(Level.preview(data, 1, 120), hidden)


func test_scout_reveals_only_selected_site_and_deducts_cost_on_copy() -> void:
	data.design.sites[0].cost = 7
	var original := data.duplicate(true)
	var start := Level.preview(data, 1, 0)
	var scouted := Level.preview(data, 2, 0, 0)
	assert_eq(start.rows[0], "##?##?#")
	assert_eq(scouted.rows[0], "##.##?#")
	assert_eq(scouted.rows[2], "#.##?##")
	assert_eq(scouted.gold, 113)
	assert_eq(data, original)


func test_authored_facing_and_handover_drive_guards_and_known_plan() -> void:
	data.world.minute = 1020
	data.plan.start_min = 1020
	data.location.guards[0].shift[1] = 120
	data.location.guards[1].shift[0] = 120
	data.design.routes[0][1].face = "W"
	assert_eq(Level.validate(data), [])
	var guards := Guards.new()
	assert_eq(guards.prepare(data), OK)
	var view := Level.Castle.project(data)
	var editor := Editor.new(view)
	assert_false(JSON.stringify(view.snapshot()).contains("tower"))
	for t in 140:
		guards.advance([])
		var id: String = guards.schedule.active(t)[0]
		assert_eq(id, "g1" if t < 120 else "g2")
		var point := editor.patrol_at(t)
		if point != "":
			var xy: Array = view.points[point]
			assert_eq(guards.positions[id], Vector2i(xy[0], xy[1]))
	var frame := Level.preview(data, 0, 80)
	assert_eq(frame.guard.face, Vector2i.LEFT)
	assert_eq(frame.guard.cell, Vector2i(2,1))


func test_bad_patrol_overlap_unreachable_source_and_zone_conflict_fail() -> void:
	data.design.routes[1][1].point = "west"
	data.location.guards[0].shift[1] = 70
	data.design.sites[2].cost = 121
	data.design.zones[1].cells.append([0,1])
	data.design.event.end = data.design.event.start
	var errors := Level.validate(data)
	var codes := errors.map(func(e: Dictionary) -> String: return e.code)
	for code in ["PATROL_GAP", "SHIFT_CONFLICT", "SOURCE_UNAVAILABLE", "ZONE_COLLISION", "EVENT_WINDOW"]:
		assert_true(code in codes, str(errors))
	assert_eq(Level.preview(data, 1, 0), {})


func test_midnight_and_deadline_with_hidden_target_and_blocked_entry() -> void:
	data.design.event.start = 1125
	data.design.event.end = 1155
	assert_eq(Level.validate(data), [])
	data.contract.deadline_min = data.world.minute + 2160 - 1
	data.location.blocked.append("west")
	data.knowledge.facts[0].target = "tower"
	data.knowledge.facts[0].expires_min = data.contract.deadline_min
	var errors := Level.validate(data)
	var codes := errors.map(func(e: Dictionary) -> String: return e.code)
	for code in ["BLOCKED_ENTRY", "SCOUT_DEADLINE"]:
		assert_true(code in codes, str(errors))
	data.location.blocked.erase("west")
	data.contract.deadline_min += 1
	assert_eq(Level.validate(data)[0].code, "UNKNOWN_TARGET")
