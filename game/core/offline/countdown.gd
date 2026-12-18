extends RefCounted

## Zakotwiczenie istnieje tylko w tym procesie. Data telefonu i czas skoku
## w symulacji nie uczestniczą w odmierzaniu czasu prezentacji.
static var _starts := {}


@warning_ignore("integer_division")
static func duration(plan_s: int) -> int:
	return clampi(10 + 3 * ((plan_s + 59) / 60), 30, 180)


static func start(id: String) -> void:
	_starts[id] = Time.get_ticks_msec()


@warning_ignore("integer_division")
static func remaining(total: int, elapsed_ms: int) -> int:
	if elapsed_ms < 0:
		return 0
	return maxi(0, total - elapsed_ms / 1000)


static func left(visit: Dictionary) -> int:
	if visit.phase != "committed_hidden" or not _starts.has(visit.id):
		return 0
	return remaining(visit.duration_s, Time.get_ticks_msec() - _starts[visit.id])


static func finish(id: String) -> void:
	_starts.erase(id)


static func label(seconds: int) -> String:
	@warning_ignore("integer_division")
	return "%02d:%02d" % [seconds / 60, seconds % 60]
