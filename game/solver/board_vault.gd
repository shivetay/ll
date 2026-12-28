@tool
extends RefCounted

const Session = preload("board_session.gd")
const Store = preload("res://core/offline/store.gd")
const Record = Store.BoardRecord
var store: Store
var _session: Session
var session: Session:
	get: return _session
var active := {}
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
	_error = OK
	_base = store.token()
	active = {}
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
	if b.version != Session.versions():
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
	if session.revision != _revision or session.result.code != "BOARD_READY":
		return ERR_INVALID_DATA
	if store.token() != _base or store.reload_current() != OK:
		return ERR_BUSY
	var b := session.checkpoint(store.id)
	var next := store.snapshot()
	if operation == "resume":
		var old: Dictionary = next.state.board
		if b.catalog != old.catalog:
			return ERR_UNAVAILABLE
		for i in mini(b.cards.size(),old.cards.size()):
			var card: Dictionary = b.cards[i]
			var prior: Dictionary = old.cards[i]
			if card.quest_seed != prior.quest_seed or card.variant != prior.variant or card.storm != prior.storm \
					or card.price.reward != prior.price.reward or card.price.protected != prior.price.protected:
				return ERR_INVALID_DATA
		if b.cards.size() == old.cards.size():
			return OK
		# Dopasuj widoczność do H75 bez zmiany daty publikacji i limitu.
		b.minute = old.minute
		b.used = old.used
	elif operation == "refresh" and b.generation.to_int() != next.state.board.generation.to_int()+1:
		return ERR_INVALID_DATA
	next.state.board = b
	next.state.profile.gold = session.snapshot().wallet
	var status := _commit(next,operation,b.generation)
	if status == OK:
		active = {}
	return status


func _commit(next: Dictionary, operation: String, key: String) -> Error:
	var request := {"kind":"board/"+operation,"base":_base,"key":key}
	var status := store.commit(next.ledger.seq+1,request,next,{"key":key})
	if status == OK:
		_base = store.token()
	return status


## Tylko zweryfikowany zestaw z tej samej rewizji profilu.
func accept(index: int) -> Error:
	if not _ready():
		return ERR_BUSY
	var next := store.snapshot()
	var s: Dictionary = next.state
	if Store.Player.Contract.active(s) or store.m1_reserved() or next.visits.phase in ["intent","committed_hidden"]:
		return ERR_ALREADY_IN_USE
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


## Zdarzenie techniczne bez nagrody. Panel autora nie rozlicza skoku.
func close_preview(id: String) -> Error:
	if not _operation.is_empty() or store.token() != _base or store.reload_current() != OK:
		return ERR_BUSY
	var s: Dictionary = store.data.state
	if not Record.active(s) or s.board.active.id != id:
		return ERR_INVALID_PARAMETER
	var b: Dictionary = s.board
	var generation := mini(b.generation.to_int()+1,Session.MAX_GENERATION)
	_session = Session.new({"generation":generation,"profile_seed":b.seed,
		"office_ii":b.office,"deadline_min":s.minute+b.duration},s)
	session.after_closure(b,id)
	_start("close")
	return OK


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
