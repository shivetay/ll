extends GutTest

const Importer = preload("res://sim/input/scenario_import.gd")
const Session = preload("res://sim/visit/heist_session.gd")
var data: Dictionary


func before_each() -> void:
	var importer := Importer.new()
	assert_eq(importer.import_file("res://data/castles/m0.json"), [])
	data = importer.snapshot()


func test_track_stops_at_detection_even_mid_step() -> void:
	var session := Session.new(data, 20)
	var report := session.play(data.plan, false, 1)
	assert_eq(report.get("track", []), [[0, 0, 1], [10, 1, 1], [20, 2, 1]])
	assert_eq(report.timeline, [])
	if report.has("track"):
		report.track[0][1] = 100
		assert_eq(session.replay().track[0], [0, 0, 1])
	assert_eq(session.replay().attempt, 1)


func test_execution_uses_recorded_path_and_hides_unknown_detour() -> void:
	data.location.grid[0] = "##....#"
	data.location.points["barrier"] = [4, 1]
	data.location.blocked = ["plate", "barrier"]
	data.knowledge.visible_rows[0] = "##????#"
	var hidden := Session.new(data).play(data.plan, false, 1)
	assert_eq(hidden.code, "NO_ROUTE")
	assert_eq(hidden.get("track", []), [[0, 0, 1], [10, 1, 1], [20, 2, 1], [30, 3, 1]])
	data.knowledge.visible_rows[0] = "##?...#"
	var session := Session.new(data)
	var dry := session.play(data.plan, true, 1)
	var real := session.play(data.plan, false, 2)
	assert_eq(dry.get("track", []).slice(4, 6), [[50, 4, 1], [60, 5, 1]])
	assert_eq(real.get("track", []).slice(4, 8), [[50, 3, 0], [60, 4, 0], [70, 5, 0], [80, 5, 1]])
	assert_false(real.has("trace"))
	assert_false(JSON.stringify(real).contains("barrier"))


func test_unknown_frame_stops_projection_and_guard_is_ignored() -> void:
	var frames := [[0, 1, [[0, "player", 0, {"cell": [0, 0]}]], false],
		[1, 1, [[0, "g2", 0, {"cell": [2, 0]}]], false],
		[2, 1, [[0, "player", 0, {"cell": [1, 0]}]], false],
		[3, 1, [[0, "player", 0, {"cell": [2, 0]}]], false]]
	assert_eq(Session._player_track(JSON.stringify(frames), [".?."]), [[0, 0, 0]])


func test_route_uses_board_coordinates_and_replay_does_not_charge() -> void:
	var session := Session.new(data)
	var screen := preload("res://ui/plan/planner.gd").new()
	var importer := Importer.new()
	assert_eq(importer.import_file("res://data/castles/m0.json"), [])
	screen.setup(importer.knowledge_view())
	add_child_autofree(screen)
	var report := session.play(data.plan, false, 1)
	screen.show_report(report, session.copy_plan())
	screen._refresh()
	screen.board.get_node("Route").pressed.emit()
	await get_tree().process_frame
	var route := screen.board.get_node("Playback")
	route.set_process(false)
	for point: Array in report.track:
		route.seek(point[0])
		assert_eq(route.actor.position, screen.board.center([point[1], point[2]]))
	route.seek(39)
	assert_eq(route.actor.position, screen.board.center([3, 1]))
	screen.board.get_node("Replay").pressed.emit()
	await get_tree().process_frame
	assert_true(screen.board.has_node("Playback"))
	screen._back()
	assert_true(screen.board.has_node("EditCopy"))
	assert_eq_deep(session.replay(), report)


func test_execute_and_clear_in_same_frame_preserve_report_plan() -> void:
	var session := Session.new(data)
	var screen := preload("res://ui/plan/planner.gd").new()
	var importer := Importer.new()
	assert_eq(importer.import_file("res://data/castles/m0.json"), [])
	screen.setup(importer.knowledge_view())
	add_child_autofree(screen)
	screen.visit_requested.connect(func(draft: Dictionary, dry: bool, id: int) -> void:
		screen.show_report(session.play(draft, dry, id), session.copy_plan()))
	var expected := screen.board.trial.duplicate(true)
	screen.board.get_node("Execute").pressed.emit()
	screen.board.get_node("Clear").pressed.emit()
	await get_tree().process_frame
	assert_eq_deep(screen.editor.result.trial, expected)
	screen.editor.clear_steps()
	screen.board.get_node("Route").pressed.emit()
	await get_tree().process_frame
	assert_eq_deep(screen.board.trial, expected)
	assert_eq(session.replay().attempt, 1)
