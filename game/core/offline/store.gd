@tool
extends RefCounted

const BoardRecord = preload("board_record.gd")
const OfferRun = preload("offer_run.gd")
const Publication = preload("board_publication.gd")
const Billing = preload("res://meta/settlement.gd")
const Player = preload("res://meta/player.gd")
const Signature = preload("signature_run.gd")
const Summary = preload("visit_summary.gd")
const Disk = preload("disk.gd")
const Profile = preload("res://core/profile.gd")
const PARTS := ["state", "visits", "ledger"]
const OFFER_SCHEMA := 6
const VERSION := {"content": "m0.1", "generator": 1, "sim": 1}
var disk := Disk.new()
var id: String
var generation: int
var path: String
var _index_file: String
var _slot: int
var rev := 0
var data := {}
var receipt := {}
var can_restore := false
var restore_rev := 0
var restore_phase := ""
var cut := ""
var _current := {}
var _blocked := false


func _init(root: String, entry: Dictionary) -> void:
	_index_file = root + "/index.json"
	_slot = entry.slot
	id = entry.profile_id
	generation = entry.generation
	path = root.path_join("profiles").path_join(id)


func token() -> Dictionary:
	return {"profile_id": id, "generation": generation, "rev": rev, "manifest": Disk.hash_of(_current)}


## Odsłonięcie zapisuje wizytę w osobnym obiekcie. Widoki zachowują poprzedni
## stan do czasu zapisu salda. Journey.resume wczyta dane z tej rewizji.
func stage_reveal():
	var staged := new(_index_file.get_base_dir(),{"slot":_slot,"profile_id":id,"generation":generation})
	staged._current = _current.duplicate(true)
	staged.rev = rev
	staged.cut = cut
	staged._blocked = _blocked
	return staged


func snapshot() -> Dictionary:
	var copy := data.duplicate(true)
	copy.base = token()
	return copy


## Przed wykonaniem zamiaru odśwież także dziennik, z którego korzysta commit.
func reload_current() -> Error:
	if _blocked or not _live() or disk.read(path + "/current.json") != _current:
		return ERR_BUSY
	var published := _load(_current)
	if published.is_empty():
		return ERR_FILE_CORRUPT
	data = published
	return OK


func create(profile: Dictionary) -> Error:
	var state := {"profile": profile, "minute": 960, "fatigue": 0,
		"identity": "technical" if profile == Profile.initial() else "incomplete",
		"ranks": [0,0,0,0,0,0,0,0,0], "trained": false, "draft": {}, "knowledge": {}}
	var visits := {"phase": "draft", "attempt": 0, "history": [], "traces": []}
	var ledger := {"seq": 0, "ops": {}, "rights": {}}
	return _publish({"state": state, "visits": visits, "ledger": ledger}, "")


