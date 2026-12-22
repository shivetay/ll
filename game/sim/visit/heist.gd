@tool
extends RefCounted

const Bag = preload("res://sim/plan/loadout.gd")
const Castle = preload("res://sim/map/castle.gd")
const Graph = preload("res://sim/map/route_graph.gd")
const Preview = preload("res://sim/plan/plan_preview.gd")
const View = preload("res://sim/recon/knowledge_view.gd")
const Clock = preload("res://sim/time/visit_clock.gd")
const Solo = preload("res://sim/time/solo_time.gd")
const Guards = preload("res://sim/ai/guard_visit.gd")

const Actions = preload("res://sim/plan/actions.gd")
const Backup = preload("res://sim/plan/backup.gd")
const Security = preload("res://sim/ai/visit_security.gd")
const Courtyard = preload("res://sim/ai/courtyard.gd")
const Scribe = preload("res://sim/ai/civilian.gd")
const YardData = preload("res://data/courtyard.gd")
var _model_shift := -1
var _scribe: Scribe
var _conversation := false
var _yard: Courtyard
var _security: Security
var _logged := 0
var _waiting_exit := false
var _config: Dictionary
var _control := Backup.new()
var _index := 0
var _branch := false
var _pending := []
var _interruptions := []
var _pause := false
var _resting := false
var _reflex := []
var _calm := 0
var _cards: Actions
var _model := false
var _diagnose_timeout := false
var _track := []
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
	run._project_scribe(draft.start_min,0)
	return run._resolve(draft)


## Ocena M1 korzysta tylko z projekcji. Nawet przy pełnym zwiadzie nie zna seeda wizyty.
static func model(view: View, draft: Dictionary, sample_seed: String, diagnose_timeout := false, sample_index := 0) -> Dictionary:
	var run := new()
	run._model = true
	run._diagnose_timeout = diagnose_timeout
	run._clock.capture = false
	run._view = view
	run._seed = sample_seed
	run._graph = view.graph()
	run._guards = Guards.new()
	run._guards.prepare_model(view, draft.start_min)
	run._guards.storm = view.rules.get("storm",false)
	var location := {"grid": view.rows, "points": view.points, "objects": []}
	if view.objects.has("light"):
		location.objects.append({"kind": "light", "point": view.objects.light})
	for fact: Dictionary in view.notes.entries(draft.start_min):
		if fact.status == "confirmed" and fact.get("topic") == "wire" and fact.value == "SOUTH":
			location.objects.append({"kind": "trap", "id": "wire", "point": "south"})
			break
	run._security = Security.new()
	run._security.setup(location)
	if view.rules.has("courtyard") and view.rules.has("wind_known"):
		run._yard = Courtyard.new(location, draft.start_min)
	run._project_scribe(draft.start_min,sample_index)
	return run._resolve(draft)


func _project_scribe(start: int, index: int) -> void:
	if _view.rules.get("k4") != "signature":
		return
	if _view.notes.status("leon",start) == "confirmed":
		var location := {"grid":_view.rows,"points":_view.points,"objects":[]}
		_scribe = _yard.people.leon if _yard != null else Scribe.new(YardData.PEOPLE[1],location)
	else:
		## Dziewięć godzinnych wariantów w oknie 06–15. Krok 4 daje tę samą kolejność dla A i B.
		_model_shift = 360 + (index * 4 % 9) * 60


## Wejście to kopia zwalidowanego scenariusza z podmienionym szkicem.
static func execute(data: Dictionary, violation_tick := -1, reports: Array = [], limits: Dictionary = {},
		allow_observations := true) -> Dictionary:
	var run := new()
	run._view = Castle.project(data, allow_observations)
	run._view.notes.add_reports(reports)
	run._view.rules.merge(limits)
	if not Bag.equip(run._view, data.plan):
		return {"code": "INVALID"}
	run._seed = data.seed
	## Bohater wybiera tylko znane pola. Świat może je dodatkowo zablokować.
	run._graph = run._view.graph()
	run._graph.blocked = Castle.execution(data).blocked
	run._guards = Guards.new()
	## Jawne zdarzenie wyłącznie w kontrolnym scenariuszu straży.
	run._violation_tick = violation_tick
	run._guards.storm = run._view.rules.get("storm",false)
	if run._guards.prepare(data) != OK:
		return {"code": "INVALID"}
	if run._view.rules.has("security"):
		run._security = Security.new()
		run._security.setup(data.location)
		if data.location.get("courtyard") == 1:
			run._yard = Courtyard.new(data.location, data.plan.start_min)
	if data.get("k4",{}).get("k4") == "signature":
		run._scribe = run._yard.people.leon if run._yard != null else Scribe.new(YardData.PEOPLE[1],data.location)
	var result := run._resolve(data.plan)
	if result.has("trace"):
		var solo := Solo.new(data.world.minute if data.has("k4") else data.plan.start_min, data.profile.fatigue, data.profile.gold)
		var activity: int = result.get("active", result.tick)
		var load_ratio := 0
		if result.get("kit", {}).has("peak"):
			load_ratio = Bag.load_q(result.kit.peak, result.kit.capacity)
		if not solo.visit(1, activity, load_ratio):
			return {"code": "INVALID"}
		result["return_min"] = solo.minute
		result["fatigue"] = solo.fatigue
	return result


