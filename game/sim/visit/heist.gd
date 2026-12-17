extends RefCounted

const Castle = preload("res://sim/map/castle.gd")
const Graph = preload("res://sim/map/route_graph.gd")
const Preview = preload("res://sim/plan/plan_preview.gd")
const View = preload("res://sim/recon/knowledge_view.gd")
const Clock = preload("res://sim/time/visit_clock.gd")
const Solo = preload("res://sim/time/solo_time.gd")
const Guards = preload("res://sim/ai/guard_visit.gd")

const Actions = preload("res://sim/plan/actions.gd")
const Backup = preload("res://sim/plan/backup.gd")
var _config: Dictionary
var _control := Backup.new()
var _index := 0
var _branch := false
var _pending := []
var _interrupted := {}
var _pause := false
var _resting := false
var _reflex := []
var _calm := 0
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
static func execute(data: Dictionary, violation_tick := -1, reports: Array = [], limits: Dictionary = {}) -> Dictionary:
	var run := new()
	run._view = Castle.project(data)
	run._view.notes.add_reports(reports)
	run._view.rules.merge(limits)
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
			_blocked = "RESOURCE" if _current.error.begins_with("NEED_") else _current.error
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
		var first := Actions.edge_at(_current, _clock.tick - 1)
		var last := Actions.edge_at(_current, _clock.tick)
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
		result["decisions"] = _control.decisions
		if not _interrupted.is_empty():
			result["unfinished"] = _interrupted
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


## Indeks głównego kroku jest niezależny od liczby wykonanych kart.
func _interrupt() -> void:
	if not _current.is_empty():
		_interrupted = {"action": _current.action, "start_s": _current.start_s, "end_s": _clock.tick}
		if _current.physical:
			_cards.active += _clock.tick - _current.start_s
		_cards.effects.erase("hidden")
		_current = {}
	_resting = false
	_pause = false
	_reflex.clear()
	_cards.tick = _clock.tick
	_cards.locate(_cell)


func _retreat(reason: String, kind := "RETREAT") -> String:
	_interrupt()
	_control.returning = true
	_control.record(_clock.tick, _index, kind, reason)
	_pending.clear()
	if _cards.position == _view.exit_id:
		return "RETREAT"
	_pending.append(["move", _view.exit_id])
	return ""


func _react(reasons: Array, steps: Array, sneak_failed := false) -> String:
	if _control.returning:
		return ""
	if _clock.tick >= _view.window[1] - Backup.RETURN_MARGIN:
		return _retreat("B_TIME", "FORCED")
	if _control.bold_goal != "" and _cards.effects.has(_control.bold_goal):
		return _retreat("DETECTED", "bold")
	if reasons.is_empty() and not sneak_failed:
		return ""
	if not _branch:
		## Porażka A03 uruchamia regułę, ale sama nie przerywa wizyty.
		var triggers := reasons + ["CARD_FAILED"] if sneak_failed else reasons
		var rule := _control.first(_config, _index, triggers)
		if not rule.is_empty():
			_interrupt()
			_control.record(_clock.tick, _index, "B", rule["when"], rule.id)
			if rule.action == Backup.EXIT:
				return _retreat(rule["when"])
			_branch = true
			if rule.action[0] == "retry":
				for i in range(1, rule.action[1]):
					_pending.append(steps[_index])
			else:
				_pending.append(rule.action)
			return ""
	if reasons.is_empty():
		return ""
	var reason: String = reasons[0]
	if _branch and reason == "CARD_FAILED" and not _pending.is_empty():
		return ""
	if reason == "DETECTED" and _config.stance == "bold" and not _cards.effects.has("ledger"):
		_control.bold_goal = "ledger"
		_control.record(_clock.tick, _index, "bold", reason)
		return ""
	if reason == "SUSPICION":
		_control.record(_clock.tick, _index, _config.stance, reason)
		if _config.stance == "cautious":
			if not _current.is_empty() and _current.action in ["move", "run", "A03", "A12"]:
				_interrupt()
			_pause = true
		return ""
	## Próba bez przypisanej reguły zachowuje diagnostykę A01 z LL-017.
	if reason == "TIMEOUT" and _guards == null and not _branch:
		return reason
	return _retreat(reason, _config.stance if reason == "DETECTED" else "RETREAT")