func _valid(value: Dictionary, legacy_board := false, legacy_run := false) -> bool:
	for key: String in PARTS:
		if not value.get(key) is Dictionary:
			return false
	var state: Dictionary = value.state
	var visits: Dictionary = value.visits
	var ledger: Dictionary = value.ledger
	if not _valid_visits(visits):
		return false
	if state.has("storm"):
		var storm: Variant = state.storm
		if not state.has("recon") or not storm is Dictionary or not storm.get("owner") is String \
				or storm.owner.length() != 32 or not storm.owner.is_valid_hex_number() or storm.get("tier") not in [3,4,5]:
			return false
		if visits.get("phase") != "draft" and (not visits.get("player") is Dictionary \
				or visits.player.get("id") != storm.owner or visits.player.get("storm") != storm.tier):
			return false
		if visits.phase == "committed_hidden" and visits.pending.report.get("player") != visits.player:
			return false
		if visits.phase == "revealed":
			var report: Dictionary = visits.history.back().report
			## Próba nie ma podsumowania rozliczeń. Tożsamość pozostaje w visits.player.
			if not is_same(visits.get("dry"),report.dry):
				return false
			if (not report.dry or report.has("player")) and report.get("player") != visits.player:
				return false
		if state.has("parent_visit"):
			var n: int = visits.history.size() - (2 if visits.phase == "revealed" else 1)
			if n < 0:
				return false
			var first: Dictionary = visits.history[n].report.get("player",{})
			if first.get("id") != storm.owner or first.get("storm") != storm.tier:
				return false
	elif visits.get("phase") != "draft" and visits.get("player") is Dictionary and visits.player.has("storm"):
		return false
	if state.has("read_reports"):
		if not state.read_reports is Dictionary:
			return false
		for key: Variant in state.read_reports:
			if not key is String or state.read_reports[key] != true:
				return false
	if visits.has("duration_s"):
		if visits.get("phase") not in ["intent", "committed_hidden"] or visits.get("dry") != false \
				or not state.get("recon") is Dictionary or not state.get("draft") is Dictionary \
				or not state.draft.get("bag") is Dictionary or not state.draft.bag.get("gold") is int \
				or visits.get("reserved") != [state.draft.bag] or not state.get("scenario") is Dictionary \
				or visits.get("seed") != state.scenario.get("seed"):
			return false
	return not Profile.validated(state.get("profile")).is_empty() \
		and state.get("minute") is int and state.minute >= 0 and state.get("fatigue") is int \
		and state.get("identity") in ["technical", "incomplete", "confirmed"] \
		and state.get("ranks") is Array and state.ranks.size() == 9 \
		and state.ranks.all(func(rank: Variant) -> bool: return rank is int and rank >= 0 and rank <= 6) \
		and Billing.valid(state) and Player.valid(state) and Signature.valid(state,id) and BoardRecord.valid(state,id,legacy_board) \
		and Publication.valid_prices(state) and OfferRun.valid_pending(state,legacy_run) \
		and state.get("draft") is Dictionary and state.get("knowledge") is Dictionary \
		and ledger.get("seq") is int and ledger.seq >= 0 \
		and ledger.get("ops") is Dictionary and ledger.get("rights") is Dictionary \
		and OfferRun.valid_archive(state,ledger.ops)


func _valid_visits(visits: Dictionary) -> bool:
	if visits.get("phase") not in ["draft", "intent", "committed_hidden", "revealed"] \
			or not visits.get("history") is Array or visits.get("attempt") != visits.history.size() \
			or not visits.get("traces") is Array or visits.traces.size() > 10:
		return false
	if visits.has("player") and not Player.valid_frozen(visits.player):
		return false
	if visits.has("summary_version") and (visits.summary_version != 1 or not visits.has("duration_s")):
		return false
	for entry: Variant in visits.history:
		if not Summary.valid(entry):
			return false
	for hash: Variant in visits.traces:
		if not hash is String or hash.length() != 64 or not hash.is_valid_hex_number():
			return false
	if visits.phase == "draft":
		return true
	if not visits.get("op_id") is int or visits.get("id") != "%s-%d-%d" % [id, generation, visits.op_id]:
		return false
	if visits.has("duration_s") and (not visits.duration_s is int or visits.duration_s < 30 or visits.duration_s > 180):
		return false
	if visits.phase == "committed_hidden":
		var pending: Variant = visits.get("pending")
		return visits.has("duration_s") and visits.get("dry") == false and not visits.traces.is_empty() \
			and Summary.valid(pending) and pending.get("id") == visits.id and pending.get("trace") == visits.traces.back() \
			and pending.get("report") is Dictionary and pending.report.get("attempt") == visits.attempt + 1 \
			and pending.report.get("dry") == false and pending.report.get("tick") is int \
			and pending.report.get("code") is String and pending.report.get("track") is Array \
			and pending.report.get("timeline") is Array and pending.report.get("planned") is Array \
			and pending.report.get("return_min") is int and pending.report.get("fatigue") is int \
			and pending.report.get("kit") is Dictionary and pending.report.kit.get("gold") is int
	if visits.phase == "intent":
		return visits.get("dry") is bool and visits.get("seed") is String
	if visits.history.is_empty() or visits.traces.is_empty():
		return false
	var last: Variant = visits.history.back()
	return last is Dictionary and last.get("id") == visits.id and last.get("trace") == visits.traces.back() \
		and last.get("report") is Dictionary and last.report.get("attempt") == visits.attempt \
		and last.report.get("code") is String and last.report.get("timeline") is Array \
		and last.report.get("planned") is Array and last.report.get("track") is Array


