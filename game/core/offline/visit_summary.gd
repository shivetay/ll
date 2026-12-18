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
				or row.get("skip", false) or row.get("roll", -1) >= row.get("chance", 0):
			return i
	return -1


static func reasons(report: Dictionary) -> Array:
	var list := []
	if report.get("outcome") == "PARTIAL":
		for e: Dictionary in report.security:
			if e.level >= 2:
				list.append({"tick": e.tick, "key": "ALARM", "step": at_step(report, e.tick)})
				break
	for d: Dictionary in report.get("decisions", []):
		if not list.any(func(r: Dictionary) -> bool: return r.key == d.reason):
			list.append({"tick": d.tick, "key": d.reason, "step": maxi(0, d.step - 1)})
	if report.has("cause"):
		var tick: int = report.cause.observed_at
		if not list.any(func(r: Dictionary) -> bool: return r.tick == tick):
			list.append({"tick": tick, "key": "DETECTED", "step": at_step(report, tick)})
	if list.is_empty() and report.code != "SUCCESS":
		list.append({"tick": report.tick, "key": report.code, "step": maxi(0, divergence(report))})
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
	if not r.get("dry") is bool or not r.get("attempt") is int or not r.get("code") is String \
			or not r.get("tick") is int or not r.get("timeline") is Array or not r.get("planned") is Array \
			or (not r.dry and not r.get("return_min") is int):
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
	return r.outcome == outcome(r.code, r.peak_alarm) and r.contract == contract(r.outcome, r.number, r.return_min, r.deadline)
