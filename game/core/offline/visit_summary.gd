extends RefCounted

## Ocena wizyty nie zmienia kodu silnika ani rozliczenia.
static func outcome(code: String, alarm: int) -> String:
	if code == "CAUGHT":
		return "CAUGHT"
	if code == "SUCCESS":
		return "PARTIAL" if alarm >= 2 else "SUCCESS"
	return "ESCAPE"


static func contract(grade: String, number: int, back: int, deadline: int) -> String:
	if grade in ["SUCCESS", "PARTIAL"]:
		return "DONE"
	return "ACTIVE" if number == 1 and back + 1440 <= deadline else "FAILED"


static func record(result: Dictionary, state: Dictionary, id: String) -> void:
	var number := 2 if state.has("parent_visit") else 1
	var peak: int = result.alarm
	for event: Dictionary in result.security:
		peak = maxi(peak, event.level)
	var grade := outcome(result.code, peak)
	var deadline: int = state.scenario.contract.deadline_min
	result.merge({"visit_id": id, "number": number, "outcome": grade, "peak_alarm": peak,
		"contract": contract(grade, number, result.return_min, deadline), "deadline": deadline,
		"gold_before": state.profile.gold, "fatigue_before": state.fatigue,
		"courtyard": state.scenario.location.has("courtyard"), "rows": state.knowledge.rows.duplicate(),
		"move_seconds": state.scenario.rules.move, "steps": state.draft.steps.duplicate(true)})
	var knowledge := []
	for topic: String in result.discoveries:
		var status := "NEW"
		for note: Dictionary in state.recon.notes:
			if note.topic == topic:
				if note.value != ("SOUTH" if topic == "wire" else "PLATE"):
					status = "CORRECTED"
				else:
					status = "REPEATED" if note.proof else "CONFIRMED"
		knowledge.append({"topic": topic, "status": status})
	result["knowledge"] = knowledge


## Pierwszy rozjazd jest liczony według intencji, a nie liczby powtórzeń karty B.
static func divergence(report: Dictionary) -> int:
	var steps: Array = report.get("steps", [])
	var actual: Array = report.timeline
	var planned: Array = report.planned
	for i in steps.size():
		if i >= actual.size() or i >= planned.size():
			return i
		var row: Dictionary = actual[i]
		if row.get("origin", "PLAN") != "PLAN" or row.get("plan_index", i) != i \
				or [row.action, row.target] != steps[i] or row.end_s != planned[i].end_s \
				or row.get("skip", false) != planned[i].get("skip", false) \
				or row.get("roll", -1) >= row.get("chance", 0):
			return i
	return -1


static func reasons(report: Dictionary, rows: Array = []) -> Array:
	var list := []
	if report.get("outcome") == "PARTIAL":
		for e: Dictionary in report.security:
			if e.level >= 2:
				list.append({"tick": e.tick, "key": "ALARM", "step": at_step(report, e.tick),
					"event": rows.find({"incident": e})})
				break
	for d: Dictionary in report.get("decisions", []):
		if not list.any(func(r: Dictionary) -> bool: return r.key == d.reason):
			list.append({"tick": d.tick, "key": d.reason, "step": maxi(0, d.step - 1),
				"event": rows.find({"decision": d})})
	if report.has("cause"):
		var tick: int = report.cause.observed_at
		if not list.any(func(r: Dictionary) -> bool: return r.tick == tick):
			list.append({"tick": tick, "key": "DETECTED", "step": at_step(report, tick),
				"event": rows.find({"incident": {"tick": tick, "kind": "DETECTED", "volume": 0}})})
	if list.is_empty() and report.code != "SUCCESS":
		list.append({"tick": report.tick, "key": report.code, "step": maxi(0, divergence(report)),
			"event": rows.find({"tick": report.tick, "result": report.code})})
	return list.slice(0, 3)


