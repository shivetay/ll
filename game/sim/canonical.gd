extends RefCounted

## Pusty wynik oznacza typ niedozwolony w śladzie.
static func encode(value: Variant) -> String:
	match typeof(value):
		TYPE_NIL:
			return "null"
		TYPE_INT, TYPE_BOOL:
			return str(value)
		TYPE_STRING:
			return _quote(value)
		TYPE_ARRAY, TYPE_DICTIONARY:
			var parts := PackedStringArray()
			if value is Dictionary:
				var keys: Array = value.keys()
				for key in keys:
					if not key is String:
						return ""
				keys.sort()
				for key: String in keys:
					var item := encode(value[key])
					if item.is_empty():
						return ""
					parts.append(_quote(key) + ":" + item)
				return "{" + ",".join(parts) + "}"
			for element in value:
				var item := encode(element)
				if item.is_empty():
					return ""
				parts.append(item)
			return "[" + ",".join(parts) + "]"
	return ""


static func _quote(value: String) -> String:
	var result := '"'
	for ch: String in value:
		if ch in ['"', "\\"]:
			result += "\\" + ch
		elif ch.unicode_at(0) < 32:
			result += "\\u%04x" % ch.unicode_at(0)
		else:
			result += ch
	return result + '"'
