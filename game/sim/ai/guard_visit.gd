@tool
extends RefCounted

const Grid = preload("res://sim/map/grid_path.gd")
const Schedule = preload("guard_schedule.gd")
const Memory = preload("guard_memory.gd")
const Senses = preload("guard_senses.gd")

const OFF_MAP := Vector2i(-1, -1)
var schedule := Schedule.new()
var tick := 0
var positions := {}
var memory := {}
var _rows: Array
var _walking := {}
var _inbox := {}
var _finish: int
var _inspection := {}
var _direction := {}
var busy := {}
var storm := false


## Poza poznanym odcinkiem model nie ma pozycji, wzroku ani słuchu warty.
func prepare_model(view: RefCounted, start: int) -> void:
	_rows = view.rows.duplicate()
	_finish = view.window[1]
	schedule.start_min = start
	schedule.seconds = view.rules.move
	if not view.rules.has("observed"):
		return
	schedule.custom = view.rules.get("routes", [])
	var change: int = view.rules.get("handover", Schedule.Patrol.boundary(start))
	var first := Schedule.Patrol.watch_index(start, 0) if schedule.custom.is_empty() else 0
	schedule.shifts = {"first": [0, change], "second": [change, _finish]}
	schedule.watches = {"first": first, "second": 1 - first}
	schedule.points = view.points.duplicate(true)
	for id: String in schedule.shifts:
		schedule.routes[id] = [OFF_MAP]
		var at: int = schedule.shifts[id][0]
		positions[id] = schedule.planned_cell(id, at)
		_direction[id] = schedule.planned_facing(id, at)
		memory[id] = Memory.new()
		_walking[id] = 0


func prepare(data: Dictionary, jitter := false, patrols: Dictionary = {}) -> Error:
	var result := schedule.prepare(data, jitter, patrols)
	if result != OK:
		return result
	_rows = data.location.grid.duplicate()
	_finish = data.contract.window_s[1]
	for id: String in schedule.shifts:
		positions[id] = schedule.routes[id][0]
		if schedule.watches.has(id):
			var start: int = schedule.shifts[id][0]
			positions[id] = schedule.planned_cell(id, start)
			_direction[id] = schedule.planned_facing(id, start)
		memory[id] = Memory.new()
		_walking[id] = 0
	return OK


@warning_ignore("integer_division")
func _index(id: String) -> int:
	return _walking[id] / schedule.seconds


func _facing(id: String) -> Vector2i:
	if _direction.has(id):
		return _direction[id]
	var path: Array = schedule.routes[id]
	var index := _index(id)
	if index + 1 < path.size():
		return path[index + 1] - path[index]
	if index > 0:
		return path[index] - path[index - 1]
	return Vector2i.DOWN


## Zatwierdź ruch poprzedniej sekundy przed zmianą warty.
func _move(id: String, changes: Array) -> void:
	if schedule.watches.has(id):
		if tick % schedule.seconds != 0 or busy.get(id, false) or _inspection.has(id) or memory[id].state != "Routine":
			return
		var goal := schedule.planned_cell(id, tick)
		if positions[id] == OFF_MAP or goal == OFF_MAP:
			positions[id] = goal
			_direction[id] = schedule.planned_facing(id, tick)
			return
		if positions[id] == goal:
			_direction[id] = schedule.planned_facing(id, tick)
			return
		## Po przerwaniu obchodu strażnik nadrabia drogę po jednym polu.
		var leg := Grid.find(_rows, positions[id], goal, schedule.seconds)
		if leg.size() > 1:
			_direction[id] = schedule.planned_facing(id, tick) if leg[1] == goal else leg[1] - positions[id]
			positions[id] = leg[1]
			changes.append([0, id, 0, {"cell": [leg[1].x, leg[1].y], "reason": "patrol"}])
		return
	var path: Array = schedule.routes[id]
	if memory[id].state != "Routine" or _index(id) + 1 >= path.size():
		return
	_walking[id] += 1
	if _walking[id] % schedule.seconds == 0:
		var cell: Vector2i = path[_index(id)]
		positions[id] = cell
		changes.append([0, id, 0, {"cell": [cell.x, cell.y], "reason": "patrol"}])


