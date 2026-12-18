extends RefCounted

## Dwie warty M1 od :01 i :31. Czas świata liczony od świtu.
const ROUTES := [["tower", "bell", "seal"], ["loft", "book", "east"]]


static func boundary(minute: int) -> int:
	return (30 - posmod(minute - 1, 30)) * 60


static func watch_index(minute: int, tick: int) -> int:
	return int(posmod((minute - 1) * 60 + tick, 3600) < 1800)


static func point(minute: int, tick: int, index: int) -> String:
	var phase := posmod(minute * 60 + tick, 160)
	var route: Array = ROUTES[index]
	if phase >= 90 and phase < 100:
		return route[2]
	if phase >= 80 and phase < 110:
		return route[1]
	return route[0]


static func known(points: Dictionary, minute: int, tick: int) -> String:
	var id := point(minute, tick, watch_index(minute, tick))
	return id if points.has(id) else ""


## Obchód w autorskim oknie wizyty. Postoje są wielokrotnością kroku straży.
static func stop(route: Array, tick: int) -> Dictionary:
	var period := 0
	for item: Dictionary in route:
		period += item.duration_s
	var at := posmod(tick, period)
	for item: Dictionary in route:
		if at < item.duration_s:
			return item
		at -= item.duration_s
	return {}
