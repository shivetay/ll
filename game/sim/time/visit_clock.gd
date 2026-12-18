@tool
extends RefCounted

const Canonical = preload("res://sim/canonical.gd")

var tick := 0
var capture := true
var _phase := 1
var _ended := false
var _frames := PackedStringArray()
var _checkpoint := ""
var _final_digest := ""


## Faza otrzymuje zmiany ze wspólnej migawki jako [priorytet, aktor, numer, dane].
## Zatwierdzenie fazy 7 zaczyna następną sekundę. Wynik terminalny kończy zegar.
func record(phase: int, changes: Array, terminal := false) -> bool:
	if _ended or phase != _phase:
		return false
	## Próbki nie zapisują ramek. Przejścia faz i końce tików pozostają te same.
	if not capture:
		_ended = terminal
		if not terminal:
			_phase = phase % 7 + 1
			if phase == 7:
				tick += 1
		return true
	var ordered := changes.duplicate()
	for event in ordered:
		if not event is Array or event.size() != 4 or not event[0] is int \
				or not event[1] is String or not event[2] is int:
			return false
	ordered.sort_custom(func(a: Array, b: Array) -> bool:
		if a[0] != b[0]:
			return a[0] < b[0]
		return a[1] < b[1] if a[1] != b[1] else a[2] < b[2]
	)
	for i in range(1, ordered.size()):
		if ordered[i].slice(0, 3) == ordered[i - 1].slice(0, 3):
			return false
	var frame := Canonical.encode([tick, phase, ordered, terminal])
	if frame.is_empty():
		return false
	_frames.append(frame)
	_ended = terminal
	if not terminal:
		_phase = phase % 7 + 1
		if phase == 7:
			var frames := _frames.slice(_frames.size() - 7)
			_checkpoint = (_checkpoint + "[" + ",".join(frames) + "]").sha256_text()
			tick += 1
	return true


func trace_json() -> String:
	return "[" + ",".join(_frames) + "]"


## Po pełnym tiku skrót łańcuchowy, po zakończeniu SHA-256 całego JSON.
func digest() -> String:
	if not _ended:
		return _checkpoint if _phase == 1 else ""
	if _final_digest.is_empty():
		_final_digest = trace_json().sha256_text()
	return _final_digest


func first_difference(other: RefCounted) -> Array:
	for i in maxi(_frames.size(), other._frames.size()):
		if i >= _frames.size() or i >= other._frames.size() or _frames[i] != other._frames[i]:
			@warning_ignore("integer_division")
			return [i / 7, i % 7 + 1]
	return []
