@tool
extends RefCounted

const Record = preload("res://core/offline/board_record.gd")
const Board = preload("map_board.gd")
const Clock = Board.Profiles.Solo.World
const LIMIT := 3
const MAX_GENERATION := 9007199254740991

var _result := {}
var result: Dictionary:
	get: return _job.result.duplicate(true) if _job != null else _result
var _published := {}
var _job: Board
var _input: Dictionary
var _state: Dictionary
var _pending := {}
var _pins := {}
var _history := []
var _closed := {}
var _used := 0
var _restoring := false
var _replacements := [0,0,0,0,0,0]
var _office_origin := 4
var _hidden := []
var _revision := 0
var revision: int:
	get: return _revision


static func cost(level: int, trust: int, used: int) -> int:
	return 0 if trust == 100 and used == 0 else 20*level


func _init(input: Dictionary, state: Dictionary) -> void:
	_input = input.duplicate(true)
	_state = state.duplicate(true)
	_job = Board.new(_input,_state)


func current() -> Dictionary:
	return _published.duplicate(true)


func snapshot() -> Dictionary:
	return {"generation":_input.generation,"minute":_state.minute,"wallet":_state.profile.gold,
		"used":_used,"history":_history.duplicate(true)}


func _valid_time(now: int) -> bool:
	return not _pins.is_empty() and now >= _state.minute and now < 9999*Clock.DAY \
		and _input.generation < MAX_GENERATION


func terms(trust: int, now: int) -> Dictionary:
	if trust < 0 or trust > 100 or not _valid_time(now):
		return {"code":"BAD_REQUEST"}
	var used := _used if Clock.at(now).day == Clock.at(_state.minute).day else 0
	return {"code":"OK","used":used,"cost":cost(_state.profile.level,trust,used)}


## Numer opublikowanej tablicy jest warunkiem wykonania operacji.
func manual(expected: int, now: int, trust: int, keep := -1) -> String:
	if keep < -1:
		return "BAD_REQUEST"
	return _start(expected,now,trust,keep,"")


func closed(expected: int, now: int, contract: String) -> String:
	contract = contract.strip_edges()
	if contract.is_empty():
		return "BAD_REQUEST"
	if _closed.has(contract):
		return "ALREADY_CLOSED"
	return _start(expected,now,0,-1,contract)


func _start(expected: int, now: int, trust: int, keep: int, contract: String) -> String:
	if _job != null or _pins.is_empty() or expected != _input.generation:
		return "STALE_BOARD"
	var quote := terms(trust,now)
	if quote.code != "OK":
		return quote.code
	if keep >= 0 and (trust < 80 or not _pins.has(keep)):
		return "INVALID_KEEP"
	var used: int = quote.used
	var fee := 0
	var retained := {}
	if contract.is_empty():
		if used >= LIMIT:
			return "REFRESH_LIMIT"
		fee = quote.cost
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
	_revision += 1
	_job = Board.new(input,state,retained)
	return "SEARCHING"


func cancel() -> void:
	if _job != null:
		_revision += 1
		_result = current() if not _published.is_empty() else {"code":"CANCELLED"}
	_pending = {}
	_job = null


func progress() -> Array:
	if _job == null:
		return []
	return [_job.position(),_job.slots.size(),_job.attempts]


## Widok może zmienić własną kopię wyniku. Ponowienie korzysta tylko z prywatnych danych.
func advance() -> void:
	if _job == null:
		return
	_job.advance()
	if _job.result.code == "SEARCHING":
		return
	_result = _job.result
	if _result.code == "BOARD_READY":
		var slots := _job.slots
		if slots.is_empty() or _result.cards.size() != slots.size():
			_result = {"code":"BAD_REQUEST","cards":[]}
		else:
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
	_replacements = _job.replacements.duplicate()
	_office_origin = _job.office_origin
	_hidden = _job.hidden.duplicate(true)
	_published = _result.duplicate(true)
	_pins.clear()
	var layouts := []
	for card: Dictionary in _result.cards:
		var map: Dictionary = card.selection.candidate.world.map
		_pins[card.slot] = {"role":card.role,"request":card.request.duplicate(),
			"attempt":map.attempt,"signature":map.signature}
		layouts.append(map.signature)
	if _restoring:
		_restoring = false
		_history.back().layouts = layouts
		return
	_history.append({"generation":_input.generation,"minute":_state.minute,"paid":fee,
		"automatic":automatic,"layouts":layouts})
	if _history.size() > 10:
		_history.pop_front()