func _begin(step: Array) -> bool:
	if _cards != null:
		if _security != null and step[0] == "A14" and _security.closed(step[1]):
			_blocked = "GATE_CLOSED"
			return false
		_current = _cards.quote(step)
		if _current.error != "":
			_blocked = "RESOURCE" if _current.error.begins_with("NEED_") else _current.error
			_current = {}
			return false
		## Powiązanie z zamiarem nie zależy od liczby reakcji i ponowień.
		_current["plan_index"] = _index
		_current["origin"] = "RETURN" if _control.returning else ("REFLEX" if _resting else ("B" if _branch else "PLAN"))
		_cards.begin(_current, _seed, "preview" if _model or _guards == null else "execution")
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
		if _scribe != null and _current.action == "use" and _conversation:
			_scribe.service.clear()
		if _cards.stage == "signature" and _current.action == "use" and not _conversation:
			_current["outcome"] = "SHIFT_END"
			_current = {}
			_cards.tick = _clock.tick
			return "SHIFT_END"
		var result := _cards.finish(_current)
		if _security != null and not _current.skip:
			if _current.action == "A08":
				_security.log_event(_clock.tick, "DOOR" if result == "" else ("BROKEN" if _cards.kit.tool == 0 else "PICK_FAIL"), _current.noise)
				if result != "":
					_noise = _current.noise
			elif result == "" and _current.action in ["A10", "A11", "A02"]:
				_security.log_event(_clock.tick, {"A10": "DARK", "A11": "DISARMED", "A02": "COVER"}[_current.action])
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
	_record_security(changes)
	changes.append([10, "player", 0, {"result": code}])
	if not _clock.record(phase, changes, true):
		return {"code": "INVALID"}
	var result := {"code": code, "tick": _clock.tick, "timeline": _timeline,
		"trace": _clock.trace_json(), "digest": _clock.digest()}
	if _model:
		result["track"] = _track
		result["step"] = _index + 1
	if _security != null:
		result["security"] = _security.events
		result["discoveries"] = _security.discoveries
		result["alarm"] = _security.level
	if _cards != null:
		result["decisions"] = _control.decisions
		result["kit"] = _cards.kit.duplicate()
		Bag.settle(result)
		result["effects"] = _cards.effects.duplicate()
		result["active"] = _cards.active
		if not _current.is_empty() and _current.physical:
			result.active += _clock.tick - _current.start_s
	## Zachowaj czas gestu bez dopisywania ukończenia ani ujawniania celu.
	if code in ["DETECTED", "WINDOW_CLOSED", "CAUGHT"] and not _current.is_empty() \
			and (_cards != null or _current.action in ["use", "take", "exit"]):
		_record_interruption(_current.end_s)
	if not _interruptions.is_empty():
		result["unfinished"] = _interruptions.back()
		result["interruptions"] = _interruptions
	return result


func _record_interruption(gesture_end := -1) -> void:
	_interruptions.append({"action": _current.action, "start_s": _current.start_s,
		"end_s": _clock.tick if gesture_end < 0 else gesture_end, "plan_index": _current.get("plan_index", _index),
		"origin": _current.get("origin", "PLAN")})


## Indeks głównego kroku jest niezależny od liczby wykonanych kart.
func _interrupt() -> void:
	if not _current.is_empty():
		_record_interruption()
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
	if _security != null and _security.gates:
		_waiting_exit = true
		return ""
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
	if reason == "ALARM":
		return ""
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
	if reason == "TIMEOUT" and (_guards == null or _diagnose_timeout) and not _branch:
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