func _load(manifest: Dictionary) -> Dictionary:
	if manifest.get("profile_id") != id or manifest.get("generation") != generation \
			or not manifest.get("rev") is int or manifest.rev < 1 \
			or not manifest.get("files") is Dictionary:
		return {}
	if manifest.get("offer_schema",1) not in [1,2,3,4,5,OFFER_SCHEMA]:
		return {}
	var value := {}
	for key: String in PARTS:
		var meta: Variant = manifest.files.get(key)
		if not meta is Dictionary:
			return {}
		var file := path.path_join("%d/%s.json" % [manifest.rev, key])
		var raw := disk.text(file)
		if raw.sha256_text() != meta.get("sha256") or raw.to_utf8_buffer().size() != meta.get("size"):
			return {}
		var part := disk.decode(raw, false)
		if part.get("rev") != manifest.rev or part.get("profile_id") != id \
				or part.get("generation") != generation or not part.has(key):
			return {}
		value[key] = part[key]
	if value.state is Dictionary and value.state.has("route") and manifest.get("offer_schema") not in [2,3,4,5,OFFER_SCHEMA]:
		return {}
	# Starsze wersje nie mogą odtworzyć dowodu dla nieistniejącego w nich typu.
	if manifest.get("offer_schema",1) < 6 and value.state is Dictionary and value.state.get("board") is Dictionary:
		var cards: Variant = value.state.board.get("cards")
		var hidden: Variant = value.state.board.get("hidden",[])
		if not cards is Array or not hidden is Array or value.state.has("lot_mask"):
			return {}
		var allowed := ["theft","recovery"] if manifest.get("offer_schema") == 5 else ["theft"]
		for card: Variant in cards+hidden:
			if not card is Dictionary or not card.get("price") is Dictionary or card.price.get("kind") not in allowed:
				return {}
	if value.state is Dictionary and not manifest.has("offer_schema"):
		BoardRecord.repair_risk(value.state)
		OfferRun.upgrade_archive(value.state)
	if manifest.get("offer_schema",1) < 4 and value.state is Dictionary and value.state.has("board"):
		var legacy_board: bool = manifest.get("offer_schema",1) < 3
		if not _valid(value,legacy_board,true):
			return {}
		if legacy_board and not OfferRun.upgrade_items(value.state):
			return {}
		OfferRun.upgrade_run(value.state)
	if not _valid(value) or manifest.get("op_seq") != value.ledger.seq \
			or manifest.get("previous_rev") != manifest.rev - 1 or value.ledger.seq != manifest.rev - 1:
		return {}
	if value.ledger.ops.size() != value.ledger.seq:
		return {}
	for i in range(1, value.ledger.seq + 1):
		var op: Variant = value.ledger.ops.get(str(i))
		if not op is Dictionary or not op.get("hash") is String or not op.get("result") is Dictionary:
			return {}
	if value.visits.phase != "draft" and value.state.draft.is_empty():
		return {}
	return value