## W v2 szerokie numery generacji zapisujemy dziesiętnie poza zakresem liczb czytnika.
func checkpoint(owner: String) -> Dictionary:
	if _job != null or _published.is_empty():
		return {}
	var cards := []
	for card: Dictionary in _published.cards:
		var pin: Dictionary = _pins[card.slot]
		cards.append({"slot":card.slot,"role":card.role,"k":card.k,"family":card.family,
			"generation":str(card.request.generation),"signature":pin.signature,"attempt":pin.attempt,
			"quest_seed":card.selection.quest_seed,"price":card.price.duplicate(true),
			"storm":card.storm,"method":card.method,"variant":card.selection.variant})
	var history := _history.duplicate(true)
	for row: Dictionary in history:
		row.generation = str(row.generation)
	var board := {"format":1,"owner":owner,"version":versions(),"catalog":_published.cards[0].selection.data_id,
		"seed":_input.profile_seed,"office":_input.office_ii,"generation":str(_input.generation),
		"duration":_input.deadline_min-_state.minute,"minute":_state.minute,"used":_used,
		"accepted":_state.get("billing",{}).get("accepted_random",0),"closed":_closed.duplicate(),
		"history":history,"cards":cards}
	if not _hidden.is_empty():
		board.hidden = _hidden.duplicate(true)
	if _replacements.max() > 0:
		board.replacements = _replacements.duplicate()
	if board.office:
		board.office_origin = _office_origin
	return board


static func versions() -> String:
	return "/".join([Board.VERSION,Board.Candidate.VERSION,Board.Maps.VERSION,Board.Profiles.Access.Trials.VERSION])


## Przeliczenie profilu nie zużywa odświeżenia. Sprawdź ziarna przed wymianą.
func restore(record: Dictionary) -> void:
	var pins := {}
	var counters: Array = record.get("replacements",[0,0,0,0,0,0])
	var office: int = record.get("office_origin",5 if record.cards.size() == 6 else 4)
	if not Record.valid_roles(record):
		_revision += 1
		_job = null
		_result = {"code":"INVALID_KEEP","cards":[]}
		return
	_restore_history(record)
	for card: Dictionary in record.cards + record.get("hidden",[]):
		var request := {"slot":card.slot,"generation":card.generation.to_int(),"profile_seed":record.seed,
			"deadline_min":_input.deadline_min,"family":card.family,"k":card.k,"allow_scout":true}
		var origin: int = card.slot
		if record.office and card.slot >= 4:
			origin = office if card.role == "office_bonus" else 9-office
			if origin != card.slot:
				request.origin = origin
		if counters[origin] > 0:
			request.replacement = counters[origin]
		if Board.Candidate.quest_seed(request) != card.quest_seed or Board.Candidate._variant(card.family) != card.variant:
			_job = null
			_result = {"code":"INVALID_KEEP","cards":[]}
			return
		pins[origin] = {"role":card.role,"request":request,"signature":card.signature,"attempt":card.attempt}
	_restoring = true
	_job = Board.new(_input,_state,pins,true,record)


func _restore_history(record: Dictionary) -> void:
	_revision += 1
	_history = record.history.duplicate(true)
	for row: Dictionary in _history:
		row.generation = row.generation.to_int()
	_closed = record.closed.duplicate()
	_used = record.used if Clock.at(record.minute).day == Clock.at(_state.minute).day else 0



func after_closure(record: Dictionary, id: String) -> void:
	_restore_history(record)
	_closed[id] = true
	# Starsza próba podpisana na granicy licznika. Zaktualizuj ostatni
	# wpis bez przekroczenia zakresu i bez duplikatu numeru generacji.
	if record.generation.to_int() == MAX_GENERATION:
		_restoring = true
		_history.back().minute = _state.minute
	_pending = {"input":_input,"state":_state,"fee":0,"used":_used,"contract":id}


func profile_snapshot() -> Dictionary:
	return _state.duplicate(true)
