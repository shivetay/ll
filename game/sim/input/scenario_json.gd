@tool
extends RefCounted

## Ścisły podzbiór JSON dla M0.1. Zwykły JSON.parse traci powtórzone klucze
## i zamienia liczby na float. Silnik dekoduje tu tylko literały tekstowe.
const MAX_BYTES := 256 * 1024
const MAX_DEPTH := 16

var errors: Array[Dictionary] = []
var _text: String
var _pos := 0
var _quoted := RegEx.create_from_string(r'"(?:[^"\\\x00-\x1f]++|\\(?:["\\/bfnrt]|u[0-9A-Fa-f]{4}))*+"')


static func pointer(path: String, key: String) -> String:
	return path + "/" + key.replace("~", "~0").replace("/", "~1")


func read(source: String, limit := MAX_BYTES) -> Variant:
	if source.length() > limit or source.to_utf8_buffer().size() > limit:
		return _fail("", "SIZE_LIMIT", "%d KiB" % (limit / 1024))
	_text = source
	var result: Variant = _value("", 0)
	if errors.is_empty() and _peek() != "":
		return _fail("")
	return result


func _fail(path: String, code := "INVALID_JSON", expected := "JSON") -> Variant:
	errors.append({"path": path, "code": code, "expected": expected})
	return null


func _peek() -> String:
	while _pos < _text.length() and _text[_pos] in " \t\r\n":
		_pos += 1
	return _text[_pos] if _pos < _text.length() else ""


func _string(path: String) -> Variant:
	var token := _quoted.search(_text, _pos)
	if token == null or token.get_start() != _pos:
		return _fail(path)
	_pos = token.get_end()
	var reader := JSON.new()
	if reader.parse(token.get_string()) != OK:
		return _fail(path)
	return reader.data


func _value(path: String, depth: int) -> Variant:
	var first := _peek()
	if first == '"':
		return _string(path)
	if first in ["[", "{"]:
		if depth >= MAX_DEPTH:
			return _fail(path, "DEPTH_LIMIT", "16")
		return _container(path, depth + 1, first == "{")
	for literal: String in ["true", "false", "null"]:
		if _text.substr(_pos, literal.length()) == literal:
			_pos += literal.length()
			return JSON.parse_string(literal)
	var start := _pos
	if first == "-":
		_pos += 1
	var digits := _pos
	while _pos < _text.length() and _text[_pos] in "0123456789":
		_pos += 1
	if digits == _pos or (_pos - digits > 1 and _text[digits] == "0"):
		return _fail(path)
	if _pos - digits > 10:
		return _fail(path, "RANGE_N", "int32")
	if _pos < _text.length() and _text[_pos] in ".eE":
		return _fail(path, "TYPE", "integer")
	return int(_text.substr(start, _pos - start))


func _container(path: String, depth: int, object: bool) -> Variant:
	_pos += 1
	var end := "}" if object else "]"
	var result: Variant = {} if object else []
	if _peek() == end:
		_pos += 1
		return result
	while errors.is_empty():
		if object:
			if _peek() != '"':
				return _fail(path)
			var key: Variant = _string(path)
			if key == null:
				return null
			var child := pointer(path, key)
			if result.has(key):
				return _fail(child, "DUPLICATE_KEY", "unique key")
			if _peek() != ":":
				return _fail(child)
			_pos += 1
			result[key] = _value(child, depth)
		else:
			result.append(_value(path + "/" + str(result.size()), depth))
		if not errors.is_empty():
			return null
		var separator := _peek()
		_pos += 1
		if separator == end:
			return result
		if separator != ",":
			return _fail(path)
	return null
