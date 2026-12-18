@tool
extends RefCounted

const Profile = preload("res://data/courtyard.gd")
const Memory = preload("guard_memory.gd")
const Senses = preload("guard_senses.gd")
const Grid = preload("res://sim/map/grid_path.gd")
var memory := Memory.new()
var cell: Vector2i
var activity := ""
var service := {}
var arrivals := {}
var _person: Dictionary
var _location: Dictionary
var _until := 0
var _next_move := 0
var _block := -1


func _init(person: Dictionary, location: Dictionary) -> void:
	_person = person
	_location = location
	cell = _point(person.blocks[0][1])
	advance(0)


func _point(id: String) -> Vector2i:
	var pair: Array = _location.points[id]
	return Vector2i(pair[0], pair[1])


func reserve(participant: String, node: String) -> bool:
	if _person.role != "N20" or activity != "service" or not service.is_empty() \
			or participant.is_empty() or node.is_empty():
		return false
	service = {"participant": participant, "node": node, "station": _person.blocks[_block][1]}
	return true


func interrupt(tick: int, duration: int) -> void:
	service.clear()
	activity = "interrupted"
	_until = maxi(_until, tick + duration)


func advance(tick: int) -> void:
	if tick < _until:
		return
	var current := 0
	for i in _person.blocks.size():
		if _person.blocks[i][0] <= tick:
			current = i
	if current != _block or activity == "interrupted":
		service.clear()
		_block = current
		_next_move = tick + Profile.WALK
	var block: Array = _person.blocks[current]
	var target := _point(block[1])
	if cell != target and tick >= _next_move:
		var path := Grid.find(_location.grid, cell, target, Profile.WALK)
		if path.size() > 1:
			cell = path[1]
		_next_move = tick + Profile.WALK
	activity = block[2] if cell == target else "walk"


## Zeznanie wymaga własnej obserwacji. Grafik nie potwierdza obecności.
func observe(tick: int, events: Array) -> Dictionary:
	var facts := []
	for event: Dictionary in events:
		if event.kind not in ["violation", "arrival"] or activity == "interrupted":
			continue
		var point: Vector2i = event.cell
		var sense := Senses.sight(_location.grid, cell, _person.facing, point)
		if sense.is_empty():
			continue
		if event.kind == "arrival":
			if _person.role != "N23" or activity != "check":
				continue
			if event.person in Profile.GUEST_LIST:
				arrivals[event.person] = tick
				continue
		facts.append({"origin_id": event.origin_id, "source": _person.id, "kind": "violation",
			"cell": [point.x, point.y], "person": event.get("person", ""), "sense": sense, "observed_at": tick})
	for fact: Dictionary in memory.apply(tick, facts):
		if fact.applied:
			interrupt(tick, Profile.WALK)
			return fact
	return {}


func snapshot() -> Dictionary:
	return {"role": _person.role, "archetype": _person.archetype, "cell": [cell.x, cell.y], "activity": activity,
		"gesture": {"work": "sweep", "service": "write", "talk": "speak", "check": "watch"}.get(activity, "idle"),
		"service": service.duplicate(), "arrivals": arrivals.duplicate()}
