extends RefCounted

const Castle = preload("res://sim/map/castle.gd")
const Graph = preload("res://sim/map/route_graph.gd")
const Preview = preload("res://sim/plan/plan_preview.gd")
const View = preload("res://sim/recon/knowledge_view.gd")
const Clock = preload("res://sim/time/visit_clock.gd")
const Solo = preload("res://sim/time/solo_time.gd")
const Guards = preload("res://sim/ai/guard_visit.gd")

const Actions = preload("res://sim/plan/actions.gd")
var _cards: Actions
var _seed := "0000000000000000"
var _noise := 0
var _noise_origin := ""
var _blocked := "NO_ROUTE"
var _clock := Clock.new()
var _guards: Guards
var _graph: Graph
var _view: View
var _position: String
var _cell: Vector2i
var _current := {}
var _timeline := []
var _stamped := false
var _taken := false
var _violation_tick := -1


## Próba nie przyjmuje danych wykonania ani stanu straży.
static func rehearse(view: View, draft: Dictionary) -> Dictionary:
	var run := new()
	run._view = view
	run._graph = view.graph()
	return run._resolve(draft)


## Wejście to kopia zwalidowanego scenariusza z podmienionym szkicem.
static func execute(data: Dictionary, violation_tick := -1, reports: Array = []) -> Dictionary:
	var run := new()
	run._view = Castle.project(data)
	run._view.notes.add_reports(reports)
	run._seed = data.seed
	## Bohater wybiera tylko znane pola. Świat może je dodatkowo zablokować.
	run._graph = run._view.graph()
	run._graph.blocked = Castle.execution(data).blocked
	run._guards = Guards.new()
	## Jawne zdarzenie wyłącznie w kontrolnym scenariuszu straży.
	run._violation_tick = violation_tick
	if run._guards.prepare(data) != OK:
		return {"code": "INVALID"}
	var result := run._resolve(data.plan)
	if result.has("trace"):
		var solo := Solo.new(data.plan.start_min, data.profile.fatigue, data.profile.gold)
		var activity: int = result.get("active", result.tick)
		if not solo.visit(1, activity, 0):
			return {"code": "INVALID"}
		result["return_min"] = solo.minute
		result["fatigue"] = solo.fatigue
	return result


func _begin(step: Array) -> bool:
	if _cards != null:
		_current = _cards.quote(step)
		if _current.error != "":
			if _current.error == "SHIFT_END":
				_blocked = "SHIFT_END"
			_current = {}
			return false
		_cards.begin(_current, _seed, "preview" if _guards == null else "execution")
		_noise = _current.noise
		_noise_origin = "card_%d_%d" % [_timeline.size() + 1, _current.attempt]
		return true
	var verb: String = step[0]
	var cost: int = _view.rules.get(verb, 0)
	var cells := []
	if verb == "move":
		var path := _graph.route(_position, step[1])
		if path.code != "OK":
			return false
		cells = path.cells
		cost = path.seconds
	elif verb == "wait":
		cost = step[1]
	_current = {"action": verb, "target": step[1], "start_s": _clock.tick,
		"end_s": _clock.tick + cost, "cells": cells}
	return true


func _move() -> Array:
	if _cards != null and not _current.is_empty() and not _current.cells.is_empty():
		var changes := []
		var span: int = _current.end_s - _current.start_s
		var edges: int = _current.cells.size() - 1
		var elapsed_s: int = _clock.tick - _current.start_s
		var first: int = (elapsed_s - 1) * edges / span
		var last: int = elapsed_s * edges / span
		if _current.action == "A09" and _current.get("roll", -1) >= _current.chance:
			return []
		for i in range(first + 1, last + 1):
			var cell: Array = _current.cells[i]
			_cell = Vector2i(cell[0], cell[1])
			changes.append([0, "player", i, {"cell": cell}])
		return changes
	if _current.is_empty() or _current.action != "move":
		return []
	var elapsed: int = _clock.tick - _current.start_s
	if elapsed % _view.rules.move != 0:
		return []
	@warning_ignore("integer_division")
	var point: Array = _current.cells[elapsed / _view.rules.move]
	_cell = Vector2i(point[0], point[1])
	return [[0, "player", 0, {"cell": point}]]


func _complete() -> String:
	_timeline.append(_current)
	if _cards != null:
		var result := _cards.finish(_current)
		_position = _cards.position
		_current["outcome"] = result
		_current = {}
		return result
	match _current.action:
		"move":
			_position = _current.target
		"use":
			_stamped = true
		"take":
			_taken = true
		"exit":
			return "SUCCESS" if _taken and _stamped else "MISSING_STAMP"
	_current = {}
	return ""


