extends GutTest

const Importer = preload("res://sim/input/scenario_import.gd")
const Session = preload("res://sim/visit/heist_session.gd")
const Route = preload("res://ui/castle/route_preview.gd")
const Motion = preload("res://ui/castle/motion.gd")
var data: Dictionary


func before_each() -> void:
	var importer := Importer.new()
	assert_eq(importer.import_file("res://data/castles/m0.json"), [])
	data = importer.snapshot()


func test_detection_starts_on_tick_and_freezes_at_last_position() -> void:
	var report := Session.new(data, 20).play(data.plan, false, 1)
	var route := Route.new()
	add_child_autofree(route)
	route.setup(report, 10)
	route.seek(19.9)
	assert_true(route.actor.frame in range(Motion.frame(1, 3, 0), Motion.frame(1, 3, 7) + 1))
	route.seek(20)
	assert_eq(route.actor.frame, Motion.frame(11, 3, 0))
	var stop := route.actor.position
	route._process(0.18)
	assert_eq(route.actor.frame, Motion.frame(11, 3, 1))
	route._process(0.2)
	assert_eq(route.actor.frame, Motion.frame(11, 3, 2))
	assert_eq(route.actor.position, stop)
	assert_eq(route.clock.text, "20 / 20 s")
	route.seek(20)
	assert_eq(route.actor.frame, Motion.frame(11, 3, 0))


func test_interrupted_gestures_match_success_until_detection_without_completion() -> void:
	var normal := Route.new()
	add_child_autofree(normal)
	normal.setup(Session.new(data).play(data.plan, false, 1), 10)
	for tick in [35, 65, 85]:
		var report := Session.new(data, tick).play(data.plan, false, 1)
		assert_eq(report.code, "DETECTED")
		var route := Route.new()
		add_child_autofree(route)
		route.setup(report, 10)
		for second in range(tick - 5, tick):
			normal.seek(second)
			route.seek(second)
			assert_eq(route.actor.frame, normal.actor.frame, str(second))
		assert_eq(report.timeline.back().action, "move")
		assert_eq(report.timeline.back().end_s, tick - 5)
