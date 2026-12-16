extends Node2D

const Actor = preload("actor.gd")
const Layers = preload("stone_layers.gd")
const SPEED := 6.0
const CLIPS := {"use": 3, "take": 8, "exit": 10, "wait": 0}
const LINE := Color("87d8c6")
var actor := Actor.new()
var clock := Label.new()
var _track: Array
var _steps: Array
var _tick: int
var _move: int
var _time := 0.0
var _interrupted := false
var _direction := 3


func setup(report: Dictionary, move_seconds: int) -> void:
	_move = move_seconds
	_track = report.track
	_steps = report.timeline
	_tick = report.tick
	_interrupted = report.code in ["NO_ROUTE", "DETECTED", "WINDOW_CLOSED"]
	clock.position = Vector2(500, 399)
	clock.size = Vector2(280, 64)
	clock.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	clock.add_theme_font_size_override("font_size", 32)
	add_child(clock)
	add_child(actor)
	seek(0)


func _process(delta: float) -> void:
	if _time < _tick:
		seek(_time + delta * SPEED)


func seek(seconds: float) -> void:
	_time = clampf(seconds, 0, _tick)
	clock.text = "%d / %d s" % [floori(_time), _tick]
	var index := 0
	_direction = 3
	for i in range(1, _track.size()):
		if _track[i][0] > _time:
			break
		index = i
		_direction = _facing(_point(i) - _point(i - 1))
	actor.position = _point(index)
	actor.visible = _time >= _track[0][0]
	actor.pose(0, _direction, _time / SPEED)
	if index + 1 < _track.size():
		var arrival: int = _track[index + 1][0]
		var start: int = arrival - _move
		if _time >= start:
			var next := _point(index + 1)
			_direction = _facing(next - actor.position)
			var progress := (_time - start) / (arrival - start)
			actor.position = actor.position.lerp(next, progress)
			actor.pose(1, _direction, progress * 2)
	for step: Dictionary in _steps:
		if _time >= step.start_s and (_time < step.end_s or _time == step.end_s and step.action == "exit") and CLIPS.has(step.action):
			actor.pose(CLIPS[step.action], _direction, (_time - step.start_s) / SPEED,
				(step.end_s - step.start_s) / SPEED)
	if _interrupted and _time >= _tick - 2:
		actor.pose(11, _direction, (_time - _tick + 2) / 6.0)
	queue_redraw()


func _point(i: int) -> Vector2:
	return Layers.center([_track[i][1], _track[i][2]])


static func _facing(delta: Vector2) -> int:
	if delta.x != 0:
		return 3 if delta.x > 0 else 1
	return 0 if delta.y > 0 else 2


func _draw() -> void:
	if not actor.visible:
		return
	var last := _point(0)
	for i in range(1, _track.size()):
		if _track[i][0] > _time:
			break
		draw_line(last, _point(i), LINE, 4)
		last = _point(i)
	if last != actor.position:
		draw_line(last, actor.position, LINE, 4)
	draw_circle(actor.position, 6, LINE)