## Ruch, kontakt i zamknięcie wyjścia poprzedzają skutek kończonej karty.
func _security_tick(previous: Vector2i, moves: Array, signals: Array) -> String:
	var tick := _clock.tick
	var end: int = _view.window[1]
	var disabled := _cards.neutralized(tick)
	_security.advance(tick, end, _guards, disabled)
	_security.inspect_door(tick,_view.rules.get("vigilance",0),_cards.effects.has("door"),disabled)
	var path := [previous]
	for move: Array in moves:
		var pair: Array = move[3].cell
		path.append(Vector2i(pair[0], pair[1]))
	var hidden := _cards.effects.has("hidden")
	var was_disabled := _cards.neutralized(tick - 1)
	for id: String in _guards.schedule.watches:
		_guards.busy[id] = was_disabled or _security.occupied(id)
	if _yard != null:
		for id: String in _guards.positions:
			_guards.inspect_place(id, was_disabled or _security.occupied(id), moves)
	var caught := _security.pursue(tick, _guards, path, hidden, was_disabled, moves)
	var method := ""
	if not _current.is_empty():
		if _current.action == "A14":
			method = _current.target
		elif _current.dest == _view.exit_id and not _current.cells.is_empty() and _control.returning:
			method = "gate"
	var boundary := _security.boundary(tick, end, caught, method)
	if boundary != "":
		return boundary
	if _current.is_empty() or path.size() < 2 or tick == 0:
		return ""
	for i in range(1, path.size()):
		var cell: Vector2i = path[i]
		var prior: Vector2i = path[i - 1]
		if _current.action == "run" and _security.lit(cell, _cards.effects.has("dark")):
			signals.append({"origin_id": "run_%d_%d" % [tick, i], "kind": "violation",
				"cell": cell, "person": "player"})
		## A09 korzysta z pionu. A12 omija pion zwykłym korytarzem.
		if _current.action == "A09":
			continue
		if prior == _security.traps.get("wire", Vector2i(-1, -1)) and not _cards.effects.has("safe"):
			_trap("wire", prior, _cards.wire, signals)
		if cell == _security.traps.get("tile", Vector2i(-1, -1)):
			_trap("tile", cell, false, signals)
	return ""


func _trap(id: String, cell: Vector2i, known: bool, signals: Array) -> void:
	var volume := _security.trigger(_clock.tick, id, known)
	if volume:
		signals.append({"origin_id": "trap_" + id, "kind": "noise", "cell": cell, "volume": volume})


func _record_security(changes: Array) -> void:
	if _security == null:
		return
	while _logged < _security.events.size():
		if _model:
			_security.events[_logged]["step"] = _index + 1
		changes.append([5, "alarm", _logged, _security.events[_logged]])
		_logged += 1