func open(confirm := false) -> Error:
	var manifest := disk.read(path + "/current.json")
	if disk.error not in [OK, ERR_FILE_CORRUPT, ERR_FILE_NOT_FOUND]:
		return disk.error
	if manifest.get("offer_schema",1) not in [1,2,3,4,5,OFFER_SCHEMA]:
		return ERR_UNAVAILABLE
	if not manifest.is_empty():
		for key: String in VERSION:
			if manifest.get(key) != VERSION[key]:
				return ERR_UNAVAILABLE
	var value := _load(manifest)
	if value.is_empty():
		manifest = disk.read(path + "/previous.json")
		value = _load(manifest)
		if value.is_empty():
			return ERR_FILE_CORRUPT
		can_restore = true
		restore_rev = manifest.rev
		restore_phase = value.visits.phase
	for key: String in VERSION:
		if manifest.get(key) != VERSION[key]:
			can_restore = false
			return ERR_UNAVAILABLE
	if can_restore:
		if not confirm:
			return ERR_FILE_CORRUPT
		var restore := disk.replace(path + "/current.json", JSON.stringify(Disk.seal(manifest)))
		if restore != OK:
			return restore
		if disk.read(path + "/current.json") != manifest:
			return ERR_BUSY
		can_restore = false
	_current = manifest
	rev = manifest.rev
	data = value
	return OK


## Z polecenia odtwarzamy całą dozwoloną zmianę. Store nie ufa kopii
## przesłanej przez ekran, nawet jeśli sama w sobie jest poprawnym zapisem.
func _route_only(request: Dictionary, next: Dictionary) -> bool:
	var s: Dictionary = data.state
	if not BoardRecord.active(s) or s.has("theft") or not s.board.version.begins_with("player-") \
			or s.minute > OfferRun.last_start(s.board.active) or request.get("base") != token() \
			or request.get("id") != s.board.active.id or not request.get("entry") is Array \
			or not request.get("via") is Array or request.size() != 5:
		return false
	var expected := data.duplicate()
	expected.state = s.duplicate()
	if request.entry.is_empty() and request.via.is_empty():
		expected.state.erase("route")
	else:
		expected.state.route = {"id":request.id,"entry":request.entry,"via":request.via}
	return expected == next and s.get("route") != next.state.get("route")


