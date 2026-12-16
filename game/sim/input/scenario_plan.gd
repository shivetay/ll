extends RefCounted

const Castle = preload("res://sim/map/castle.gd")
const Schema = preload("scenario_schema.gd")


func check(data: Dictionary, report: Schema) -> void:
	var plan: Dictionary = data.plan
	var loc: Dictionary = data.location
	var graph := Castle.planner(data)
	var visible := graph.points
	var targets := {}
	for item: Dictionary in loc.objects:
		if item.id in ["desk", "ledger"] and visible.has(item.point):
			targets[item.id] = visible[item.point]
	if plan.entry not in loc.entries or not visible.has(plan.entry):
		report.fail("/plan/entry", "TARGET_UNAVAILABLE", "Entry")
		return
	if plan.start_min < data.world.minute or plan.start_min + 1440 > data.contract.deadline_min:
		report.fail("/plan/start_min", "DEADLINE", "start + 1440 <= deadline")
	var position: String = plan.entry
	var window: Array = data.contract.window_s
	var elapsed: int = window[0]
	var taken := false
	for i in plan.steps.size():
		var step: Array = plan.steps[i]
		var verb: String = step[0]
		var target: Variant = step[1]
		var path := "/plan/steps/%d" % i
		var cost: int = data.rules.get(verb, 0)
		match verb:
			"wait":
				cost = target
			"move":
				var route := graph.route(position, target)
				if route.code != "OK":
					var expected := "reachable Point" if route.code == "NO_ROUTE" else "Point"
					report.fail(path + "/1", route.code, expected)
					return
				cost = route.seconds
				position = target
			"use", "take":
				var required := "desk" if verb == "use" else "ledger"
				if target != required or targets.get(target) != visible[position]:
					report.fail(path + "/1", "TARGET_UNAVAILABLE", "WorldObject")
					return
				if verb == "take":
					if taken:
						report.fail(path, "ALREADY_TAKEN", "single take")
						return
					taken = true
			"exit":
				if target != loc.exit or visible.get(target) != visible[position]:
					report.fail(path + "/1", "TARGET_UNAVAILABLE", "Exit")
					return
				if not taken or i != plan.steps.size() - 1:
					report.fail(path, "INVALID_EXIT", "take then final exit")
					return
		elapsed += cost
		if elapsed >= window[1]:
			report.fail(path, "WINDOW_CLOSED", "end < window end")
			return
	if plan.steps.is_empty() or plan.steps[-1][0] != "exit":
		report.fail("/plan/steps", "MISSING_EXIT", "exit")
