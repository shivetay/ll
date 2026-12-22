@tool
extends RefCounted

const World = preload("res://sim/time/world_time.gd")
const Backup = preload("backup.gd")
const Actions = preload("actions.gd")
const View = preload("res://sim/recon/knowledge_view.gd")
const Graph = preload("res://sim/map/route_graph.gd")
const Schema = preload("res://sim/input/scenario_schema.gd")

var _view := View.new()
var _graph: Graph


func _init(view: View) -> void:
	_view.resume(view.snapshot())
	_graph = _view.graph()


## Sama rewizja nie uwzględnia upływu czasu ani premii Czytelni.
func is_current(view: View) -> bool:
	return _view.snapshot() == view.snapshot()


## Dostępność w danym miejscu. Termin całego szkicu sprawdza evaluate.
func available(position: String, taken := false) -> Array:
	if not _graph.points.has(position):
		return []
	if _view.rules.has("cards"):
		var state := Actions.new(_view, position, _view.minute)
		if taken:
			state.effects["ledger"] = true
		var choices := []
		for id: String in ["move", "run", "wait", "use"] + Actions.Catalog.ROWS.keys():
			for option: Variant in state.variants(id):
				var step := [id, _view.minute + 1 if id == "A01" and option == "clock" else option]
				if state.quote(step).error == "":
					choices.append(step)
		return choices
	var actions := []
	var ids := _graph.points.keys()
	ids.sort()
	for id: String in ids:
		if not _at(position, id) and _graph.route(position, id).code == "OK":
			actions.append(["move", id])
	if _at(position, _view.objects.get("desk", "")):
		actions.append(["use", "desk"])
	if not taken and _at(position, _view.objects.get("ledger", "")):
		actions.append(["take", "ledger"])
	if taken and _at(position, _view.exit_id):
		actions.append(["exit", _view.exit_id])
	actions.append(["wait", 1, 179])
	return actions


func _at(position: String, target: String) -> bool:
	return _graph.points.has(target) and _graph.points[target] == _graph.points[position]


## Jedna walidacja dla importera i próby. Nie zwracaj treści odrzuconego kroku.
func evaluate(entry: String, start_min: int, steps: Array, backup: Variant = Backup.DEFAULT) -> Dictionary:
	return _check(entry, start_min, steps, true, backup)


## Sam wykonawca rozstrzyga ścisłą granicę czasu w fazie 1.
func validate_execution(entry: String, start_min: int, steps: Array, backup: Variant = Backup.DEFAULT) -> Dictionary:
	return _check(entry, start_min, steps, false, backup)


