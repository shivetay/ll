@tool
extends RefCounted

const Rules = preload("res://data/security.gd")
const Grid = preload("res://sim/map/grid_path.gd")
const Senses = preload("guard_senses.gd")
const Guards = preload("guard_visit.gd")

var level := 0
var t2 := -1
var gates := false
var events := []
var discoveries := []
var traps := {}
var lock_version := 1
var _pending := {}
var _chase := {}
var _triggered := {}
var _rows := []
var _light := Vector2i(-1, -1)


## Tylko wykonanie otrzymuje nieodkryte instancje.
func setup(location: Dictionary) -> void:
	_rows = location.grid
	for item: Dictionary in location.objects:
		var pair: Array = location.points[item.point]
		var cell := Vector2i(pair[0], pair[1])
		match item.kind:
			"trap": traps[item.id] = cell
			"light": _light = cell
			"lock": lock_version = item.id.trim_prefix("lock_").to_int()


func log_event(tick: int, kind: String, volume := 0) -> void:
	events.append({"tick": tick, "kind": kind, "level": level, "volume": volume})


func raise_to(tick: int, value: int) -> void:
	if value <= level:
		return
	level = value
	if level >= 2 and t2 < 0:
		t2 = tick
	log_event(tick, "ALARM")


## Terminy są sprawdzane przed zatwierdzeniem ukończonego wyjścia.
func advance(tick: int, end: int, guards: Guards = null, disabled := false) -> void:
	for id: String in _pending.keys():
		if disabled or (guards != null and id not in guards.schedule.active(tick)):
			_pending.erase(id)
		elif tick >= _pending[id].due:
			var report: Dictionary = _pending[id]
			_pending.erase(id)
			log_event(tick, "REPORTED")
			raise_to(tick, 2)
			_start_chase(tick, id, report.goal, report.last)
	if tick == end:
		log_event(tick, "OVERTIME")
		log_event(tick, "SEEN")
		raise_to(tick, 2)
	if t2 < 0:
		return
	if not gates and tick >= t2 + Rules.GATES:
		gates = true
		log_event(tick, "GATE_CLOSED")
	if tick >= t2 + Rules.ROUNDUP:
		raise_to(tick, 3)


## M1 ma jedne drzwi. Kolejne progi zastępują rytm poprzedniego.
static func cadence(vigilance: int) -> int:
	return [0,60,30,20][clampi(vigilance/25,0,3)]


func inspect_door(tick: int, vigilance: int, opened: bool, disabled: bool) -> void:
	if not opened or disabled or tick <= 0 or vigilance < 25 or level > 0:
		return
	if tick % cadence(vigilance) == 0:
		raise_to(tick,1)


func closed(method: String) -> bool:
	return level == 3 or (gates and method != "vertical")


func boundary(tick: int, end: int, caught: bool, method: String) -> String:
	if caught or tick >= end + Rules.GRACE:
		return "CAUGHT"
	if method != "" and closed(method):
		return "GATE_CLOSED"
	return ""


func lit(cell: Vector2i, dark: bool) -> bool:
	return level == 3 or (not dark and cell == _light)


func trigger(tick: int, id: String, known: bool) -> int:
	if _triggered.has(id):
		return 0
	_triggered[id] = true
	if not known:
		discoveries.append(id)
	var volume := Rules.WIRE if id == "wire" else Rules.BELL
	log_event(tick, id.to_upper(), volume)
	if not known:
		events.back()["cause"] = "unknown_info"
	if id == "tile":
		log_event(tick, "REPORTED")
	raise_to(tick, 1 if id == "wire" else 2)
	return volume


func occupied(id: String) -> bool:
	return _pending.has(id) or _chase.has(id)


func detect(tick: int, id: String, cell: Vector2i) -> void:
	if _chase.has(id):
		return
	if _pending.has(id):
		_pending[id].goal = cell
		_pending[id].last = tick
		return
	log_event(tick, "SEEN")
	raise_to(tick, 1)
	if level < 2:
		_pending[id] = {"due": tick + Rules.REPORT_DELAY, "goal": cell, "last": tick}
		return
	_start_chase(tick, id, cell, tick)


func _start_chase(tick: int, id: String, cell: Vector2i, observed: int) -> void:
	_chase[id] = {"goal": cell, "since": tick, "last": observed}
	log_event(tick, "CHASE")


## Dla szybkiego biegu porównaj wszystkie przebyte odcinki w tym samym tiku.
static func contact(previous: Vector2i, current: Vector2i, path: Array) -> bool:
	if path.is_empty():
		return false
	if current == path.back():
		return true
	for i in range(1, path.size()):
		if previous == path[i] and current == path[i - 1]:
			return true
		if previous == current and current == path[i]:
			return true
	return false


## Cel to ostatnia zaobserwowana pozycja. Alarm nie przekazuje pozycji innym wartom.
func pursue(tick: int, guards: Guards, path: Array, hidden: bool, disabled: bool, changes: Array) -> bool:
	var caught := false
	## Ruch z przedziału [t−1, t) należy do kończącej się warty.
	var active := guards.schedule.active(tick - 1)
	for id: String in _chase.keys():
		var chase: Dictionary = _chase[id]
		if tick <= chase.since:
			continue
		if id not in active or disabled:
			_chase.erase(id)
			continue
		var previous: Vector2i = guards.positions[id]
		var current := previous
		var target: Vector2i = path.back()
		var facing: Vector2i = chase.goal - previous
		if facing == Vector2i.ZERO:
			facing = Vector2i.DOWN
		if not hidden and not Senses.sight(_rows, previous, facing, target, guards.storm).is_empty():
			chase.goal = target
			chase.last = tick
		if tick - chase.last > 300:
			_chase.erase(id)
			continue
		var interval := guards.schedule.seconds if level < 3 else maxi(1, guards.schedule.seconds / 2)
		if (tick - chase.since) % interval == 0:
			var route := Grid.find(_rows, previous, chase.goal, interval)
			if route.size() > 1:
				current = route[1]
				guards.positions[id] = current
				changes.append([2, id, 0, {"cell": [current.x, current.y], "reason": "chase"}])
		if contact(previous, current, path):
			caught = true
	if caught:
		log_event(tick, "CONTACT")
	return caught