func _next_card(steps: Array) -> String:
	if _control.returning:
		return "" if _begin(_pending.pop_front()) else "NO_ROUTE"
	if _pause and _calm >= 3:
		_pause = false
	if _pause:
		_pause = false
		var cover := _graph.route(_cards.position, "west")
		if cover.code == "OK" and cover.cells.size() <= 4:
			if _cards.position != "west":
				_reflex.append(["move", "west"])
			_reflex.append(["A02", "30s"])
			if _cards.position != "west":
				_reflex.append(["move", _cards.position])
		else:
			_reflex.append(["wait", 15])
	if not _reflex.is_empty():
		_resting = true
		if not _begin(_reflex.pop_front()):
			return _retreat("NO_ROUTE")
		if _current.action == "A02":
			_current.end_s = _clock.tick + 15
			_cards.effects.hidden = _current.end_s
		return ""
	if _index >= steps.size():
		return _retreat("NO_ROUTE")
	var step: Array = steps[_index] if _pending.is_empty() else _pending.pop_front()
	if _begin(step):
		return ""
	if _branch:
		return _retreat(_blocked, "B_BLOCKED")
	return _react([_blocked], steps)


func _card_done() -> void:
	if _resting:
		_resting = false
	else:
		_index += 1
		_branch = false
		_pending.clear()


func _resolve(draft: Dictionary) -> Dictionary:
	var preview := Preview.new(_view)
	var check := preview.validate_execution(draft.entry, draft.start_min, draft.steps, draft.get("backup", Backup.DEFAULT))
	if not check.errors.is_empty():
		return {"code": "INVALID"}
	if _view.rules.has("cards"):
		_config = draft.get("backup", Backup.DEFAULT)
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
		if _resting and _calm >= 3 and _current.action in ["wait", "A02"]:
			_current.end_s = _clock.tick
		var done := []
		var reasons := []
		var completed := false
		var before := _control.decisions.size()
		if not _current.is_empty() and _clock.tick == _current.end_s:
			done.append([0, "player", 0, {"completed": _current.action}])
			var code := _complete()
			if _cards != null:
				done.append([1, "player", 0, {"effects": _cards.effects.duplicate(), "outcome": code,
					"noise": _timeline.back().noise}])
				if _control.returning:
					code = "RETREAT"
				completed = code == ""
				if code in ["CARD_FAILED", "TIMEOUT", "SHIFT_END"]:
					reasons.append(code)
					code = ""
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
		var sneak_failed: bool = _cards != null and _cards.effects.get("conflict", false)
		if sneak_failed:
			events.append({"origin_id": "sneak_%d" % _timeline.size(), "kind": "conflict",
				"cell": _cell, "person": "player"})
			_cards.effects.erase("conflict")
		if _cards != null and (_cards.neutralized(_clock.tick) or _cards.effects.has("hidden")):
			events.clear()
		var world := {3: [], 4: []} if _guards == null else _guards.advance(events)
		if not _clock.record(3, world[3]) or not _clock.record(4, world[4]):
			break
		var score := 0
		for change: Array in world[4]:
			if change[3].state == "Alert":
				if _cards != null:
					reasons.append("DETECTED")
					continue
				var cause: Dictionary = change[3].observations[0]
				var failure := _finish(5, "DETECTED", [[0, "player", 0, cause]])
				failure["cause"] = cause.duplicate(true)
				return failure
		if _cards != null and _guards != null:
			for id: String in _guards.schedule.active(_clock.tick):
				score = maxi(score, _guards.memory[id].scores.get("person:player", 0))
			_calm = _calm + 1 if score < 250 else 0
			if _control.episode(score) and "DETECTED" not in reasons:
				reasons.append("SUSPICION")
		if not _clock.record(5, []):
			break
		var starts := []
		if _cards != null:
			## Reakcje w tiku dojścia należą jeszcze do kończącego się kroku.
			var was_branch := _branch
			var terminal := _react(reasons, draft.steps, sneak_failed)
			if completed and not _control.returning and (was_branch or not _branch):
				_card_done()
			if terminal != "":
				_log_decisions(starts, before)
				return _finish(6, terminal, starts)
		while _current.is_empty() and _clock.tick >= opening:
			if _cards != null:
				var stop := _next_card(draft.steps)
				if stop != "":
					_log_decisions(starts, before)
					return _finish(6, stop, starts)
				if _current.is_empty():
					continue
			elif not _begin(draft.steps[_timeline.size()]):
				return _finish(6, _blocked, starts)
			var event := {"step": _timeline.size() + 1, "action": _current.action, "target": _current.target}
			if _cards != null:
				event.merge({"version": 1, "cost": _current.amount, "resource": _current.resource,
					"noise": _current.noise, "chance": _current.chance, "parts": _current.parts,
					"attempt": _current.attempt, "roll": _current.get("roll", -1), "skip": _current.skip})
			starts.append([0, "player", starts.size(), event])
			if _current.end_s == _clock.tick:
				_complete()
				if _cards != null:
					_card_done()
		_log_decisions(starts, before)
		if not _clock.record(6, starts) or not _clock.record(7, []):
			break
	if _clock.tick == _view.window[1]:
		return _finish(1, "WINDOW_CLOSED", [])
	return {"code": "INVALID"}


func _log_decisions(starts: Array, before: int) -> void:
	for i in range(before, _control.decisions.size()):
		starts.append([-1, "player", i, _control.decisions[i]])