func _check(entry: String, start_min: int, steps: Array, enforce_window: bool, backup: Variant) -> Dictionary:
	var report := Schema.new()
	var trial := []
	report.cards = _view.rules.has("cards")
	report.check_draft(entry, start_min, steps)
	if not report.errors.is_empty():
		return {"errors": report.errors, "trial": trial}
	if entry not in _view.entries:
		report.fail("/plan/entry", "TARGET_UNAVAILABLE", "Entry")
		return {"errors": report.errors, "trial": trial}
	if _view.rules.has("k4"):
		if not World.fits_block(_view.minute,start_min,0,_view.deadline):
			report.fail("/plan/start_min","DEADLINE","K4")
	elif start_min < _view.minute or start_min + 1440 > _view.deadline:
		report.fail("/plan/start_min", "DEADLINE", "start + 1440 <= deadline")
	if report.cards:
		if not Backup.valid(backup, steps) or not Backup.allowed(backup, _view.rules):
			report.fail("/plan/backup", "B_INVALID", "rules")
			return {"errors": report.errors, "trial": []}
		return _cards(report, entry, start_min, steps, enforce_window, backup)
	var position := entry
	var elapsed: int = _view.window[0]
	var taken := false
	var stamped := false
	for i in steps.size():
		var step: Array = steps[i]
		var verb: String = step[0]
		var target: Variant = step[1]
		var path := "/plan/steps/%d" % i
		var cost: int = _view.rules.get(verb, 0)
		var cells := []
		match verb:
			"wait":
				cost = target
			"move":
				if _at(position, target):
					report.fail(path + "/1", "ALREADY_AT_TARGET", "different cell")
					return {"errors": report.errors, "trial": trial}
				var route := _graph.route(position, target)
				if route.code != "OK":
					var expected := "reachable Point" if route.code == "NO_ROUTE" else "Point"
					report.fail(path + "/1", route.code, expected)
					return {"errors": report.errors, "trial": trial}
				cost = route.seconds
				cells = route.cells
				position = target
			"use", "take":
				var required := "desk" if verb == "use" else "ledger"
				if target != required or not _at(position, _view.objects.get(required, "")):
					report.fail(path + "/1", "TARGET_UNAVAILABLE", "WorldObject")
					return {"errors": report.errors, "trial": trial}
				if verb == "use":
					stamped = true
				elif taken:
					report.fail(path, "ALREADY_TAKEN", "single take")
					return {"errors": report.errors, "trial": trial}
				else:
					taken = true
			"exit":
				if target != _view.exit_id or not _at(position, _view.exit_id):
					report.fail(path + "/1", "TARGET_UNAVAILABLE", "Exit")
					return {"errors": report.errors, "trial": trial}
				if not taken or i != steps.size() - 1:
					report.fail(path, "INVALID_EXIT", "take then final exit")
					return {"errors": report.errors, "trial": trial}
		trial.append({"action": verb, "target": target, "start_s": elapsed,
			"end_s": elapsed + cost, "cells": cells})
		elapsed += cost
		if enforce_window and elapsed >= _view.window[1]:
			trial.pop_back()
			report.fail(path, "WINDOW_CLOSED", "end < window end")
			return {"errors": report.errors, "trial": trial}
	if steps.is_empty() or steps[-1][0] != "exit":
		report.fail("/plan/steps", "MISSING_EXIT", "exit")
	if not report.errors.is_empty():
		return {"errors": report.errors, "trial": trial}
	var uncertain := false
	for row: String in _view.rows:
		if "?" in row:
			uncertain = true
			break
	return {"errors": [], "trial": trial, "forecast": {
		"end_s": elapsed, "return_min": start_min + 1440, "fog": uncertain,
		"warning": "" if stamped else "MISSING_STAMP",
		"facts": _forecast_facts(start_min, trial)}}


func _forecast_facts(start_min: int, trial: Array) -> Array:
	var entries := _view.notes.entries(_view.minute)
	for fact: Dictionary in entries:
		fact["at_start"] = _view.notes.status(fact.id, start_min)
		fact["uses"] = []
		for i in trial.size():
			var step: Dictionary = trial[i]
			var begin: int = step.get("action_start_s", step.start_s)
			var end: int = step.end_s
			if step.action in ["move", "run", "A03", "A09", "A12"]:
				if not _view.points.has(fact.target):
					continue
				# Pole początkowe należy do poprzedniego odcinka.
				var edge: int = step.cells.find(_view.points[fact.target], 1)
				if edge < 1:
					continue
				var length: int = step.cells.size() - 1
				var span := end - begin
				end = begin + (edge * span + length - 1) / length
				begin += (edge - 1) * span / length
			elif not step.target is String:
				continue
			elif step.target != fact.target and not (step.action == "A14" and fact.target == _view.exit_id):
				continue
			var valid := _view.notes.covers(fact.id, start_min * 60 + begin, start_min * 60 + end)
			fact.uses.append({"step": i + 1, "current": valid,
				"confirmed": valid and fact.status == "confirmed"})
	return entries


## Po rozpoczęciu koszt już poniesiono. Efekt wymaga ukończenia karty.
func advance_card(state: Actions, q: Dictionary) -> String:
	var cutoff: int = _view.window[1] - Backup.RETURN_MARGIN
	state.begin(q)
	if q.end_s <= cutoff:
		var outcome := state.finish(q)
		if q.end_s < cutoff or outcome in ["SUCCESS", "MISSING_STAMP"]:
			return outcome
	else:
		if not q.cells.is_empty():
			var edge := Actions.edge_at(q, cutoff)
			q.cells = q.cells.slice(0, edge + 1)
			state.locate(Vector2i(q.cells.back()[0], q.cells.back()[1]))
			q.dest = state.position
		q.end_s = cutoff
		state.tick = cutoff
		state.effects.erase("hidden")
	return "B_FORCED"


func _return_to_exit(state: Actions, trial: Array, report: Schema) -> void:
	if state.position == _view.exit_id:
		return
	var route := state.quote(["move", _view.exit_id])
	if route.error != "":
		report.fail("/plan/backup", route.error, "exit")
		return
	route["retreat"] = true
	state.begin(route)
	state.finish(route)
	trial.append(route)


