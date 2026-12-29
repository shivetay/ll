@tool
extends RefCounted

const Technical = preload("technical_settlement.gd")
const Signed = preload("signed_visit.gd")
const Session = preload("board_session.gd")
const Store = preload("res://core/offline/store.gd")
const Record = Store.BoardRecord
const CALENDAR_END := 9999 * Session.Clock.DAY
const VISIT_MINUTES := Session.Clock.DAY + 720
var calendar_closed := false
var store: Store
var _session: Session
var session: Session:
	get: return _session
var active := {}
var execution := {}
var reserve := {}
var _base := {}
var _operation := ""
var _error := OK
var _revision := 0


func _init(profile: Store) -> void:
	store = profile


func _load() -> Error:
	if not _operation.is_empty():
		return ERR_BUSY
	var status := store.reload_current()
	if status != OK:
		return status
	var state: Dictionary = store.data.state
	if not state.has("hero") or not is_same(state.get("trained"),true):
		return ERR_UNAUTHORIZED
	reserve = {}
	calendar_closed = false
	_error = OK
	_base = store.token()
	active = {}
	execution = {}
	_session = null
	return OK


func _start(operation: String) -> void:
	_revision = session.revision
	_operation = operation


func begin(input: Dictionary) -> Error:
	var status := _load()
	if status != OK:
		return status
	if store.data.state.has("board"):
		return ERR_ALREADY_EXISTS
	_session = Session.new(input,store.data.state)
	_start("open")
	return OK


func resume() -> Error:
	var status := _load()
	if status != OK:
		return status
	var state: Dictionary = store.data.state
	if not state.has("board"):
		return ERR_DOES_NOT_EXIST
	var b: Dictionary = state.board
	if b.has("active"):
		return _read_active(b.active)
	if Signed.technical(store.path) and not fits_calendar(state.minute) \
			and b.closed.has(state.get("billing",{}).get("last_theft","")):
		calendar_closed = true
		return OK
	if b.version != Session.versions() or b.catalog != Session.Board.Candidate.catalog_id():
		return ERR_UNAVAILABLE
	_session = Session.new({"generation":b.generation.to_int(),"profile_seed":b.seed,
		"office_ii":b.office,"deadline_min":state.minute+b.duration},state)
	session.restore(b)
	_start("resume")
	return OK


func _read_active(saved: Dictionary) -> Error:
	var world: Variant = Marshalls.base64_to_variant(saved.world,false)
	if not world is Dictionary or not world.get("map") is Dictionary or world.map.get("signature") != saved.offer.signature \
			or world.map.get("family") != saved.offer.family or world.map.get("k") != saved.offer.k \
			or world.map.get("attempt") != saved.offer.attempt or world.get("day") != saved.entry/1440+1:
		return ERR_FILE_CORRUPT
	if Signed.technical(store.path):
		var status := Signed.restore(store.data.ledger,saved,execution,world)
		if status != OK:
			return status
	active = saved.duplicate(true)
	active.world = world
	return OK


func _ready() -> bool:
	return _operation.is_empty() and session != null and session.result.get("code") == "BOARD_READY" \
		and store.token() == _base and store.reload_current() == OK and not Record.active(store.data.state) \
		and session.revision == _revision and session.snapshot().generation == store.data.state.board.generation.to_int()


func refresh(expected: int, trust: int, keep := -1) -> Error:
	if not _ready():
		return ERR_BUSY
	if session.manual(expected,store.data.state.minute,trust,keep) != "SEARCHING":
		return ERR_INVALID_PARAMETER
	_start("refresh")
	return OK


func advance() -> void:
	if _operation.is_empty():
		return
	session.advance()
	if session.result.code == "SEARCHING":
		return
	var operation := _operation
	_operation = ""
	_error = _complete(operation)
	if _error != OK:
		_session = null


func finish() -> Error:
	while not _operation.is_empty():
		advance()
	return _error


func _complete(operation: String) -> Error:
	if store.token() != _base or store.reload_current() != OK:
		return ERR_BUSY
	if session.revision == _revision and session.result.code == "RESERVE_REQUIRED":
		reserve = session.result.reserve.duplicate(true)
		return ERR_UNAVAILABLE
	if session.revision != _revision or session.result.code != "BOARD_READY":
		return ERR_INVALID_DATA
	var b := session.checkpoint(store.id)
	var next := store.snapshot()
	if operation == "close":
		next.state = session.profile_snapshot()
	elif operation == "resume":
		var old: Dictionary = next.state.board
		if b.cards == old.cards:
			return OK
		## Przeliczenie dotyczy ostatniej publikacji, a nie dzisiejszego limitu.
		b.minute = old.minute
		b.used = old.used
	elif operation == "refresh" and b.generation.to_int() != next.state.board.generation.to_int()+1:
		return ERR_INVALID_DATA
	next.state.board = b
	next.state.profile.gold = session.snapshot().wallet
	var status := _commit(next,operation,b.generation)
	if status == OK:
		active = {}
		execution = {}
	return status


func _commit(next: Dictionary, operation: String, key: String) -> Error:
	var request := {"kind":"board/"+operation,"base":_base,"key":key}
	var status := store.commit(next.ledger.seq+1,request,next,{"key":key})
	if status == OK:
		_base = store.token()
	return status


