@tool
extends RefCounted

const Actions = preload("res://sim/plan/actions.gd")
const View = preload("res://sim/recon/knowledge_view.gd")
const MAX_STEPS := 30
const MAX_TESTS := 3
const MARGIN = preload("res://sim/plan/backup.gd").RETURN_MARGIN

var queue := []
var serial := 0
var missing := false


## A* na jawnych punktach interakcji. Koszt obejmuje sekundy, hałas i ryzyko.
func add(index: int, view: View, entry: String, start: int, cost: int) -> void:
	var state := Actions.new(view, entry, start)
	_push({"context": index, "entry": entry, "steps": [], "tests": 0, "cost": cost,
		"used": {}, "finished": false}, state, view)


func _push(node: Dictionary, state: Actions, view: View) -> void:
	var estimate := 0
	if not node.finished:
		var here: Vector2i = state.graph.points[state.position]
		for target: String in ["desk", "ledger", "exit"]:
			if target == "desk" and state.effects.has("stamp") or target == "ledger" and state.effects.has("ledger"):
				continue
			var point: Vector2i = state.graph.points[view.objects.get(target, view.exit_id)]
			## Dolne ograniczenie kosztu pozostałych odcinków M1. Ruch opłaca
			## również hałas. A03 ma co najmniej 5 punktów ryzyka, pion trwa 120 s.
			var distance := absi(here.x - point.x) + absi(here.y - point.y)
			if distance > 0:
				estimate += mini((distance * 5 + 5) / 6 + 4, (distance + 2) / 3 + 18)
			estimate += 10 if target == "desk" else (32 if target == "ledger" else 34)
			here = point
	node["score"] = node.cost + state.tick + estimate
	node["order"] = serial
	serial += 1
	var at := queue.bsearch_custom(node, _later)
	queue.insert(at, node)


static func _later(a: Dictionary, b: Dictionary) -> bool:
	return a.score > b.score if a.score != b.score else a.order > b.order


func _choices(state: Actions, view: View, used: Dictionary) -> Array:
	var choices := []
	var target: String = view.exit_id
	var action := ["A14", "gate"]
	if not state.effects.has("stamp"):
		target = state.objects.desk
		action = ["use", "desk"]
	elif not state.effects.has("ledger"):
		target = state.objects.ledger
		action = ["A13", "ledger"]
	if state.position == target:
		choices.append(action)
		if action[0] == "A14":
			choices.append_array([["A14", "canal"], ["A14", "vertical"]])
			return choices
	else:
		choices.append_array([["move", target], ["A03", target], ["run", target]])
	if not state.effects.has("stamp") and state.position != target:
		if state.position == "south":
			choices.append_array([["A09", "rope"], ["A12", "bypass"], ["A11", "wire"]])
		if state.position == "bell":
			choices.append_array([["A05", "sleep"], ["A06", "offer"], ["A07", "stun"]])
		elif view.points.has("bell") and target != "bell" and not used.has("bell"):
			choices.append(["move", "bell"])
		if state.position == state.objects.get("light"):
			choices.append(["A10", "torch"])
		if state.position == state.objects.get("cover"):
			choices.append(["A02", "30s"])
		if not used.has("delay"):
			choices.append_array([["A01", "shift"], ["wait", 10]])
		choices.append(["A04", "lure"])
	return choices


func expand(node: Dictionary, view: View, start: int) -> void:
	if node.steps.size() >= MAX_STEPS:
		return
	var state := Actions.new(view, node.entry, start)
	for step: Array in node.steps:
		var previous := state.quote(step)
		state.begin(previous)
		state.finish(previous)
	for action: Array in _choices(state, view, node.used):
		var id: String = action[0]
		var key := "delay" if id in ["A01", "A02", "wait"] else id
		if node.used.has(key) and id not in ["move", "A03", "run"]:
			continue
		var q := state.quote(action)
		if q.error != "" or q.skip or q.end_s > view.window[1] - MARGIN:
			continue
		var tests: int = node.tests + int(q.chance > 0)
		if tests > MAX_TESTS:
			continue
		var used: Dictionary = node.used.duplicate()
		used[key] = true
		if q.dest == "bell":
			used["bell"] = true
		var risk: int = q.noise / 25 + ((10000 - q.chance) / 200 if q.chance > 0 else 0)
		if id == "A03" and q.chance == 0:
			risk += 3
		## Na dziedzińcu świadkowie mogą przekazać alarm warcie podczas pracy przy biurku.
		if view.rules.has("courtyard") and q.dest == view.objects.desk and not q.cells.is_empty() \
				and not state.effects.has("sleep") and not state.neutralized(q.end_s):
			risk += 55
		var next := Actions.new(view, node.entry, start)
		next.kit = state.kit.duplicate()
		next.effects = state.effects.duplicate()
		next.position = state.position
		next.tick = state.tick
		next.begin(q)
		var result := next.finish(q)
		if result not in ["", "SUCCESS"]:
			continue
		_push({"context": node.context, "entry": node.entry, "steps": node.steps + [action],
			"tests": tests, "cost": node.cost + risk, "used": used, "finished": result == "SUCCESS"}, next, view)
