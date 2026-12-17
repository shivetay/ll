extends RefCounted

const Dog = preload("scent_dog.gd")
const Civilian = preload("civilian.gd")
const Profile = preload("res://data/courtyard.gd")
const Guards = preload("guard_visit.gd")
const Alarm = preload("visit_security.gd")
var dog: Dog
var people := {}
var _pending := []
var _entrance: Vector2i
var _start: int
var _previous := {}


func _init(location: Dictionary, start: int) -> void:
	_start = start
	var point: Array = location.points[Profile.DOG_START]
	dog = Dog.new(location.grid, Vector2i(point[0], point[1]))
	var entry: Array = location.points.south
	_entrance = Vector2i(entry[0], entry[1])
	for person: Dictionary in Profile.PEOPLE:
		people[person.id] = Civilian.new(person, location)


## Zmiany prywatne trafiają do śladu. Raport otrzymuje tylko słyszalne sygnały.
func advance(tick: int, path: Array, signals: Array, loot: bool, guards: Guards, alarm: Alarm,
		available: bool) -> Array:
	var changes := []
	for cell: Vector2i in path:
		dog.mark(cell, tick)
	var wind := Profile.wind(_start, tick)
	if dog.advance(tick, path.back(), wind):
		alarm.log_event(tick, "BARK", Profile.BARK)
		alarm.raise_to(tick, 1)
		signals.append({"origin_id": "dog_%d" % tick, "kind": "noise", "cell": dog.cell, "volume": Profile.BARK})
	if tick % Profile.SAMPLE == 0:
		changes.append([2, "dog", 0, {"cell": [dog.cell.x, dog.cell.y], "tracking": dog.tracking, "wind": wind.x}])
	var delivered := false
	for fact: Dictionary in _pending:
		if available and guards.receive(fact):
			delivered = true
	_pending.clear()
	if delivered:
		alarm.log_event(tick, "REPORTED")
		alarm.raise_to(tick, 2)
	var observations := signals.duplicate()
	if tick == 0 and path.back() == _entrance:
		observations.append({"origin_id": "arrival", "kind": "arrival", "cell": _entrance, "person": "player"})
	if loot:
		observations.append({"origin_id": "ledger", "kind": "violation", "cell": path.back(), "person": "player"})
	for id: String in people:
		var person: Civilian = people[id]
		person.advance(tick)
		var fact := person.observe(tick, observations)
		if not fact.is_empty():
			_pending.append(fact)
			changes.append([3, id, 0, fact])
	_meeting()
	for id: String in people:
		var state: Dictionary = people[id].snapshot()
		if state != _previous.get(id, {}):
			_previous[id] = state
			changes.append([2, id, 0, state])
	if not _pending.is_empty():
		alarm.log_event(tick, "WITNESS")
	return changes


## Rezerwacja obowiązuje tylko podczas rzeczywistej obecności obu osób przy biurku.
func _meeting() -> void:
	var host: Civilian = people[Profile.MEETING.host]
	var guest: Civilian = people[Profile.MEETING.guest]
	if guest.activity == "talk" and guest.cell == host.cell:
		if host.service.is_empty():
			host.reserve(Profile.MEETING.guest, Profile.MEETING.node)
	elif host.service.get("participant") == Profile.MEETING.guest:
		host.service.clear()
