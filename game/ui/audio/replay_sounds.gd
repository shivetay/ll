extends RefCounted

const ACTION := {"A01": "S20", "A02": "S12", "A03": "S09", "A04": "S01",
	"A05": "S25", "A06": "S07", "A07": "S31", "A08": "S15", "A09": "S16",
	"A10": "S17", "A11": "S04", "A12": "S06", "A13": "S12", "A14": "S09",
	"move": "S09", "run": "S09", "wait": "S20", "use": "S15", "take": "S12", "exit": "S09"}
const INCIDENT := {"BARK": "S29_bark", "WIRE": "S29_trap", "TILE": "S29_trap", "ALARM": "S29_alarm"}
var _last := {}
var _time := 0.0
var _labels := {}


static func cue(row: Dictionary) -> Array:
	if row.has("incident"):
		var kind: String = row.incident.kind
		return [INCIDENT.get(kind, "S29"), "PLAN_" + kind]
	if row.has("decision"):
		return ["S29_plan", "SOUND_PLAN"]
	if row.get("skip", false) or not ACTION.has(row.get("action", "")):
		return []
	var id: String = ACTION[row.action]
	if id == "S09":
		id = {"wood": "S10", "mud": "S11"}.get(row.get("surface", ""), id)
	## Ten sam akcent w UI oznacza odmowę, w A11 tylko pracę zasuwki.
	return [id, "PLAN_A11" if row.action == "A11" else "CAP_" + id]


func reset() -> void:
	_last.clear()
	_labels.clear()
	_time = 0


static func tick(row: Dictionary) -> int:
	var event: Dictionary = row.get("incident", row.get("decision", row))
	return event.get("tick", event.get("start_s", 0))


func elapse(delta: float) -> bool:
	var previous := _labels.size()
	_time += delta
	for key: String in _labels.keys():
		if _labels[key] <= _time:
			_labels.erase(key)
	return previous != _labels.size()


## Jeden akcent na dźwięk i tik, również gdy klatka obejmuje kilka tików.
func collect(rows: Array, first: int, last: int, speed: int, delta: float) -> Array[String]:
	var sounds: Array[String] = []
	var played := {}
	elapse(delta)
	for i in range(first, last + 1):
		var event := cue(rows[i])
		if event.is_empty():
			continue
		var id: String = event[0]
		_labels[event[1]] = _time + 1.65
		var at := tick(rows[i])
		if played.get(id) == at:
			continue
		played[id] = at
		if speed >= 4 and _time - _last.get(id, -1.0) < 0.3:
			continue
		_last[id] = _time
		sounds.append(id)
	return sounds


func caption() -> String:
	var words := PackedStringArray()
	for key: String in _labels:
		words.append(TranslationServer.translate(key))
	return "   ·   ".join(words)
