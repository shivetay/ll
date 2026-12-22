extends RefCounted

const DAY := 1440
const WEEK := 7 * DAY
const DAWN := 300
const MAX_MINUTE := 2147483647


## Okres w dniach, początek i koniec w minutach od świtu.
const EVENTS := [
	["festival", 7, 420, 960], ["tournament", 10, 180, 720],
	["masquerade", 12, 780, 1260], ["moon", 14, 960, 1440],
	["auction", 15, 720, 960], ["merchants", 18, 180, 720],
	["harvest", 20, 180, 720], ["founder", 30, 0, 1440],
]


static func at(minute: int) -> Dictionary:
	if minute < 0 or minute > MAX_MINUTE:
		return {}
	var clock := (minute + DAWN) % DAY
	var city := "late_night"
	if clock < 120 or clock >= 1260:
		city = "night"
	elif clock >= 1020:
		city = "evening"
	elif clock >= 480:
		city = "day"
	elif clock >= DAWN:
		city = "dawn"
	var light := "night"
	if clock >= DAWN and clock < 1260:
		light = "dawn" if clock < 420 else ("day" if clock < 1080 else "evening")
	@warning_ignore("integer_division")
	return {"day": 1 + minute / DAY, "week": 1 + minute / WEEK,
		"clock": clock, "city": city, "light": light}


static func wait_until(minute: int, clock: int, next_day := false) -> int:
	if clock < 0 or clock >= DAY or at(minute).is_empty():
		return -1
	var delta := posmod(clock - int(at(minute).clock), DAY)
	return DAY if delta == 0 and next_day else delta


## Okno lokalne w minutach zegarowych. Wyjście musi poprzedzać zamknięcie.
static func fits_window(entry: int, seconds: int, start: int, end: int) -> bool:
	if at(entry).is_empty() or seconds < 0 or mini(start, end) < 0 or maxi(start, end) >= DAY:
		return false
	var offset := posmod(int(at(entry).clock) - start, DAY)
	## Równe godziny oznaczają zamknięcie o tej samej porze następnego dnia.
	var duration := DAY if start == end else posmod(end - start, DAY)
	return seconds < (duration - offset) * 60


## Rozmowa zaczyna się na dyżurze i kończy ściśle przed jego końcem.
static func fits_service(entry: int, begin_s: int, end_s: int, hours: Array = [780,840]) -> bool:
	var local := posmod(entry + DAWN,DAY) * 60
	return local + begin_s >= hours[0]*60 and local + end_s < hours[1]*60


static func fits_block(block: int, entry: int, seconds: int, deadline: int, scout := false) -> bool:
	if block < 0 or block > MAX_MINUTE:
		return false
	var finish := block + (720 if scout else DAY)
	return entry >= block and entry <= finish and seconds >= 0 \
		and seconds <= (finish - entry) * 60 and finish <= mini(deadline, MAX_MINUTE)


## Zwraca zdarzenia w (od, do]. Ukończone cele rozliczane są w minucie powrotu.
static func timeline(start: int, end: int, deadlines: Dictionary, completed: Array) -> Array:
	if start < 0 or end < start or end > MAX_MINUTE:
		return []
	var events := []
	for id: String in deadlines:
		var due: int = deadlines[id]
		if due <= start:
			continue
		if id in completed and end <= due:
			events.append([end, "goal", id])
		elif due <= end:
			events.append([due, "expiry", id])
	for dawn in range(start + DAY - start % DAY, end + 1, DAY):
		events.append([dawn, "day", ""])
		if dawn % WEEK == 0:
			events.append([dawn, "week", ""])
		events.append([dawn, "open", ""])
	const ORDER := ["goal", "expiry", "day", "week", "open"]
	events.sort_custom(func(a: Array, b: Array) -> bool:
		if a[0] != b[0]:
			return a[0] < b[0]
		return a[2] < b[2] if a[1] == b[1] else ORDER.find(a[1]) < ORDER.find(b[1])
	)
	return events


static func city_events(minute: int) -> Array:
	var result := []
	var date := at(minute)
	if date.is_empty():
		return result
	var offset := minute % DAY
	for event in EVENTS:
		if date.day % event[1] == 0 and offset >= event[2] and offset < event[3]:
			result.append(event[0])
	return result
