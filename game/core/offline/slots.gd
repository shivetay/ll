@tool
extends RefCounted

const Disk = preload("disk.gd")
const Store = preload("store.gd")
const Save = preload("res://core/save_service.gd")
const Profile = preload("res://core/profile.gd")
var legacy: Save
var root: String
var store: Store
var index := {}
var preferences := {}
var can_restore := false
var restore_rev := 0
var restore_phase := ""
var disk := Disk.new()
var cut := ""


func _init(source: Save, practice := false) -> void:
	## Próbka M1 nie może odziedziczyć ani usunąć profilu v1.
	legacy = null if practice else source
	if source == null:
		root = "user://ll_levels/offer_preview/v2"
		return
	root = source.directory.path_join("recon/v2" if practice else "v2")


## Po utracie odpowiedzi tylko odczyt. open() na katalogu slotów może utworzyć profil.
func committed_store(slot: int, seq: int, request: Dictionary) -> Store:
	var current := disk.read(root + "/index.json")
	if not current.get("slots") is Array or current.slots.size() != 3:
		return null
	var entry: Variant = current.slots[slot]
	if not entry is Dictionary or entry.get("slot") != slot or entry.get("status") != "live" \
			or entry.get("profile_id") != store.id or entry.get("generation") != store.generation:
		return null
	var fresh := Store.new(root, entry)
	if fresh.open() != OK or fresh.rev != seq + 1 \
			or fresh.data.ledger.ops.get(str(seq), {}).get("hash") != Disk.hash_of(request):
		return null
	return fresh


func _index() -> Error:
	var file := root + "/index.json"
	index = disk.read(file)
	if disk.error == ERR_FILE_NOT_FOUND and not FileAccess.file_exists(file + ".bak"):
		## Brak indeksu przy istniejących danych nie oznacza pierwszego startu.
		if DirAccess.dir_exists_absolute(root + "/profiles"):
			return ERR_FILE_CORRUPT
		index = {"schema": 2, "rev": 0, "imported": "", "slots": []}
		for i in 3:
			index.slots.append({"slot": i, "generation": 0, "profile_id": "", "status": "empty"})
		return OK
	if disk.error != OK:
		return ERR_UNAVAILABLE if disk.error == ERR_UNAVAILABLE else ERR_FILE_CORRUPT
	if not index.get("slots") is Array or index.slots.size() != 3 \
			or not index.get("rev") is int or not index.get("imported") is String:
		return ERR_FILE_CORRUPT
	var ids := []
	for i in 3:
		var entry: Variant = index.slots[i]
		if not entry is Dictionary or entry.get("slot") != i or not entry.get("generation") is int \
				or entry.get("status") not in ["empty", "deleted", "live"]:
			return ERR_FILE_CORRUPT
		if entry.status == "empty":
			continue
		var id: Variant = entry.get("profile_id")
		if not id is String or id.length() != 32 or not id.is_valid_hex_number() or id in ids:
			return ERR_FILE_CORRUPT
		ids.append(id)
	## Tylko indeks może wskazać katalog niedokończonej operacji tworzenia.
	if index.has("pending_id"):
		var pending: Variant = index.pending_id
		if not pending is String or pending.length() != 32 or not pending.is_valid_hex_number() \
				or pending in ids:
			return ERR_FILE_CORRUPT
		var folder := root.path_join("profiles").path_join(pending)
		if Disk.purge(folder) != OK:
			return ERR_FILE_CANT_WRITE
		index.erase("pending_id")
		index.rev += 1
		var cleared := disk.rotate(file, index)
		if cleared != OK:
			return cleared
	for entry: Dictionary in index.slots:
		if entry.status == "deleted":
			var result := _clean(entry)
			if result != OK:
				return result
	return OK