func _resolve(draft: Dictionary) -> Dictionary:
	var preview := Preview.new(_view)
	var check := preview.validate_execution(draft.entry, draft.start_min, draft.steps, draft.get("backup", Backup.DEFAULT))
	if not check.errors.is_empty():
		return {"code": "INVALID"}
	if _view.rules.has("cards"):
		_config = draft.get("backup", Backup.DEFAULT)
		_cards = Actions.new(_view, draft.entry, draft.start_min)
		_cards.attempts_by_target = _model
		_cards.graph = _graph
		if _guards != null and not _guards.schedule.shifts.is_empty():
			_cards.shifts = _guards.schedule.shifts
		if _security != null:
			_cards.kit.lock = _security.lock_version
	var opening: int = _view.window[0]
	var end: int = _view.window[1]
	var limit: int = end if _security == null else end + Security.Rules.GRACE + 1
	var closing := limit
	if _view.rules.has("k4"):
		var local: int = (draft.start_min + 300) % 1440
		closing = mini((900-local)*60,(_view.minute+1440-draft.start_min)*60+1)
	while _clock.tick < limit:
		## Plan B i reakcje straży mogą wydłużyć poprawny plan poza okno lokacji.
		if _clock.tick >= closing:
			return _finish(1,"CAUGHT",[])
		var moves := []
		var events := []
		var previous := _cell
		var reasons := []
		var old_level := _security.level if _security != null else 0
		if _clock.tick == opening:
			_position = draft.entry
			_cell = _graph.points[_position]
			moves.append([0, "player", 0, {"entry": _position, "cell": [_cell.x, _cell.y],
				"start_min": draft.start_min}])
		elif _clock.tick > opening:
			moves = _move()
		if _model:
			for change: Array in moves:
				var pos: Array = change[3].cell
				_track.append([_clock.tick, pos[0], pos[1]])
		if _security != null:
			var boundary := _security_tick(previous if _clock.tick > opening else _cell, moves, events)
			if boundary == "CAUGHT":
				return _finish(1, boundary, moves)
			if boundary == "GATE_CLOSED":
				_interrupt()
				if _control.returning:
					_waiting_exit = true
				else:
					reasons.append(boundary)
			_record_security(moves)
		if not _clock.record(1, moves):
			break
		if _resting and _calm >= 3 and _current.action in ["wait", "A02"]:
			_current.end_s = _clock.tick
		## A13 jest widoczna w każdym zajętym przedziale, także w ostatnim.
		## Wspólny identyfikator pozwala każdemu świadkowi rozpoznać ją raz.
		if _yard != null and not _current.is_empty() and _current.action == "A13":
			events.append({"origin_id": "ledger_%d" % _current.attempt, "kind": "violation",
				"cell": _cell, "person": "player"})
		## Leon musi obsługiwać gracza przez cały gest, również w ostatnim tiku.
		if _scribe != null and not _current.is_empty() and _current.action == "use":
			_scribe.advance(_clock.tick)
			if _clock.tick == _current.start_s + 1:
				_conversation = Solo.World.fits_service(draft.start_min,_current.start_s,_current.end_s) \
					and _scribe.reserve("player","seal")
			_conversation = _conversation and not _scribe.service.is_empty()
		elif _cards != null and _cards.stage == "signature" and _current.get("action") == "use":
			## Bez potwierdzenia nie korzystaj z prywatnego grafiku ani stanu NPC.
			_conversation = _model_shift >= 0 and Solo.World.fits_service(draft.start_min,
				_current.start_s,_current.end_s,[_model_shift,_model_shift+60])
		var done := []
		var completed := false
		var before := _control.decisions.size()
		if not _current.is_empty() and _clock.tick == _current.end_s:
			done.append([0, "player", 0, {"completed": _current.action}])
			var code := _complete()
			if _cards != null:
				done.append([1, "player", 0, {"effects": _cards.effects.duplicate(), "outcome": code,
					"noise": _timeline.back().noise}])
				if _control.returning:
					code = "LATE_ESCAPE" if _clock.tick >= end else "RETREAT"
				completed = code == ""
				if code in ["CARD_FAILED", "TIMEOUT", "SHIFT_END"]:
					reasons.append(code)
					code = ""
			if not code.is_empty():
				if _security != null and _clock.tick >= end and code in ["SUCCESS", "MISSING_STAMP"]:
					code = "LATE_ESCAPE"
				return _finish(2, code, done)
		if not _clock.record(2, done):
			break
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
		var actors := []
		if _yard != null and _clock.tick < end:
			var trail := []
			for change: Array in moves:
				if change[1] == "player" and change[3].has("cell"):
					var pair: Array = change[3].cell
					trail.append(Vector2i(pair[0], pair[1]))
			if trail.is_empty():
				trail.append(_cell)
			actors = _yard.advance(_clock.tick, trail, events, _guards, _security, not _cards.neutralized(_clock.tick))
		if _cards != null and (_cards.neutralized(_clock.tick) or _cards.effects.has("hidden")):
			events.clear()
		if _security != null and _noise_origin != "" and events.any(func(e): return e.kind == "noise" and e.volume >= 700):
			_security.raise_to(_clock.tick, 1)
		var world := {3: [], 4: []} if _guards == null or _clock.tick >= end else _guards.advance(events)
		if _yard != null:
			_guards.assign_inspections(world[4])
		for movement: Array in world.get(1, []):
			world[3].append([4, movement[1], 0, movement[3]])
		if not _clock.record(3, world[3] + actors) or not _clock.record(4, world[4]):
			break
		var score := 0
		for change: Array in world[4]:
			if change[3].state == "Alert":
				if _cards != null:
					if _security != null:
						for observation: Dictionary in change[3].observations:
							if observation.applied and observation.person == "player":
								var seen: Array = observation.cell
								_security.detect(_clock.tick, change[1], Vector2i(seen[0], seen[1]))
								break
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
		var alarms := []
		if _security != null and old_level < 2 and _security.level >= 2:
			reasons.append("ALARM")
		_record_security(alarms)
		if not _clock.record(5, alarms):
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
		while not _waiting_exit and _current.is_empty() and _clock.tick >= opening:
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
