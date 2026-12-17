extends RefCounted

const View = preload("res://sim/recon/knowledge_view.gd")
const Preview = preload("plan_preview.gd")
const Heist = preload("res://sim/visit/heist.gd")
const Session = preload("res://sim/visit/heist_session.gd")
const Recon = preload("res://sim/recon/recon.gd")
const LIMIT := 16


## Numery próbek są wspólne dla A i B, niezależne od seeda, czasu i kolejności edycji.
static func sample(snapshot: Dictionary, plan: Dictionary, index: int) -> Dictionary:
	if index < 0 or index >= LIMIT:
		return {}
	var view := View.new()
	view.resume(snapshot)
	var check := Preview.new(view).evaluate(plan.entry, plan.start_min, plan.steps, plan.get("backup", preload("backup.gd").DEFAULT))
	if not check.errors.is_empty():
		return {}
	var seed := ("M1-forecast-v1/%d" % index).sha256_text().left(16)
	var result := Heist.model(view, plan, seed)
	if not result.has("track"):
		return {}
	var report := Session.model_report(result, check.trial)
	report["step"] = result.step
	return report


## Odwrócony test Wilsona dla z = 1,96. Tysięczne proporcji, wynik w pełnych procentach.
static func interval(hits: int, n: int) -> Array:
	if n < 1 or hits < 0 or hits > n:
		return []
	var low := 1000
	var high := 0
	for p in 1001:
		var delta := 1000 * hits - n * p
		if 10000 * delta * delta <= 38416 * n * p * (1000 - p):
			low = mini(low, p)
			high = p
	return [(low + 5) / 10, (high + 5) / 10]


static func _uncertainty(snapshot: Dictionary, plan: Dictionary, duration: int) -> String:
	var view := View.new()
	view.resume(snapshot)
	var notes := view.notes.entries(plan.start_min)
	var wire := Recon.status({"notes": notes.filter(func(f): return f.has("topic"))}, "wire", plan.start_min)
	if wire == "DISPUTE":
		return "DISPUTED"
	## M1 ma publiczny poziom K1. Brak zwiadu oznacza ekspozycję przez całą wizytę.
	if not view.rules.has("observed"):
		return "BLIND_LONG" if duration >= 60 else "BLIND"
	if view.rows.any(func(row: String) -> bool: return "?" in row) or wire != "PROOF":
		return "PARTIAL"
	return "KNOWN"


static func summarize(snapshot: Dictionary, plan: Dictionary, reports: Array) -> Dictionary:
	if reports.is_empty():
		return {}
	var stats := {"count": reports.size(), "success": 0, "caught": 0, "late": 0,
		"backup": 0, "saved": 0, "causes": [], "tools": 2147483647}
	var times: Array[int] = []
	var causes := {}
	for report: Dictionary in reports:
		var win: bool = report.code == "SUCCESS"
		stats.success += int(win)
		stats.caught += int(report.code == "CAUGHT")
		stats.late += int(report.code in ["LATE_ESCAPE", "WINDOW_CLOSED"] or report.tick >= snapshot.window[1])
		times.append(report.tick)
		stats.tools = mini(stats.tools, report.kit.get("tool", 0))
		var used := false
		for decision: Dictionary in report.decisions:
			if decision.kind == "B":
				used = true
		stats.backup += int(used)
		stats.saved += int(win and used)
		if win and not used:
			continue
		var issue: Dictionary = report.decisions.front() if not report.decisions.is_empty() else {}
		var reason: String = issue.get("reason", report.code)
		var step: int = issue.get("step", report.get("step", 1))
		var key := "%d/%s" % [step, reason]
		if not causes.has(key):
			causes[key] = {"reason": reason, "step": step, "count": 0}
		causes[key].count += 1
	times.sort()
	var middle := times.size() / 2
	stats["typical"] = (times[middle] + times[(times.size() - 1) / 2] + 1) / 2
	stats["latest"] = times.back()
	stats["range"] = interval(stats.success, reports.size())
	stats["uncertainty"] = _uncertainty(snapshot, plan, stats.typical)
	if not snapshot.rules.has("observed"):
		stats.caught = -1
	var ordered := causes.values()
	ordered.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return a.count > b.count if a.count != b.count else a.step < b.step)
	stats.causes = ordered.slice(0, 3)
	return stats