func _observe(id: String, event: Dictionary, background: int) -> Dictionary:
	if positions[id] == OFF_MAP:
		return {}
	var kind: String = event.kind
	if kind not in ["noise", "weak", "conflict", "violation"]:
		return {}
	var cell: Vector2i = event.cell
	var sense := "hearing"
	var person := ""
	if kind == "noise":
		if not Senses.hears(_rows, positions[id], cell, event.volume, background, storm):
			return {}
	else:
		sense = Senses.sight(_rows, positions[id], _facing(id), cell, storm)
		if sense.is_empty():
			return {}
		person = event.get("person", "")
	return {"kind": kind, "cell": [cell.x, cell.y], "source": id, "sense": sense,
		"person": person, "origin_id": String(event.origin_id), "observed_at": tick,
		"recipient": String(event.get("recipient", ""))}


## Zgłoszenie przekazuje tylko miejsce i pierwotną przyczynę. Nie rozsyłaj kopii dalej.
func _send(observation: Dictionary) -> void:
	var recipient: String = observation.get("recipient", "")
	if recipient == observation.source or not memory.has(recipient):
		return
	if not _inbox.has(recipient):
		_inbox[recipient] = []
	_inbox[recipient].append({"origin_id": observation.origin_id, "source": observation.source,
		"kind": "report", "sense": "message", "person": "", "cell": observation.cell.duplicate(),
		"observed_at": observation.observed_at})


## N22 otrzymuje wyłącznie miejsce i czas wcześniejszej obserwacji.
func receive(fact: Dictionary) -> bool:
	if fact.observed_at >= tick:
		return false
	var active := schedule.active(tick)
	if active.is_empty() or positions[active[0]] == OFF_MAP:
		return false
	var message := fact.duplicate(true)
	message.recipient = active[0]
	_send(message)
	return true


## Zadanie N22 ma cel stały. Relacja nie aktualizuje pozycji złodzieja.
func assign_inspections(changes: Array) -> void:
	for change: Array in changes:
		var id: String = change[1]
		for fact: Dictionary in change[3].observations:
			## Priorytet bodźca ogranicza wynik S, nie przydział sprawdzenia miejsca.
			if fact.kind != "report" and not fact.origin_id.begins_with("dog_"):
				continue
			if fact.kind != "report" and _inspection.has(id):
				continue
			var goal := Vector2i(fact.cell[0], fact.cell[1])
			if _inspection.has(id) and _inspection[id].goal == goal:
				continue
			_inspection[id] = {"goal": goal, "next": fact.tick + schedule.seconds}


func inspect_place(id: String, busy: bool, changes: Array) -> void:
	if not _inspection.has(id):
		return
	if busy or id not in schedule.active(tick - 1):
		_inspection.erase(id)
		return
	var task: Dictionary = _inspection[id]
	if tick < task.next:
		return
	var path := Grid.find(_rows, positions[id], task.goal, schedule.seconds)
	if path.size() > 1:
		_direction[id] = path[1] - positions[id]
		positions[id] = path[1]
		changes.append([2, id, 0, {"cell": [path[1].x, path[1].y], "reason": "investigate_place"}])
		task.next = tick + schedule.seconds
	if path.size() <= 2:
		_inspection.erase(id)


## Przy spadku stanu inny, równoczesny bodziec może dotyczyć osobnej sprawy.
static func _reason(before: String, after: String) -> String:
	if before == "Alert" and after != "Alert":
		return "lost_confirmation"
	if (before == "Investigate" and after == "Suspicious") or (after == "Routine" and before != after):
		return "decay"
	return "stimulus"


## Zwraca prywatne zmiany do VisitClock.record w fazach 1, 3 i 4.
func advance(events: Array, background := 0) -> Dictionary:
	if tick >= _finish:
		return {}
	var phases := {1: [], 3: [], 4: []}
	for id: String in schedule.active(tick - 1):
		_move(id, phases[1])
	var active := schedule.active(tick)
	var pending := _inbox
	_inbox = {}
	var world := {"active": active, "time": schedule.local_time(tick)}
	if tick == 0:
		world["choice"] = schedule.choice.duplicate(true)
	phases[3].append([0, "schedule", 0, world])
	for id: String in active:
		var received: Array = pending.get(id, [])
		if not received.is_empty():
			phases[3].append([1, id, 0, {"received": received.duplicate(true)}])
		var observed := received.duplicate()
		for event: Dictionary in events:
			var fact := _observe(id, event, background)
			if not fact.is_empty():
				observed.append(fact)
		var mind: Memory = memory[id]
		var before := mind.state
		var history := mind.apply(tick, observed)
		for fact: Dictionary in history:
			_send(fact)
		if not history.is_empty() or before != mind.state:
			var change := {"before": before, "state": mind.state, "observations": history,
				"reason": _reason(before, mind.state)}
			phases[4].append([0, id, 0, change])
	tick += 1
	return phases
