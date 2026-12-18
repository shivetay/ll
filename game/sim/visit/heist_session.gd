@tool
extends RefCounted

const Bag = preload("res://sim/plan/loadout.gd")
const Heist = preload("heist.gd")
const Castle = preload("res://sim/map/castle.gd")
const Preview = preload("res://sim/plan/plan_preview.gd")

const Backup = preload("res://sim/plan/backup.gd")
var limits := {}
var reports: Array = []
var _baseline: Dictionary
var _last := {}
var _plan := {}
var _attempt := 0
var _last_operation := 0
var _control_tick: int


## Tylko scenariusz kontrolny ustawia moment jawnego naruszenia.
func _init(data: Dictionary, control_tick := -1) -> void:
	_control_tick = control_tick
	_baseline = data.duplicate(true)


## M0 resetuje próbkę do jednej migawki. Numer podejścia jest poza skrótem.
func play(draft: Dictionary, dry: bool, operation_id: int) -> Dictionary:
	if not draft.get("entry") is String or not draft.get("start_min") is int or not draft.get("steps") is Array:
		return {}
	if operation_id <= 0 or operation_id < _last_operation:
		return {}
	if operation_id == _last_operation:
		if dry != (not _last.has("fatigue")) or draft.entry != _plan.entry \
				or draft.start_min != _plan.start_min or draft.steps != _plan.steps \
				or draft.get("backup", {}) != _plan.get("backup", {}) \
				or draft.get("bag") != _plan.get("bag"):
			return {}
		return replay()
	var view := Castle.project(_baseline)
	view.notes.add_reports(reports)
	view.rules.merge(limits)
	if not Bag.equip(view, draft):
		return {}
	var check := Preview.new(view).evaluate(draft.entry, draft.start_min, draft.steps, draft.get("backup", Backup.DEFAULT))
	if not check.errors.is_empty():
		return {}
	var plan := {"entry": draft.entry, "start_min": draft.start_min,
		"steps": draft.steps.duplicate(true)}
	if draft.has("backup"):
		plan["backup"] = draft.backup.duplicate(true)
	if draft.has("bag"):
		plan["bag"] = draft.bag.duplicate()
	var result: Dictionary
	if dry:
		result = Heist.rehearse(view, plan)
	else:
		var data := _baseline.duplicate(true)
		data.plan.merge(plan, true)
		result = Heist.execute(data, _control_tick, reports, limits)
	if not result.has("trace"):
		return {}
	result["planned"] = check.trial
	result["track"] = player_track(result.trace, view.rows)
	_last = result
	_plan = plan
	_last_operation = operation_id
	_attempt += 1
	return replay()


## Raport w pamięci. Ten przebieg nie trafia do historii ani do numeracji wizyt.
static func model_report(result: Dictionary, planned: Array) -> Dictionary:
	var session := new({})
	session._last = result
	session._last["planned"] = planned
	session._attempt = 1
	return session.replay()


## Lista ukończeń z wyniku. Nie przekazuj grafu, surowych ramek ani seeda.
func replay() -> Dictionary:
	if _last.is_empty():
		return {}
	var report := {"attempt": _attempt, "tick": _last.tick, "code": _last.code,
		"dry": not _last.has("fatigue"), "timeline": [], "track": _last.track.duplicate(true)}
	report["planned"] = _last.planned.duplicate(true)
	if _last.has("unfinished"):
		report["unfinished"] = _last.unfinished.duplicate(true)
	if _last.has("interruptions"):
		report["interruptions"] = _last.interruptions.duplicate(true)
	for row: Dictionary in _last.timeline:
		report.timeline.append({"action": row.action, "target": row.target,
			"start_s": row.start_s, "end_s": row.end_s})
	if _last.has("security"):
		report.security = _last.security.duplicate(true)
		report.discoveries = _last.discoveries.duplicate()
		report.alarm = _last.alarm
	if _last.has("kit"):
		report.decisions = _last.decisions.duplicate(true)
		report.kit = _last.kit.duplicate()
		if _last.has("security"):
			report.kit.erase("lock")
		report.effects = _last.effects.duplicate()
		report.active = _last.active
		report.timeline = _last.timeline.duplicate(true)
		## Identyfikator strażnika jest prywatną częścią symulacji.
		for step: Dictionary in report.timeline:
			step.erase("watch")
		if report.effects.has("offer"):
			report.effects["offer"] = true
	if not report.dry:
		report["fatigue"] = _last.fatigue
		report["return_min"] = _last.return_min
	if _last.has("cause"):
		report["cause"] = {"kind": _last.cause.kind, "source": _last.cause.source,
			"observed_at": _last.cause.observed_at}
	return report


func copy_plan() -> Dictionary:
	return _plan.duplicate(true)


## Faza 1 zawiera pozycję wejściową i zakończone odcinki, także w przerwanym kroku.
## Przerwij na pierwszej nieznanej pozycji, żeby nie połączyć linii przez mgłę.
static func player_track(trace: String, rows: Array) -> Array:
	var track := []
	var frames: Array = JSON.parse_string(trace)
	for frame: Array in frames:
		if frame[1] != 1:
			continue
		for change: Array in frame[2]:
			if change[1] != "player" or not change[3].has("cell"):
				continue
			var x := int(change[3].cell[0])
			var y := int(change[3].cell[1])
			if y < 0 or y >= rows.size() or x < 0 or x >= rows[y].length() or rows[y][x] != ".":
				return track
			track.append([int(frame[0]), x, y])
	return track


## Wyłącznie dla trwałego zapisu. Widok otrzymuje tylko replay().
func archive_trace() -> String:
	return _last.get("trace", "")
