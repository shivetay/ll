extends Node

## Czas gry zmienia się wyłącznie na żądanie, niezależnie od FPS.
var tick: int = 0


func advance(seconds: int = 1) -> Error:
	if seconds < 0 or seconds > 9223372036854775807 - tick:
		return ERR_INVALID_PARAMETER
	tick += seconds
	EventBus.clock_changed.emit(tick)
	return OK


func reset() -> void:
	tick = 0
	EventBus.clock_changed.emit(tick)
