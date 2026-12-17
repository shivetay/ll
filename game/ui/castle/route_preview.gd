extends Node2D

const Actor = preload("actor.gd")
const Motion = preload("motion.gd")
const Layers = preload("stone_layers.gd")
const SPEED := 6.0
const CLIPS := {"A01": 0, "A02": 0, "A08": 3, "A13": 8, "A14": 10, "use": 3, "take": 8, "exit": 10, "wait": 0}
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
var _playhead := 0.0


func setup(report: Dictionary, move_seconds: int) -> void:
	_move = move_seconds
	_track = report.track
	_steps = report.timeline.duplicate()
	if report.has("unfinished"):
		_steps.append(report.unfinished)
	_tick = report.tick
	_interrupted = report.code in ["NO_ROUTE", "DETECTED", "WINDOW_CLOSED", "TIMEOUT", "SHIFT_END", "CARD_FAILED"]
	clock.position = Vector2(240, 399)
	clock.size = Vector2(800, 64)
	clock.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	clock.add_theme_font_size_override("font_size", 32)
	add_child(clock)
	add_child(actor)
	seek(0)


func _process(delta: float) -> void:
	seek(_playhead + delta * SPEED)


func seek(seconds: float) -> void:
	## Po ostatnim tiku biegnie tylko animacja reakcji, bez zmiany zegara i pozycji.
	_playhead = maxf(0, seconds)
	_time = minf(_playhead, _tick)
	var reaction := (_playhead - _time) / SPEED
	var reacting := _interrupted and reaction * Motion.FPS[11] < Motion.COUNT[11] - 1
	set_process(_time < _tick or reacting)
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
		for row: Dictionary in _steps:
			if row.has("dest") and row.start_s < arrival and arrival <= row.end_s:
				start = maxi(row.start_s, _track[index][0])
				break
		if _time >= start:
			var next := _point(index + 1)
			_direction = _facing(next - actor.position)
			var progress := (_time - start) / (arrival - start)
			actor.position = actor.position.lerp(next, progress)
			actor.pose(1, _direction, progress * 2)
	for step: Dictionary in _steps:
		if step.action in ["move", "run", "A03"] and step.start_s <= _time and _time < step.end_s:
			clock.text = tr("PLAN_" + step.action) + "  ·  " + clock.text
		if _time >= step.start_s and (_time < step.end_s or _time == step.end_s and step.action == "exit") and CLIPS.has(step.action):
			actor.pose(CLIPS[step.action], _direction, (_time - step.start_s) / SPEED,
				(step.end_s - step.start_s) / SPEED)
	if _interrupted and _time == _tick:
		actor.pose(11, _direction, reaction)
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