static func at_step(report: Dictionary, tick: int) -> int:
	for row: Dictionary in report.timeline:
		if row.start_s <= tick and tick <= row.end_s and row.has("plan_index"):
			return row.plan_index
	for i in report.planned.size():
		if tick <= report.planned[i].end_s:
			return i
	return maxi(0, report.planned.size() - 1)


## Wcześniejsze wersje nie miały oceny ani migawki mapy.
static func valid(entry: Variant) -> bool:
	if not entry is Dictionary or not entry.get("id") is String or not entry.get("trace") is String \
			or not entry.get("report") is Dictionary:
		return false
	var r: Dictionary = entry.report
	if entry.has("abandoned") and (not is_same(entry.abandoned,true) or r.get("contract") != "ACTIVE"):
		return false
	if r.has("player") and not preload("res://meta/player.gd").valid_frozen(r.player):
		return false
	if r.get("player",{}).has("gear") and (not r.has("outcome") or not r.get("kit") is Dictionary \
			or not r.kit.get("tool") is int or r.kit.tool not in range(3)):
		return false
	if not r.get("dry") is bool or not r.get("attempt") is int or not r.get("code") is String \
			or not r.get("tick") is int or not r.get("timeline") is Array or not r.get("planned") is Array \
			or (not r.dry and not r.get("return_min") is int):
		return false
	if not _valid_events(r):
		return false
	if not r.has("outcome"):
		return not r.has("visit_id")
	if r.get("visit_id") != entry.id or r.dry or r.get("number") not in [1, 2] \
			or not r.get("peak_alarm") is int or r.peak_alarm < 0 or r.peak_alarm > 3 \
			or not r.get("deadline") is int or not r.get("gold_before") is int \
			or not r.get("fatigue_before") is int or not r.get("fatigue") is int \
			or not r.get("kit") is Dictionary or not r.kit.get("gold") is int \
			or not r.get("rows") is Array or not r.get("steps") is Array or not r.get("knowledge") is Array \
			or not r.get("discoveries") is Array or not r.get("courtyard") is bool or not r.get("move_seconds") is int:
		return false
	if not r.get("alarm") is int or not r.get("active") is int or not r.get("security") is Array \
			or not r.get("decisions") is Array or not r.get("contract") is String \
			or not r.kit.get("spent") is int or not r.kit.get("refund") is int or not r.kit.get("peak") is int:
		return false
	for row: Variant in r.rows:
		if not row is String or row.length() != 7:
			return false
	for step: Variant in r.steps:
		if not step is Array or step.size() != 2 or not step[0] is String:
			return false
	for fact: Variant in r.knowledge:
		if not fact is Dictionary or not fact.get("topic") is String or not fact.get("status") is String:
			return false
	return r.rows.size() == 3 and r.outcome == outcome(r.code, r.peak_alarm) \
		and r.contract == contract(r.outcome, r.number, r.return_min, r.deadline)


static func _valid_events(r: Dictionary) -> bool:
	for key in ["security", "decisions", "interruptions"]:
		if r.has(key) and not r[key] is Array:
			return false
	for event: Variant in r.get("security", []):
		if not event is Dictionary or not event.get("tick") is int or not event.get("kind") is String \
				or not event.get("level") is int or not event.get("volume") is int:
			return false
	for decision: Variant in r.get("decisions", []):
		if not decision is Dictionary or not decision.get("tick") is int or not decision.get("step") is int \
				or not decision.get("kind") is String or not decision.get("reason") is String:
			return false
	for key in ["timeline", "planned", "interruptions"]:
		for action: Variant in r.get(key, []):
			if not _valid_action(action) or (key != "interruptions" and not action.has("target")):
				return false
			if key == "planned" and not action.get("cells") is Array:
				return false
	if r.has("cause") and (not r.cause is Dictionary or not r.cause.get("observed_at") is int):
		return false
	return not r.has("unfinished") or _valid_action(r.unfinished)


static func _valid_action(action: Variant) -> bool:
	return action is Dictionary and action.get("action") is String and action.get("start_s") is int \
		and action.get("end_s") is int and action.get("plan_index", 0) is int
