@tool
extends RefCounted

const Reader = preload("res://sim/input/scenario_json.gd")
const LIMIT := 8 * 1024 * 1024
var error: Error = OK


static func hash_of(value: Variant) -> String:
	return JSON.stringify(value).sha256_text()


static func seal(body: Dictionary) -> Dictionary:
	var sealed := body.duplicate()
	sealed.sha256 = hash_of(body)
	return sealed


func text(path: String) -> String:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		error = FileAccess.get_open_error()
		return ""
	if file.get_length() > LIMIT:
		error = ERR_FILE_CORRUPT
		return ""
	var bytes := file.get_buffer(file.get_length())
	file.close()
	var raw := bytes.get_string_from_utf8()
	error = OK if not raw.is_empty() and raw.to_utf8_buffer() == bytes else ERR_FILE_CORRUPT
	return raw


func read(path: String, sealed := true) -> Dictionary:
	var raw := text(path)
	if error != OK:
		return {}
	return decode(raw, sealed)


func decode(raw: String, sealed: bool) -> Dictionary:
	## Nowszy dokument może zawierać typy spoza podzbioru obsługiwanego przez v2.
	if sealed:
		var header := JSON.new()
		if header.parse(raw) == OK and header.data is Dictionary:
			var version: Variant = header.data.get("schema")
			if (version is int or version is float) and version > 2:
				error = ERR_UNAVAILABLE
				return {}
	var body: Variant = Reader.new().read(raw, LIMIT)
	error = ERR_FILE_CORRUPT
	if not body is Dictionary:
		return {}
	if sealed:
		var checksum: Variant = body.get("sha256")
		body.erase("sha256")
		if body.get("schema") != 2 or hash_of(body) != checksum:
			return {}
	error = OK
	return body


## Tylko plik roboczy. Odczyt kontrolny poprzedza publikację.
func stage(path: String, raw: String) -> Error:
	if raw.is_empty() or raw.to_utf8_buffer().size() > LIMIT:
		return ERR_INVALID_DATA
	var result := DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	if result != OK:
		return result
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	var written := file.store_string(raw)
	file.flush()
	result = file.get_error()
	file.close()
	if not written or result != OK or text(path) != raw:
		return ERR_FILE_CANT_WRITE
	return OK


func replace(path: String, raw: String) -> Error:
	var result := stage(path + ".tmp", raw)
	if result != OK:
		return result
	return DirAccess.rename_absolute(path + ".tmp", path)


func rotate(path: String, value: Dictionary) -> Error:
	var raw := JSON.stringify(seal(value))
	var result := stage(path + ".tmp", raw)
	if result != OK:
		return result
	if FileAccess.file_exists(path):
		var old := read(path)
		if error != OK:
			return error
		result = replace(path + ".bak", JSON.stringify(seal(old)))
		if result != OK:
			return result
	result = DirAccess.rename_absolute(path + ".tmp", path)
	if result != OK:
		return result
	return OK if read(path) == value else ERR_BUSY


## Kasuj wyłącznie zawartość katalogów utworzonych przez zapis.
static func purge(path: String) -> Error:
	if not DirAccess.dir_exists_absolute(path):
		return OK
	var dir := DirAccess.open(path)
	if dir == null:
		return DirAccess.get_open_error()
	for name in dir.get_directories():
		if dir.is_link(name) or purge(path.path_join(name)) != OK:
			return ERR_FILE_CANT_WRITE
	for name in dir.get_files():
		if dir.remove(name) != OK:
			return ERR_FILE_CANT_WRITE
	return DirAccess.remove_absolute(path)
