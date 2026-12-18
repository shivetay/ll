@tool
extends RefCounted

const Level = preload("level.gd")
const Reader = Level.Reader
const LIMIT := 80
var root := "user://levels"
var data := Level.template()
var selection := {"tab": 0, "row": 0, "cell": [0, 1], "guard": 0}
var undo_stack := []
var redo_stack := []
var bases := {}
var dirty := false
var issues := []
var results := {}


func _snapshot() -> Array:
	return [data.duplicate(true), selection.duplicate(true)]


func _restore(state: Array) -> void:
	data = state[0]
	selection = state[1]
	issues = []
	results = {}
	dirty = true


func change(next: Dictionary, selected: Dictionary = {}) -> void:
	if next == data:
		return
	undo_stack.append(_snapshot())
	if undo_stack.size() > LIMIT:
		undo_stack.pop_front()
	redo_stack.clear()
	_restore([next.duplicate(true), (selection if selected.is_empty() else selected).duplicate(true)])


func undo() -> void:
	if not undo_stack.is_empty():
		redo_stack.append(_snapshot())
		_restore(undo_stack.pop_back())


func redo() -> void:
	if not redo_stack.is_empty():
		undo_stack.append(_snapshot())
		_restore(redo_stack.pop_back())


func paint(cell: Array, tool: String, zone := 0) -> void:
	var next := data.duplicate(true)
	var x: int = cell[0]
	var y: int = cell[1]
	var grid: Array = next.location.grid
	var rows: Array = next.knowledge.visible_rows
	var zones: Array = next.design.zones
	match tool:
		"zone":
			if grid[y][x] != "." or zone >= zones.size():
				return
			for item: Dictionary in zones:
				item.cells.erase(cell)
			zones[zone].cells.append(cell)
		"fog", "show":
			rows[y] = rows[y].left(x) + ("?" if tool == "fog" else grid[y][x]) + rows[y].substr(x + 1)
		"wall", "floor":
			var tile := "#" if tool == "wall" else "."
			grid[y] = grid[y].left(x) + tile + grid[y].substr(x + 1)
			if rows[y][x] != "?":
				rows[y] = rows[y].left(x) + tile + rows[y].substr(x + 1)
			if tile == "#":
				for item: Dictionary in zones:
					item.cells.erase(cell)
	var focus := selection.duplicate(true)
	focus.cell = cell
	change(next, focus)


func validate() -> bool:
	issues = Level.validate(data)
	results = {}
	if issues.is_empty():
		results = Level.simulate(data)
		if results.is_empty():
			issues.append({"path": "/plan", "code": "SIMULATION"})
	return issues.is_empty()


func path(name: String, draft: bool) -> String:
	if RegEx.create_from_string("^[a-zA-Z0-9_-]{1,48}$").search(name) == null:
		return ""
	return root.path_join(name + (".draft.json" if draft else ".json"))


func _read(file: String) -> String:
	var stream := FileAccess.open(file, FileAccess.READ)
	if stream == null or stream.get_length() > Reader.MAX_BYTES:
		return ""
	var bytes := stream.get_buffer(stream.get_length())
	var text := bytes.get_string_from_utf8()
	return text if bytes == text.to_utf8_buffer() else ""


func _fail(code: String) -> bool:
	issues = [{"path": "/", "code": code}]
	results = {}
	return false


func open(name: String, draft: bool) -> bool:
	var file := path(name, draft)
	if file == "":
		return _fail("NAME")
	var text := _read(file)
	var reader := Reader.new()
	var candidate: Variant = reader.read(text)
	issues = reader.errors
	if issues.is_empty():
		issues = Level.shape(candidate) if draft else Level.validate(candidate) if candidate is Dictionary else [{"path": "/", "code": "TYPE"}]
	if not issues.is_empty():
		return false
	data = candidate
	bases[file] = text.sha256_text()
	selection = {"tab": 0, "row": 0, "cell": [0, 1], "guard": 0}
	undo_stack.clear()
	redo_stack.clear()
	results = {}
	dirty = false
	return true


func _write(file: String, text: String) -> bool:
	var temp := file + ".tmp"
	var stream := FileAccess.open(temp, FileAccess.WRITE)
	if stream == null:
		return false
	stream.store_string(text)
	stream.close()
	if _read(temp) != text:
		return false
	return DirAccess.rename_absolute(temp, file) == OK


## Niezmienny manifest według SHA. Podmiana JSON jest ostatnim krokiem publikacji.
func save(name: String, draft: bool) -> bool:
	var file := path(name, draft)
	if file == "":
		return _fail("NAME")
	if FileAccess.file_exists(file):
		var disk := _read(file)
		if disk.is_empty() or disk.sha256_text() != bases.get(file, ""):
			return _fail("EXTERNAL_CHANGE")
	elif bases.has(file):
		return _fail("EXTERNAL_CHANGE")
	issues = Level.shape(data)
	if not issues.is_empty() or (not draft and not validate()):
		return false
	var text := JSON.stringify(data, "", true) + "\n"
	if text.to_utf8_buffer().size() > Reader.MAX_BYTES:
		return _fail("SIZE_LIMIT")
	if DirAccess.make_dir_recursive_absolute(root) != OK:
		return _fail("WRITE")
	var sha := text.sha256_text()
	if not draft:
		var manifest := {"schema": data.schema, "design": data.design.version, "sha256": sha,
			"dependencies": {"sim": data.sim, "content": data.content}, "results": results}
		if not _write(root.path_join(sha + ".manifest.json"), JSON.stringify(manifest) + "\n"):
			return _fail("WRITE")
	if not _write(file, text):
		return _fail("WRITE")
	bases[file] = sha
	dirty = false
	return true