func _finish(phase: int, code: String, changes: Array) -> Dictionary:
	changes.append([10, "player", 0, {"result": code}])
	if not _clock.record(phase, changes, true):
		return {"code": "INVALID"}
	var result := {"code": code, "tick": _clock.tick, "timeline": _timeline,
		"trace": _clock.trace_json(), "digest": _clock.digest()}
	if _cards != null:
		result["kit"] = _cards.kit.duplicate()
		result["effects"] = _cards.effects.duplicate()
		result["active"] = _cards.active
		if not _current.is_empty() and _current.physical:
			result.active += _clock.tick - _current.start_s
	## Zachowaj czas gestu bez dopisywania ukończenia ani ujawniania celu.
	if code in ["DETECTED", "WINDOW_CLOSED"] and not _current.is_empty() \
			and (_cards != null or _current.action in ["use", "take", "exit"]):
		result["unfinished"] = {"action": _current.action, "start_s": _current.start_s,
			"end_s": _current.end_s}
	return result


func _resolve(draft: Dictionary) -> Dictionary:
	var preview := Preview.new(_view)
	var check := preview.validate_execution(draft.entry, draft.start_min, draft.steps)
	if not check.errors.is_empty():
		return {"code": "INVALID"}
	if _view.rules.has("cards"):
		_cards = Actions.new(_view, draft.entry, draft.start_min)
		_cards.graph = _graph
		if _guards != null:
			_cards.shifts = _guards.schedule.shifts
	var opening: int = _view.window[0]
	while _clock.tick < _view.window[1]:
		var moves := []
		if _clock.tick == opening:
			_position = draft.entry
			_cell = _graph.points[_position]
			moves.append([0, "player", 0, {"entry": _position, "cell": [_cell.x, _cell.y],
				"start_min": draft.start_min}])
		elif _clock.tick > opening:
			moves = _move()
		if not _clock.record(1, moves):
			break
		var done := []
		if not _current.is_empty() and _clock.tick == _current.end_s:
			done.append([0, "player", 0, {"completed": _current.action}])
			var code := _complete()
			if _cards != null:
				done.append([1, "player", 0, {"effects": _cards.effects.duplicate(), "outcome": code,
					"noise": _timeline.back().noise}])
			if not code.is_empty():
				return _finish(2, code, done)
		if not _clock.record(2, done):
			break
		var events := []
		if _clock.tick >= opening and _clock.tick == _violation_tick:
			events.append({"origin_id": "witnessed_violation", "kind": "violation",
				"cell": _cell, "person": "player"})
		if _noise > 0:
			events.append({"origin_id": _noise_origin, "kind": "noise",
				"cell": _cell, "volume": _noise})
			_noise = 0
		if _cards != null and _cards.effects.get("conflict", false):
			events.append({"origin_id": "sneak_%d" % _timeline.size(), "kind": "conflict",
				"cell": _cell, "person": "player"})
			_cards.effects.erase("conflict")
		if _cards != null and (_cards.neutralized(_clock.tick) or _cards.effects.has("hidden")):
			events.clear()
		var world := {3: [], 4: []} if _guards == null else _guards.advance(events)
		if not _clock.record(3, world[3]) or not _clock.record(4, world[4]):
			break
		for change: Array in world[4]:
			if change[3].state == "Alert":
				var cause: Dictionary = change[3].observations[0]
				var failure := _finish(5, "DETECTED", [[0, "player", 0, cause]])
				failure["cause"] = cause.duplicate(true)
				return failure
		if not _clock.record(5, []):
			break
		var starts := []
		while _current.is_empty() and _clock.tick >= opening:
			if not _begin(draft.steps[_timeline.size()]):
				return _finish(6, _blocked, starts)
			var event := {"step": _timeline.size() + 1, "action": _current.action, "target": _current.target}
			if _cards != null:
				event.merge({"version": 1, "cost": _current.amount, "resource": _current.resource,
					"noise": _current.noise, "chance": _current.chance, "parts": _current.parts,
					"attempt": _current.attempt, "roll": _current.get("roll", -1), "skip": _current.skip})
			starts.append([0, "player", starts.size(), event])
			if _current.end_s == _clock.tick:
				_complete()
		if not _clock.record(6, starts) or not _clock.record(7, []):
			break
	if _clock.tick == _view.window[1]:
		return _finish(1, "WINDOW_CLOSED", [])
	return {"code": "INVALID"}