## Limit długości szkicu LL-017 obowiązuje niezależnie od rzeczywistej trasy.
## Sprawdzaj go osobno, bez dopisywania pominiętych kroków do prognozy.
func _check_window(report: Schema, entry: String, start: int, steps: Array) -> void:
	var nominal := Actions.new(_view, entry, start)
	for i in steps.size():
		var q := nominal.quote(steps[i])
		if q.error != "":
			return
		if q.end_s >= _view.window[1]:
			report.fail("/plan/steps/%d" % i, "WINDOW_CLOSED", "end < window end")
			return
		nominal.begin(q)
		nominal.finish(q)


func _cards(report: Schema, entry: String, start: int, steps: Array, enforce: bool, backup: Dictionary) -> Dictionary:
	var state := Actions.new(_view, entry, start)
	var trial := []
	var control := Backup.new()
	var terminal := ""
	var failed_step := 0
	for i in steps.size():
		var q := state.quote(steps[i])
		var path := "/plan/steps/%d" % i
		if q.error == "SHIFT_END" or q.error.begins_with("NEED_"):
			var rule := control.first(backup, i, ["SHIFT_END" if q.error == "SHIFT_END" else "RESOURCE"])
			if not rule.is_empty() and rule.action == Backup.EXIT:
				terminal = "RETREAT"
				break
			if not rule.is_empty():
				q = state.quote(rule.action)
			elif q.error == "SHIFT_END":
				terminal = q.error
				failed_step = i + 1
				break
		if q.error != "":
			report.fail(path, q.error, "card")
			break
		if q.action == "A14" and i != steps.size() - 1:
			report.fail(path, "INVALID_EXIT", "last")
			break
		if enforce and q.end_s >= _view.window[1]:
			report.fail(path, "WINDOW_CLOSED", "end < window end")
			break
		var outcome := advance_card(state, q)
		trial.append(q)
		if outcome == "B_FORCED":
			terminal = outcome
			break
		if outcome in ["TIMEOUT", "SHIFT_END"]:
			var rule := control.first(backup, i, [outcome])
			if not rule.is_empty() and rule.action == Backup.EXIT:
				terminal = "RETREAT"
				break
			if not rule.is_empty():
				var alternative := state.quote(rule.action)
				if alternative.error == "" and alternative.end_s < _view.window[1]:
					var result_b := advance_card(state, alternative)
					if result_b in ["", "B_FORCED"]:
						## Jeden slot na osi, ale trasa i użycie wiedzy zaczynają się po pierwszej akcji.
						alternative["action_start_s"] = alternative.start_s
						alternative.start_s = q.start_s
						trial[-1] = alternative
						if result_b == "B_FORCED":
							terminal = result_b
							break
						continue
			terminal = outcome
			failed_step = i + 1
			break
	if terminal == "B_FORCED" and enforce:
		_check_window(report, entry, start, steps)
	if terminal in ["B_FORCED", "RETREAT"]:
		_return_to_exit(state, trial, report)
	if steps.is_empty() or steps[-1][0] != "A14":
		report.fail("/plan/steps", "MISSING_EXIT", "A14")
	if _view.rules.has("k4"):
		if not World.fits_block(_view.minute,start,state.tick,_view.deadline) or not World.fits_window(start,state.tick,360,900):
			report.fail("/plan/start_min","WINDOW_CLOSED","K4")
		if _view.rules.k4 == "signature":
			for q: Dictionary in trial:
				if q.action != "use":
					continue
				var begin: int = q.get("action_start_s",q.start_s)
				var at := start*60 + begin
				if _view.notes.status("leon",start) == "confirmed" and _view.notes.covers("leon",at,start*60+q.end_s) \
						and not World.fits_service(start,begin,q.end_s):
					report.fail("/plan/steps","K4_SHIFT","N20")
					break
		if not state.effects.has("stamp") or (_view.rules.k4 == "copy" and not state.effects.has("ledger")):
			report.fail("/plan/steps","NEED_LOOT","K4")
	var result := {"errors": report.errors, "trial": trial}
	if report.errors.is_empty():
		result.forecast = {"end_s": state.tick, "return_min": _view.return_minute(start),
			"fog": _view.rows.any(func(row: String) -> bool: return "?" in row),
			"warning": terminal if terminal != "" else ("" if state.effects.has("stamp") else "MISSING_STAMP"),
			"failure_step": failed_step,
			"active": state.active, "facts": _forecast_facts(start, trial), "remaining": state.kit}
	return result
