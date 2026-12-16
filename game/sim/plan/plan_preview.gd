extends RefCounted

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
func evaluate(entry: String, start_min: int, steps: Array) -> Dictionary:
	return _check(entry, start_min, steps, true)


## Sam wykonawca rozstrzyga ścisłą granicę czasu w fazie 1.
func validate_execution(entry: String, start_min: int, steps: Array) -> Dictionary:
	return _check(entry, start_min, steps, false)


func _check(entry: String, start_min: int, steps: Array, enforce_window: bool) -> Dictionary:
	var report := Schema.new()
	var trial := []
	report.check_draft(entry, start_min, steps)
	if not report.errors.is_empty():
		return {"errors": report.errors, "trial": trial}
	if entry not in _view.entries:
		report.fail("/plan/entry", "TARGET_UNAVAILABLE", "Entry")
		return {"errors": report.errors, "trial": trial}
	if start_min < _view.minute or start_min + 1440 > _view.deadline:
		report.fail("/plan/start_min", "DEADLINE", "start + 1440 <= deadline")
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
			var begin: int = step.start_s
			var end: int = step.end_s
			if step.action == "move":
				if not _view.points.has(fact.target):
					continue
				# Pole początkowe należy do poprzedniego odcinka.
				var edge: int = step.cells.find(_view.points[fact.target], 1)
				if edge < 1:
					continue
				end = begin + edge * _view.rules.move
				begin = end - _view.rules.move
			elif step.action == "wait" or step.target != fact.target:
				continue
			var valid := _view.notes.covers(fact.id, start_min * 60 + begin, start_min * 60 + end)
			fact.uses.append({"step": i + 1, "current": valid,
				"confirmed": valid and fact.status == "confirmed"})
	return entries