static func fits_calendar(minute: int) -> bool:
	return minute < CALENDAR_END-VISIT_MINUTES


## Tylko zweryfikowany zestaw z tej samej rewizji profilu.
func accept(index: int) -> Error:
	if not _ready():
		return ERR_BUSY
	var next := store.snapshot()
	var s: Dictionary = next.state
	if Store.Player.Contract.active(s) or store.m1_reserved() or next.visits.phase in ["intent","committed_hidden"]:
		return ERR_ALREADY_IN_USE
	if Signed.technical(store.path) and not fits_calendar(s.minute):
		return ERR_UNAVAILABLE
	if s.board.generation.to_int() >= Session.MAX_GENERATION:
		return ERR_UNAVAILABLE
	var board := session.checkpoint(store.id)
	board.minute = s.board.minute
	if index < 0 or index >= board.cards.size() or s.minute > Session.Clock.MAX_MINUTE-board.duration:
		return ERR_INVALID_PARAMETER
	var card: Dictionary = board.cards[index]
	var selected: Dictionary = session.current().cards[index]
	var world: Dictionary = selected.selection.candidate.world
	var encoded := Marshalls.variant_to_base64(world,false)
	if encoded.is_empty() or Marshalls.base64_to_variant(encoded,false) != world:
		return ERR_INVALID_DATA
	var id := store.id+"/"+str(next.ledger.seq+1)
	var protected := Store.Billing.protected_offer(true,board.accepted)
	board.accepted += 1
	if not s.has("billing"):
		s.billing = {"entries":{},"minutes":0,"losses":0}
	s.billing.accepted_random = board.accepted
	board.active = {"entry":selected.selection.candidate.comparison.player.start_min,"id":id,"slot":index,"stage":"theft","offer":card.duplicate(true),
		"start":s.minute,"deadline":s.minute+board.duration,"protected":protected,
		"world":encoded,"digest":encoded.sha256_text()}
	s.board = board
	var status := _commit(next,"accept",id)
	if status == OK:
		_session = null
		return _read_active(board.active)
	return status


## Powtórzenie zwraca opublikowany raport, bez drugiej symulacji i rewizji.
func execute_preview(id: String) -> Error:
	if not Signed.technical(store.path):
		return ERR_UNAUTHORIZED
	if not _operation.is_empty() or store.token() != _base or store.reload_current() != OK:
		return ERR_BUSY
	var next := store.snapshot()
	if not Record.active(next.state) or next.state.board.active.id != id:
		return ERR_INVALID_PARAMETER
	var saved: Dictionary = next.state.board.active
	var status := _read_active(saved)
	if status != OK or not execution.is_empty():
		return status
	var report := Signed.resolve(next.state,active.world)
	if report.is_empty() or not Signed.valid_report(saved,report,active.world):
		return ERR_UNAVAILABLE
	var receipt := {"signed_visit":id,"report":report,"checksum":Store.Disk.hash_of([saved,report])}
	status = store.commit(next.ledger.seq+1,Signed.request(id),next,receipt)
	if status == OK:
		_base = store.token()
		return _read_active(store.data.state.board.active)
	return status


## Próbę bez wykonania można nadal zamknąć bez rozliczenia.
func close_preview(id: String) -> Error:
	if not _operation.is_empty() or store.token() != _base or store.reload_current() != OK:
		return ERR_BUSY
	var next := store.snapshot()
	var s: Dictionary = next.state
	if not Record.active(s) or s.board.active.id != id:
		return ERR_INVALID_PARAMETER
	var b: Dictionary = s.board
	if Signed.technical(store.path):
		var status := _read_active(b.active)
		if status != OK:
			return status
		if not execution.is_empty():
			if not Technical.apply(s,execution):
				return ERR_INVALID_DATA
			if not fits_calendar(s.minute):
				return _close_calendar(next,id)
	var generation := mini(b.generation.to_int()+1,Session.MAX_GENERATION)
	_session = Session.new({"generation":generation,"profile_seed":b.seed,
		"office_ii":b.office,"deadline_min":s.minute+b.duration},s)
	session.after_closure(b,id)
	_start("close")
	return OK


## Ostatni bilans i zamknięcie w tej samej rewizji, bez losowania poza kalendarzem.
func _close_calendar(next: Dictionary, id: String) -> Error:
	var b: Dictionary = next.state.board
	b.erase("active")
	b.closed[id] = true
	# Archiwalna tablica musi zachować spójność licznika ochrony v2.
	for card: Dictionary in b.cards + b.get("hidden",[]):
		card.price.protected = Store.Billing.protected_offer(true,b.accepted)
	var status := _commit(next,"close",id)
	if status == OK:
		active = {}
		execution = {}
		_session = null
		calendar_closed = true
		_error = OK
	return status


func use_preview(source: Session, index: int) -> Error:
	var status := _load()
	if status != OK:
		return status
	if not store.data.state.has("board") or store.data.state.board != source.checkpoint(store.id) \
			or Session.Board.Profiles.snapshot(source.profile_snapshot()) != Session.Board.Profiles.snapshot(store.data.state):
		return ERR_INVALID_DATA
	_session = source
	_revision = source.revision
	return accept(index)
