@tool
extends RefCounted

const Catalog = preload("res://data/actions.gd")
const Reader = preload("scenario_json.gd")
const VERSION := {"schema": 1, "content": "m0.1", "sim": 1}
const FIELDS := {
	"schema": "n", "content": "text", "sim": "n", "seed": "seed",
	"profile": {
		"id": "id", "rev": "positive", "level": "level", "xp": "n", "gold": "n",
		"skill_points": "n", "reputation": "n", "heat": "percent", "fatigue": "percent",
	},
	"world": {"rev": "positive", "minute": "n"},
	"location": {
		"id": "id", "grid": ["text"], "points": "points", "entries": ["id"],
		"exit": "id", "blocked": ["id"],
		"guards": [{"id": "id", "point": "id", "shift": "window"}],
		"objects": [{"id": "id", "point": "id", "kind": "kind"}],
	},
	"contract": {
		"id": "id", "rev": "positive", "location": "id", "state": "state",
		"goal": "id", "deadline_min": "n", "window_s": "window",
	},
	"knowledge": {
		"rev": "positive", "visible_rows": ["text"],
		"facts": [{"id": "id", "target": "id", "source": "source",
			"confidence": "q", "expires_min": "n"}],
	},
	"rules": {"move": "positive", "use": "positive", "take": "positive", "exit": "positive"},
	"plan": {
		"id": "id", "rev": "positive", "profile": "id", "contract": "id",
		"entry": "id", "start_min": "n", "steps": ["step"],
	},
}
const RANGES := {
	"n": [0, 2147483647], "positive": [1, 2147483647],
	"percent": [0, 100], "level": [1, 30], "q": [0, 1000], "seconds": [1, 179],
}
const VALUES := {
	"kind": ["stamp", "goal", "trap", "light", "cover", "lock"], "source": ["client", "rumour"],
	"state": ["active"], "verb": ["move", "wait", "use", "take", "exit"],
}

var cards := false
var errors: Array[Dictionary] = []
var _id := RegEx.create_from_string(r"\A[A-Za-z0-9._-]{1,64}\z")
var _seed := RegEx.create_from_string(r"\A[0-9a-f]{16}\z")


func check(data: Variant) -> void:
	if not data is Dictionary:
		fail("", "TYPE", "Dictionary")
		return
	for key: String in VERSION:
		if not data.has(key):
			fail("/" + key, "MISSING_FIELD", str(VERSION[key]))
		elif typeof(data[key]) != typeof(VERSION[key]) or data[key] != VERSION[key]:
			fail("/" + key, "UNSUPPORTED_" + key.to_upper(), str(VERSION[key]))
	if errors.is_empty():
		if data.get("contract") is Dictionary:
			cards = data.contract.get("id") is String and data.contract.id == "recon" \
				and data.contract.get("window_s") is Array and data.contract.window_s == [0, 1800]
		var fields := FIELDS.duplicate(true)
		if data.has("design"):
			fields["design"] = preload("level_design.gd").FIELDS
		if data.get("location") is Dictionary and data.location.has("security_version"):
			fields.location["security_version"] = "positive"
			if data.location.security_version != 1:
				fail("/location/security_version", "UNSUPPORTED_SECURITY", "1")
		if data.get("location") is Dictionary and data.location.has("patrol_version"):
			fields.location["patrol_version"] = "positive"
			if not cards or data.location.get("security_version") != 1 or data.location.patrol_version != 1:
				fail("/location/patrol_version", "UNSUPPORTED_PATROL", "M1")
		if data.get("location") is Dictionary and data.location.has("courtyard"):
			fields.location["courtyard"] = "positive"
			if not cards or data.location.get("security_version") != 1 or data.location.courtyard != 1:
				fail("/location/courtyard", "UNSUPPORTED_COURTYARD", "M1")
		_check(data, fields, "")


func check_draft(entry: String, start_min: int, steps: Array) -> void:
	_check(entry, "id", "/plan/entry")
	_check(start_min, "n", "/plan/start_min")
	_check(steps, ["step"], "/plan/steps")


func fail(path: String, code: String, expected: String) -> void:
	errors.append({"path": path, "code": code, "expected": expected})


func _check(value: Variant, rule: Variant, path: String) -> void:
	if rule is Dictionary:
		if not value is Dictionary:
			fail(path, "TYPE", "Dictionary")
			return
		for key: String in rule:
			if value.has(key):
				_check(value[key], rule[key], path + "/" + key)
			else:
				fail(path + "/" + key, "MISSING_FIELD", str(rule[key]))
		for key: String in value:
			if not rule.has(key):
				fail(Reader.pointer(path, key), "UNKNOWN_FIELD", "m0.1")
	elif rule is Array:
		if not value is Array:
			fail(path, "TYPE", "Array")
			return
		for i in value.size():
			_check(value[i], rule[0], path + "/" + str(i))
	elif rule == "points":
		if not value is Dictionary:
			fail(path, "TYPE", "Dictionary")
			return
		for key: String in value:
			var child := Reader.pointer(path, key)
			_check(key, "id", child)
			_check(value[key], "point", child)
	elif rule in ["point", "window", "step"]:
		if not value is Array or value.size() != 2:
			fail(path, "TYPE", rule)
		elif rule == "step":
			if cards and value[0] is String:
				var verb: String = value[0]
				if verb == "A01" and value[1] is int:
					_check(value[1], "n", path + "/1")
					return
				if verb not in ["move", "wait", "use", "run"] and not Catalog.ROWS.has(verb):
					fail(path + "/0", "UNKNOWN_VALUE", "M1")
				elif Catalog.ROWS.has(verb) and verb != "A03" and value[1] is String:
					if value[1] == "clock" or value[1] not in Catalog.ROWS[verb][0]:
						fail(path + "/1", "UNKNOWN_VALUE", "M1")
			else:
				_check(value[0], "verb", path + "/0")
			_check(value[1], "seconds" if value[0] is String and value[0] == "wait" else "id", path + "/1")
		else:
			_check(value[0], "n", path + "/0")
			_check(value[1], "n", path + "/1")
			if rule == "window" and value[0] is int and value[1] is int and value[0] >= value[1]:
				fail(path, "EMPTY_WINDOW", "start < end")
	elif RANGES.has(rule):
		var bounds: Array = RANGES[rule]
		if not value is int:
			fail(path, "TYPE", "integer")
		elif value < bounds[0] or value > bounds[1]:
			fail(path, "RANGE_" + rule.to_upper(), str(bounds))
	elif rule == "seed":
		if not value is String or _seed.search(value) == null:
			fail(path, "SEED_FORMAT", "hex16")
	elif not value is String:
		fail(path, "TYPE", "String")
	elif rule == "id" and _id.search(value) == null:
		fail(path, "ID_FORMAT", "ASCII ID")
	elif VALUES.has(rule) and value not in VALUES[rule]:
		fail(path, "UNKNOWN_VALUE", str(VALUES[rule]))
