@tool
extends RefCounted

const DAY := 1440
const MAX_MINUTE := 2147483647

var _facts := {}


## W M0.1 klient potwierdza wpis, a pogłoska pozostaje hipotezą nawet przy q=1000.
func add(id: String, target: String, source: String, confidence: int,
		observed: int, natural: int, hard := MAX_MINUTE) -> void:
	if _facts.has(id) or source not in ["client", "rumour"]:
		return
	_facts[id] = {"id": id, "target": target, "source": source, "confidence": confidence,
		"observed_min": observed, "natural_until": natural, "hard_until": hard,
		"expires_min": mini(natural, hard), "library_bonus_applied": false}


## Wyłącznie jawne wpisy notatnika. Nie dopisuj ponownie celu z paczki.
func add_reports(reports: Array) -> void:
	for report: Dictionary in reports:
		if report.topic == "goal":
			continue
		var id := "recon_%d" % report.id
		var fact := report.duplicate(true)
		fact.merge({"id": id, "target": report.topic, "observed_min": report.at,
			"natural_until": report.until, "hard_until": report.until, "expires_min": report.until,
			"confidence": 1000 if report.proof else 0, "library_bonus_applied": report.has("library_bonus")}, true)
		_facts[id] = fact


func status(id: String, minute: int) -> String:
	if not _facts.has(id) or minute < _facts[id].observed_min:
		return "unknown"
	var fact: Dictionary = _facts[id]
	if minute >= fact.expires_min:
		return "expired"
	return "confirmed" if fact.get("proof", fact.source == "client") else "rumour"


## Bezwzględne sekundy świata. Ostatni tik może zakończyć się na granicy.
func covers(id: String, start_s: int, end_s: int) -> bool:
	if not _facts.has(id) or end_s < start_s:
		return false
	var fact: Dictionary = _facts[id]
	var limit: int = fact.expires_min * 60
	return start_s >= fact.observed_min * 60 and start_s < limit and end_s <= limit


func entries(minute: int) -> Array:
	var result := []
	var ids := _facts.keys()
	ids.sort()
	for id: String in ids:
		var state := status(id, minute)
		if state == "unknown":
			continue
		var item: Dictionary = _facts[id].duplicate()
		item["status"] = state
		result.append(item)
	return result


func extend_library(minute: int, deadline: int, level := 3) -> void:
	for id: String in _facts:
		var fact: Dictionary = _facts[id]
		if fact.library_bonus_applied or minute >= deadline or status(id, minute) in ["unknown", "expired"]:
			continue
		var limit := mini(deadline, fact.hard_until)
		fact.expires_min = mini(limit, fact.natural_until + (2 if level >= 5 else 1) * DAY)
		fact.library_bonus_applied = true


## Przenoś wyłącznie już przyznaną premię tej samej obserwacji.
func inherit_grants(previous: Dictionary) -> void:
	for id: String in _facts:
		if not previous.has(id) or not previous[id].library_bonus_applied:
			continue
		var old: Dictionary = previous[id]
		var fact: Dictionary = _facts[id]
		if fact.target != old.target or fact.source != old.source or fact.confidence != old.confidence \
				or fact.observed_min != old.observed_min or fact.natural_until != old.natural_until:
			continue
		fact.expires_min = mini(old.expires_min, fact.hard_until)
		fact.library_bonus_applied = true


func snapshot() -> Dictionary:
	return _facts.duplicate(true)


## Wyłącznie własna migawka w pamięci, bez odczytu bieżącego świata.
func resume(saved: Dictionary) -> void:
	_facts = saved.duplicate(true)
