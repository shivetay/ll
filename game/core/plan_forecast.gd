extends RefCounted

const Model = preload("res://sim/plan/forecast.gd")
const View = preload("res://sim/recon/knowledge_view.gd")
const DELAY_MS := 300

## Jedno zadanie liczy najwyżej jedną parę. Wątek nie ma dostępu do sceny ani zapisu.
class Pair:
	var version: int
	var index: int
	var knowledge: Dictionary
	var plan: Dictionary
	var pinned: Dictionary
	var current := {}
	var baseline := {}

	func run() -> void:
		current = Model.sample(knowledge, plan, index)
		if not pinned.is_empty():
			baseline = Model.sample(knowledge, pinned, index)


var version := 0
var summary := {}
var baseline := {}
var pinned := {}
var failed := false
var invalid_baseline := false
var _task := -1
var _pair: Pair
var _knowledge := {}
var _plan := {}
var _current := []
var _previous := []
var _due := -1
var _started := 0
var _valid := false


func can_evaluate() -> bool:
	return _valid


func update(view: View, draft: Dictionary, valid: bool, now: int) -> void:
	var plan := {"entry": draft.entry, "start_min": draft.start_min, "steps": draft.steps, "backup": draft.backup}
	if draft.has("bag"):
		plan["bag"] = draft.bag
	var snapshot := view.snapshot()
	if _knowledge == snapshot and _plan == plan and _valid == valid:
		return
	_valid = valid
	_knowledge = snapshot
	_plan = plan.duplicate(true)
	_restart(now if valid else -1)


func pin(now: int) -> void:
	pinned = _plan.duplicate(true) if pinned.is_empty() else {}
	_restart(now if _valid else -1)


func _restart(now: int) -> void:
	version += 1
	_due = now + DELAY_MS if now >= 0 else -1
	_current.clear()
	_previous.clear()
	summary = {}
	baseline = {}
	failed = false
	invalid_baseline = false


## Odbieramy także zadania anulowane. Ich wynik nie może zastąpić nowszego szkicu.
func poll(now: int) -> bool:
	var changed := false
	if _task >= 0:
		if not WorkerThreadPool.is_task_completed(_task):
			return false
		var status := WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
		if _pair.version == version:
			if status != OK or _pair.current.is_empty():
				failed = true
				_due = -1
				return true
			_current.append(_pair.current)
			if not pinned.is_empty() and not invalid_baseline:
				if _pair.baseline.is_empty():
					invalid_baseline = true
				else:
					_previous.append(_pair.baseline)
			var n := _current.size()
			if n in [8, Model.LIMIT] or now - _started >= 2500:
				summary = Model.summarize(_knowledge, _plan, _current)
				if _previous.size() == n:
					baseline = Model.summarize(_knowledge, pinned, _previous)
				changed = true
			if n == Model.LIMIT:
				_due = -1
	if _due >= 0 and now >= _due:
		if _current.is_empty():
			_started = now
		_pair = Pair.new()
		_pair.version = version
		_pair.index = _current.size()
		_pair.knowledge = _knowledge.duplicate(true)
		_pair.plan = _plan.duplicate(true)
		_pair.pinned = {} if invalid_baseline else pinned.duplicate(true)
		_task = WorkerThreadPool.add_task(_pair.run, false, "M1 forecast")
		if _task < 0:
			_due = -1
			failed = true
			return true
	return changed


func close() -> void:
	_restart(-1)
	_plan = {}
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