## Dla ponowienia liczy się treść polecenia, a nie ponownie obliczony wynik.
func commit(seq: int, request: Dictionary, value: Dictionary, result: Dictionary, trace := "") -> Error:
	receipt = {}
	if _blocked or rev == 0 or not _live():
		return ERR_BUSY
	## Ponowienie może przyjść ze starszej rewizji, ale tylko z tego samego profilu.
	var base: Variant = value.get("base", {})
	if not value.is_empty() and (not base is Dictionary or base.get("profile_id") != id \
			or base.get("generation") != generation):
		return ERR_INVALID_DATA
	var key := str(seq)
	var digest := Disk.hash_of(request)
	if data.ledger.ops.has(key):
		var prior: Dictionary = data.ledger.ops[key]
		if prior.hash != digest:
			return ERR_ALREADY_EXISTS
		receipt = prior.result.duplicate(true)
		return OK
	if base.get("rev") != rev or base.get("manifest") != Disk.hash_of(_current):
		return ERR_INVALID_DATA
	var next := value.duplicate(true)
	next.erase("base")
	if not trace.is_empty():
		if not next.get("visits") is Dictionary or not next.visits.get("traces") is Array:
			return ERR_INVALID_DATA
		next.visits.traces.append(trace.sha256_text())
		if next.visits.traces.size() > 10:
			next.visits.traces.pop_front()
	if seq != data.ledger.seq + 1 or not _valid(next) or next.ledger.seq != data.ledger.seq:
		return ERR_INVALID_DATA
	if not OfferRun.valid_transition(data.state,next.state):
		return ERR_INVALID_DATA
	if request.get("kind") == "board/lot":
		var s: Dictionary = data.state
		if not trace.is_empty() or not result.is_empty() or s.has("theft") or request.size() != 4 \
				or request.get("base") != token() or not OfferRun.valid_choice(s,request.get("mask")) \
				or request.get("id") != s.board.active.id or s.minute > OfferRun.last_start(s.board.active) \
				or request.mask == s.get("lot_mask",0):
			return ERR_INVALID_DATA
		var expected := data.duplicate()
		expected.state = s.duplicate()
		if request.mask == 0:
			expected.state.erase("lot_mask")
		else:
			expected.state.lot_mask = request.mask
		if expected != next:
			return ERR_INVALID_DATA
	elif data.state.get("lot_mask") != next.state.get("lot_mask") and request.get("kind") != "board/close":
		return ERR_INVALID_DATA
	if request.get("kind") == "board/route":
		if not trace.is_empty() or not result.is_empty() or not _route_only(request,next):
			return ERR_INVALID_DATA
	elif data.state.get("route") != next.state.get("route") and request.get("kind") != "board/close":
		return ERR_INVALID_DATA
	if data.state.has("theft"):
		if request.get("kind") == "board/close":
			if request.get("reason") != "visit" or OfferRun.Clock.left(data.state.theft) > 0:
				return ERR_BUSY
		elif next.state.get("theft") != data.state.theft:
			return ERR_INVALID_DATA
	elif next.state.has("theft") and request.get("kind") != "board/launch":
		return ERR_INVALID_DATA
	if BoardRecord.active(data.state):
		var frozen: Dictionary = data.state.board.active
		if request.get("kind") == "board/close":
			if BoardRecord.active(next.state) or not next.state.get("board",{}).get("closed",{}).has(frozen.id):
				return ERR_INVALID_DATA
		elif next.state.get("board",{}).get("active") != frozen:
			return ERR_INVALID_DATA
		elif Publication.due(next.state):
			var closing := Publication.close(next.state,id)
			if closing != OK:
				return closing
			if not _valid(next):
				return ERR_INVALID_DATA
	## Tylko przyjęcie nowej oferty może zmienić właściciela lub próg pomocy.
	if next.state.has("storm") and next.state.storm != data.state.get("storm"):
		if data.state.has("storm") and data.visits.phase != "revealed":
			return ERR_INVALID_DATA
		var token_value: Variant = request.get("owner")
		if request.get("kind") != "storm" or not token_value is Dictionary \
				or token_value.get("profile_id") != next.state.storm.owner or request.get("tier") != next.state.storm.tier:
			return ERR_INVALID_DATA
	next.ledger.ops = data.ledger.ops.duplicate(true)
	next.ledger.ops[key] = {"hash": digest, "result": result.duplicate(true)}
	if data.state.has("theft") and not next.state.has("theft"):
		var contract: String = data.state.theft.id
		next.ledger.ops[key].theft_id = contract
		next.ledger.ops[key].theft_hash = next.state.billing.entries[contract].sha256
	next.ledger.seq = seq
	var status := _publish(next, trace)
	if status == OK:
		receipt = result.duplicate(true)
	return status


func _live() -> bool:
	var index := disk.read(_index_file)
	if not index.get("slots") is Array or index.slots.size() != 3:
		return false
	var entry: Variant = index.slots[_slot]
	return entry is Dictionary and entry.get("status") == "live" \
		and entry.get("generation") == generation and entry.get("profile_id") == id