func _settings() -> Error:
	var file := root + "/installation.json"
	preferences = disk.read(file)
	if disk.error == ERR_UNAVAILABLE:
		return ERR_UNAVAILABLE
	if disk.error in [ERR_FILE_NOT_FOUND, ERR_FILE_CORRUPT] and FileAccess.file_exists(file + ".bak"):
		preferences = disk.read(file + ".bak")
		if disk.error != OK:
			return disk.error
		## Stara kopia nie przywraca zgody na usługi opcjonalne.
		preferences.privacy = {}
		return disk.replace(file, JSON.stringify(Disk.seal(preferences)))
	if disk.error != OK:
		preferences = {"schema": 2, "language": "", "accessibility": {}, "graphics": {},
			"volume": {}, "privacy": {}, "last_id": ""}
		if disk.error == ERR_FILE_NOT_FOUND:
			return disk.rotate(file, preferences)
		return ERR_FILE_CORRUPT
	return OK


func open(slot: int, confirm := false) -> Error:
	store = null
	can_restore = false
	restore_rev = 0
	restore_phase = ""
	if slot < 0 or slot >= 3:
		return ERR_INVALID_PARAMETER
	var status := _index()
	if status != OK:
		return status
	status = _settings()
	if status != OK:
		return status
	var entry: Dictionary = index.slots[slot]
	if entry.status == "live":
		var active := Store.new(root, entry)
		status = active.open(confirm)
		can_restore = active.can_restore
		restore_rev = active.restore_rev
		restore_phase = active.restore_phase
		if status != OK:
			return status
		# Starszy zapis mógł zachować umowę po terminie.
		if Store.Publication.due(active.data.state):
			var next := active.snapshot()
			var request := {"kind":"board/expire","id":next.state.board.active.id}
			status = active.commit(next.ledger.seq+1,request,next,{})
			if status != OK:
				return status
		store = active
	else:
		status = _create(entry, confirm)
		if status != OK:
			return status
	if preferences.last_id != store.id:
		preferences.last_id = store.id
		return disk.rotate(root + "/installation.json", preferences)
	return OK


func _create(entry: Dictionary, confirm: bool) -> Error:
	var profile := Profile.initial()
	var imported: String = index.imported
	if legacy != null and entry.slot == 0 and index.imported == "" and entry.status == "empty":
		var old := legacy.read_slot()
		if legacy.last_error == OK:
			if legacy.recovered and not confirm:
				can_restore = true
				return ERR_FILE_CORRUPT
			if old.level > 30 or old.skill_points > 40:
				return ERR_INVALID_DATA
			profile = old
			imported = Disk.hash_of(old)
		elif legacy.last_error != ERR_FILE_NOT_FOUND:
			return legacy.last_error
	var id := Crypto.new().generate_random_bytes(16).hex_encode()
	if id.length() != 32 or DirAccess.dir_exists_absolute(root.path_join("profiles").path_join(id)):
		return ERR_CANT_CREATE
	index.pending_id = id
	index.rev += 1
	var reserved := disk.rotate(root + "/index.json", index)
	if reserved != OK:
		return reserved
	entry.generation += 1
	entry.profile_id = id
	entry.status = "live"
	var active := Store.new(root, entry)
	var result := active.create(profile)
	if result != OK or cut == "create":
		return ERR_FILE_CANT_WRITE
	index.erase("pending_id")
	index.imported = imported
	index.rev += 1
	result = disk.rotate(root + "/index.json", index)
	if result == OK:
		store = active
	return result


func erase(slot: int, expected_id: String) -> Error:
	if slot < 0 or slot >= 3 or expected_id.is_empty():
		return ERR_INVALID_PARAMETER
	var status := _index()
	if status != OK:
		return status
	var entry: Dictionary = index.slots[slot]
	if entry.status != "live" or entry.profile_id != expected_id:
		return ERR_INVALID_PARAMETER
	entry.status = "deleted"
	index.rev += 1
	status = disk.rotate(root + "/index.json", index)
	if status != OK:
		return status
	if store != null and store.id == expected_id:
		store = null
	if cut == "deleted":
		return ERR_BUSY
	return _clean(entry)


func _clean(entry: Dictionary) -> Error:
	if legacy != null and entry.slot == 0 and index.imported != "":
		for suffix in ["json", "bak", "tmp"]:
			var file := legacy.directory.path_join("slot_0." + suffix)
			if FileAccess.file_exists(file) and DirAccess.remove_absolute(file) != OK:
				return ERR_FILE_CANT_WRITE
	return Disk.purge(root.path_join("profiles").path_join(entry.profile_id))
