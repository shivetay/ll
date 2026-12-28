@tool
extends RefCounted

const Board = preload("map_board.gd")
const Clock = Board.Profiles.Solo.World
const LIMIT := 3

var result := {}
var _published := {}
var _job: Board
var _input: Dictionary
var _state: Dictionary
var _pending := {}
var _pins := {}
var _history := []
var _closed := {}
var _used := 0


static func cost(level: int, trust: int, used: int) -> int:
	return 0 if trust == 100 and used == 0 else 20*level


func _init(input: Dictionary, state: Dictionary) -> void:
	_input = input.duplicate(true)
	_state = state.duplicate(true)
	_job = Board.new(_input,_state)
	result = _job.result


func current() -> Dictionary:
	return _published.duplicate(true)


func snapshot() -> Dictionary:
	return {"generation":_input.generation,"minute":_state.minute,"wallet":_state.profile.gold,
		"used":_used,"history":_history.duplicate(true)}


func _count(now: int) -> int:
	return _used if Clock.at(now).day == Clock.at(_state.minute).day else 0


func terms(trust: int, now: int) -> Dictionary:
	var used := _count(now)
	return {"used":used,"cost":cost(_state.profile.level,trust,used)}


## Numer opublikowanej tablicy jest warunkiem wykonania operacji.
func manual(expected: int, now: int, trust: int, keep := -1) -> String:
	if trust < 0 or trust > 100 or keep < -1:
		return "BAD_REQUEST"
	if keep >= 0 and (trust < 80 or not _pins.has(keep)):
		return "INVALID_KEEP"
	return _start(expected,now,trust,keep,"")


func closed(expected: int, now: int, contract: String) -> String:
	if contract.strip_edges().is_empty():
		return "BAD_REQUEST"
	if _closed.has(contract):
		return "ALREADY_CLOSED"
	return _start(expected,now,0,-1,contract)


func _start(expected: int, now: int, trust: int, keep: int, contract: String) -> String:
	if _job != null or _pins.is_empty() or expected != _input.generation:
		return "STALE_BOARD"
	if now < _state.minute or now >= 9999*Clock.DAY or expected >= 9007199254740991:
		return "BAD_REQUEST"
	var used := _count(now)
	var fee := 0
	var retained := {}
	if contract.is_empty():
		if used >= LIMIT:
			return "REFRESH_LIMIT"
		fee = cost(_state.profile.level,trust,used)
		if fee > _state.profile.gold:
			return "NO_FUNDS"
		used += 1
		if _pins[0].role == "storm":
			retained[0] = _pins[0]
		if keep >= 0:
			retained[keep] = _pins[keep]
	var input := _input.duplicate()
	input.generation += 1
	input.deadline_min += now-_state.minute
	var state := _state.duplicate(true)
	state.minute = now
	state.profile.gold -= fee
	_pending = {"input":input,"state":state,"used":used,"fee":fee,"contract":contract}
	_job = Board.new(input,state,retained)
	result = {"code":"SEARCHING"}
	return "SEARCHING"


func cancel() -> void:
	if _job != null:
		result = current() if not _published.is_empty() else {"code":"CANCELLED"}
	_pending = {}
	_job = null


func progress() -> Array:
	return [_job.position(),_job.slots.size(),_job.attempts]


## Widok może zmienić własną kopię wyniku. Ponowienie korzysta tylko z prywatnych danych.
func advance() -> void:
	if _job == null:
		return
	_job.advance()
	if _job.result.code == "SEARCHING":
		return
	result = _job.result
	if result.code == "BOARD_READY":
		_publish()
	_pending = {}
	_job = null


func _publish() -> void:
	var fee := 0
	var automatic := false
	if not _pending.is_empty():
		_state = _pending.state
		_input = _pending.input
		_used = _pending.used
		fee = _pending.fee
		automatic = not _pending.contract.is_empty()
		if automatic:
			_closed[_pending.contract] = true
	_published = result.duplicate(true)
	_pins.clear()
	var layouts := []
	for card: Dictionary in result.cards:
		var map: Dictionary = card.selection.candidate.world.map
		_pins[card.slot] = {"role":card.role,"request":card.request.duplicate(),
			"attempt":map.attempt,"signature":map.signature}
		layouts.append(map.signature)
	_history.append({"generation":_input.generation,"minute":_state.minute,"paid":fee,
		"automatic":automatic,"layouts":layouts})
	if _history.size() > 10:
		_history.pop_front()