func _publish(next: Dictionary, trace: String) -> Error:
	if cut == "before":
		return ERR_FILE_CANT_WRITE
	if rev > 0:
		if disk.read(path + "/current.json") != _current or _load(_current).is_empty():
			return ERR_BUSY
	var number := rev + 1
	var manifest := VERSION.duplicate()
	if next.state.has("board") and next.state.board.version.begins_with("player-"):
		manifest.offer_schema = OFFER_SCHEMA
	manifest.merge({"schema": 2, "profile_id": id, "generation": generation, "rev": number,
		"previous_rev": rev, "op_seq": next.ledger.seq, "files": {}})
	if not trace.is_empty():
		var trace_file := path + "/traces/" + trace.sha256_text() + ".json"
		if disk.text(trace_file) != trace and disk.replace(trace_file, trace) != OK:
			return ERR_FILE_CANT_WRITE
	for key: String in PARTS:
		var part := {"profile_id": id, "generation": generation, "rev": number}
		part[key] = next[key]
		var raw := JSON.stringify(part)
		var file := path.path_join("%d/%s.json" % [number, key])
		if disk.replace(file, raw) != OK or cut == key:
			return ERR_FILE_CANT_WRITE
		manifest.files[key] = {"size": raw.to_utf8_buffer().size(), "sha256": raw.sha256_text()}
	var temp := path + "/current.tmp"
	if disk.stage(temp, JSON.stringify(Disk.seal(manifest))) != OK or cut == "manifest":
		return ERR_FILE_CANT_WRITE
	if disk.read(temp) != manifest or _load(manifest) != next:
		return ERR_INVALID_DATA
	if rev > 0:
		var backup := disk.replace(path + "/previous.json", JSON.stringify(Disk.seal(_current)))
		if backup != OK or cut == "previous":
			return ERR_FILE_CANT_WRITE
	var swap := DirAccess.rename_absolute(temp, path + "/current.json")
	if swap != OK:
		return swap
	_blocked = true
	if cut == "current" or disk.read(path + "/current.json") != manifest \
			or _load(manifest) != next or cut == "response":
		return ERR_BUSY
	_cleanup(next.visits.traces)
	_current = manifest
	rev = number
	data = next
	_blocked = false
	return OK


func _cleanup(traces: Array) -> void:
	if rev == 0 or disk.read(path + "/previous.json") != _current or _load(_current).is_empty():
		return
	for folder in DirAccess.get_directories_at(path):
		if folder.is_valid_int() and folder.to_int() < rev:
			Disk.purge(path.path_join(folder))
	if DirAccess.dir_exists_absolute(path + "/traces"):
		for file in DirAccess.get_files_at(path + "/traces"):
			var hash := file.get_basename()
			if hash not in traces and hash not in data.visits.traces:
				DirAccess.remove_absolute(path + "/traces/" + file)


## Prawo powstaje we wcześniejszej rewizji. Ekran odbioru nie podaje kwoty.
func claim(seq: int, right_id: String) -> Error:
	var request := {"claim": right_id}
	if data.ledger.ops.has(str(seq)):
		return commit(seq, request, {}, {})
	var next := snapshot()
	var right: Variant = next.ledger.rights.get(right_id)
	if not right is Dictionary or not right.get("gold") is int or right.gold < 0:
		return ERR_INVALID_DATA
	if right.get("claimed") != false:
		return ERR_ALREADY_IN_USE
	right.claimed = true
	next.state.profile.gold += right.gold
	return commit(seq, request, next, {"gold": next.state.profile.gold})


## Drugi slot M1 jest niezależny. Przy odczycie nie tworzymy ani nie naprawiamy jego plików.
func m1_reserved() -> bool:
	var root := _index_file.get_base_dir().get_base_dir().path_join("recon/v2")
	var file := root.path_join("index.json")
	if not FileAccess.file_exists(file):
		return FileAccess.file_exists(file+".bak") or DirAccess.dir_exists_absolute(root.path_join("profiles"))
	var index := disk.read(file)
	if not index.get("slots") is Array or index.slots.size() != 3:
		return true
	var entry: Variant = index.slots[0]
	if not entry is Dictionary or entry.get("status") != "live" or entry.get("slot") != 0 \
			or not entry.get("profile_id") is String or entry.profile_id.length() != 32 \
			or not entry.profile_id.is_valid_hex_number() or not entry.get("generation") is int:
		return true
	var other := new(root,entry)
	if other.open() != OK:
		return true
	var v: Dictionary = other.data.visits
	var s: Dictionary = other.data.state
	if v.phase in ["intent","committed_hidden"]:
		return true
	if v.phase == "draft" and s.get("storm",{}).get("owner") == id:
		return true
	if not s.has("parent_visit") and (v.phase != "revealed" or v.dry):
		return false
	if v.history.is_empty():
		return true
	var last: Dictionary = v.history.back()
	return not last.get("abandoned",false) and last.report.get("contract") == "ACTIVE" \
		and last.report.get("player",{}).get("id",id) == id
