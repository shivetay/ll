extends RefCounted

const Clock = preload("res://core/offline/countdown.gd")


## Wyłącznie dla GUT. Produkcyjny licznik nie ma metody pomijania.
static func elapse(journey: RefCounted, seconds := 181) -> void:
	var id: String = journey.store.data.visits.id
	Clock._starts[id] -= seconds * 1000


static func complete(journey: RefCounted) -> Error:
	if not journey.counting():
		return ERR_INVALID_DATA
	elapse(journey)
	return journey.resume()
