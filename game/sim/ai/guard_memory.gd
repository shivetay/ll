@tool
extends RefCounted

## Jeden rejestr na strażnika i wizytę. Kolejność rozstrzyga konflikt sygnałów.
const RANK := {"weak": 1, "conflict": 2, "report": 3, "noise": 4, "violation": 5}

var scores := {}
var last := {}
var state := "Routine"
var _seen := {}
var _suspicious := {}


static func _subject(signal_data: Dictionary) -> String:
	if not signal_data.person.is_empty():
		return "person:" + signal_data.person
	return "place:%d,%d" % signal_data.cell


static func _score(old: int, kind: String) -> int:
	match kind:
		"weak":
			return mini(1000, old + 100)
		"conflict":
			return mini(1000, old + 250)
		"report":
			return maxi(400, old)
		"noise":
			return maxi(700, old)
		"violation":
			return 1000
	return old


## Jedno wywołanie na tik. Pozostałe źródła trafiają do śladu bez sumowania.
func apply(tick: int, observations: Array) -> Array:
	var ordered := observations.duplicate(true)
	ordered.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if RANK[a.kind] != RANK[b.kind]:
			return RANK[a.kind] > RANK[b.kind]
		return a.origin_id < b.origin_id
	)
	var history := []
	var selected := {}
	var recognized := false
	for event: Dictionary in ordered:
		## Relacja opisuje miejsce. Późniejsze własne rozpoznanie dotyczy osoby.
		if _seen.has(event.origin_id):
			if _seen[event.origin_id] != "report" or event.kind != "violation" or event.person.is_empty():
				continue
		_seen[event.origin_id] = event.kind
		var subject := _subject(event)
		event["tick"] = tick
		event["applied"] = not selected.has(subject)
		if event.applied:
			selected[subject] = true
			var previous: Dictionary = last.get(subject, {})
			var continuous: bool = previous.get("tick", -2) == tick - 1 \
				and previous.get("kind") == "conflict"
			var score := _score(scores.get(subject, 0), event.kind)
			if not event.person.is_empty() and score == 1000 \
					and (event.kind == "violation" or (continuous and event.kind == "conflict")):
				recognized = true
			scores[subject] = score
		## Siła sygnału i świeżość obserwacji to odrębne kryteria.
		var latest: Dictionary = last.get(subject, {})
		if latest.is_empty() or event.get("observed_at", tick) > latest.get("observed_at", latest.tick):
			last[subject] = event
		event["score"] = scores[subject]
		history.append(event)
	var peak := 0
	for subject: String in scores:
		if tick - last[subject].tick > 10:
			scores[subject] = maxi(0, scores[subject] - 10)
		var score: int = scores[subject]
		if score >= 400:
			_suspicious[subject] = true
		elif score < 250:
			_suspicious.erase(subject)
		peak = maxi(peak, score)
	state = "Routine" if _suspicious.is_empty() else "Suspicious"
	if peak >= 700:
		state = "Investigate"
	if recognized:
		state = "Alert"
	return history.duplicate(true)
