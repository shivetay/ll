extends RefCounted

const Schema = preload("scenario_schema.gd")


func check(data: Dictionary, report: Schema) -> void:
	var plan: Dictionary = data.plan
	var loc: Dictionary = data.location
	var rows: Array = data.knowledge.visible_rows
	var visible := {}
	for key: String in loc.points:
		var pair: Array = loc.points[key]
		if rows[pair[1]][pair[0]] == ".":
			visible[key] = Vector2i(pair[0], pair[1])
	var targets := {}
	for item: Dictionary in loc.objects:
		if item.id in ["desk", "ledger"] and visible.has(item.point):
			targets[item.id] = visible[item.point]
	if plan.entry not in loc.entries or not visible.has(plan.entry):
		report.fail("/plan/entry", "TARGET_UNAVAILABLE", "Entry")
		return
	if plan.start_min < data.world.minute or plan.start_min + 1440 > data.contract.deadline_min:
		report.fail("/plan/start_min", "DEADLINE", "start + 1440 <= deadline")
	var position: Vector2i = visible[plan.entry]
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
				if not visible.has(target):
					report.fail(path + "/1", "TARGET_UNAVAILABLE", "Point")
					return
				var distance := _distance(rows, position, visible[target])
				if distance < 0:
					report.fail(path + "/1", "NO_ROUTE", "reachable Point")
					return
				cost *= distance
				position = visible[target]
			"use", "take":
				var required := "desk" if verb == "use" else "ledger"
				if target != required or targets.get(target) != position:
					report.fail(path + "/1", "TARGET_UNAVAILABLE", "WorldObject")
					return
				if verb == "take":
					if taken:
						report.fail(path, "ALREADY_TAKEN", "single take")
						return
					taken = true
			"exit":
				if target != loc.exit or visible.get(target) != position:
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


## Długość drogi do kontroli czasu M0. Bez wyboru trasy i danych wykonania.
func _distance(rows: Array, start: Vector2i, end: Vector2i) -> int:
	var queue: Array[Vector2i] = [start]
	var distances := {start: 0}
	var cursor := 0
	while cursor < queue.size():
		var cell := queue[cursor]
		cursor += 1
		if cell == end:
			return distances[cell]
		for direction: Vector2i in [Vector2i.LEFT, Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN]:
			var next := cell + direction
			if next.y < 0 or next.y >= rows.size() or next.x < 0 or next.x >= rows[0].length():
				continue
			if rows[next.y][next.x] == "." and not distances.has(next):
				distances[next] = distances[cell] + 1
				queue.append(next)
	return -1
