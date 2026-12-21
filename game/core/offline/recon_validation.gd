extends RefCounted

const Rules = preload("res://sim/recon/recon.gd")
const START := 960


## Odkrycia są częścią tego samego zatwierdzenia co wynik wizyty.
static func discoveries(report: Dictionary, offset: int) -> Array:
	var result := []
	for id: Variant in report.get("discoveries", []):
		if id not in ["wire", "tile"]:
			continue
		var at: int = report.return_min
		var note := Rules.note(id, "SOUTH" if id == "wire" else "PLATE", "VISIT",
			"trap_" + id, true, at, at + 1440)
		note.id = offset + result.size() + 1
		result.append(note)
	return result


## Czas scenariusza oznacza stan przed skokiem, także po powrocie z wykonania.
static func valid(state: Dictionary, data: Dictionary, visits: Dictionary) -> bool:
	if state.has("parent_visit"):
		return _valid_second(state, data, visits)
	return _valid_first(state, data, visits)


static func _valid_second(state: Dictionary, data: Dictionary, visits: Dictionary) -> bool:
	var settled: bool = visits.phase == "revealed" and not visits.dry
	var index: int = visits.history.size() - (2 if settled else 1)
	if index < 0 or not state.get("recon") is Dictionary or not state.recon.get("notes") is Array:
		return false
	var parent: Dictionary = visits.history[index]
	var first: Dictionary = parent.report
	if parent.id != state.parent_visit or first.get("visit_id") != parent.id or first.get("contract") != "ACTIVE" \
			or first.get("number") != 1 or first.return_min != START + 1440 or data.world.minute != START:
		return false
	var prior := state.duplicate(true)
	if settled:
		var second: Dictionary = visits.history.back().report
		if second.get("number") != 2 or second.get("contract") not in ["FAILED", "DONE"] \
				or second.return_min != data.contract.deadline_min or second.gold_before != first.kit.gold \
				or second.fatigue_before != first.fatigue or second.kit.gold < 0 or second.kit.gold > first.kit.gold:
			return false
		var notes: Array = prior.recon.notes
		var offset: int = notes.size() - second.discoveries.size()
		if offset < 2 or notes.slice(offset) != discoveries(second, offset):
			return false
		notes.resize(offset)
	var last: Dictionary = visits.history.back().report
	if state.minute != last.return_min or state.fatigue != last.fatigue or state.profile.gold != last.kit.gold:
		return false
	prior.profile.gold = first.kit.gold
	return _valid_first(prior, data, {"phase": "revealed", "dry": false, "history": [parent]})


static func _valid_first(state: Dictionary, data: Dictionary, visits: Dictionary) -> bool:
	if state.knowledge.is_empty() or data.contract.id != "recon":
		return false
	if not Rules.valid_config(state.get("config"), data) or not state.get("recon") is Dictionary:
		return false
	var book: Dictionary = state.recon.duplicate(true)
	if not book.get("notes") is Array or not book.get("owned") is Array or not book.get("trace") is Array:
		return false
	var now: int = data.world.minute
	var end: int = data.contract.deadline_min
	if now not in [START, START + 720, START + 1440] or end != START + 2880:
		return false
	if visits.phase == "revealed" and not visits.get("dry") is bool:
		return false
	if visits.phase != "revealed" or visits.dry:
		if state.minute != now or state.fatigue != data.profile.fatigue:
			return false
	var gold: int = data.profile.gold
	if visits.phase == "revealed" and not visits.dry and data.contract.window_s == [0, 1800]:
		var receipt: Variant = visits.history.back().report.get("kit")
		if not receipt is Dictionary or not receipt.get("gold") is int or receipt.gold < 0 or receipt.gold > gold:
			return false
		gold = receipt.gold
		var report: Dictionary = visits.history.back().report
		var found: Variant = report.get("discoveries", [])
		if not found is Array or found.size() > 2 or not report.get("return_min") is int:
			return false
		if not found.is_empty():
			var offset: int = book.notes.size() - found.size()
			if offset < 2 or found.count("tile") > 1 or found.count("wire") > 1:
				return false
			if book.notes.slice(offset) != discoveries(report, offset):
				return false
			book.notes.resize(offset)
	if state.profile.gold != gold or data.profile.fatigue != (now - START) / 720 * 6:
		return false
	if book.notes.size() < 2 or book.notes.size() > 7:
		return false
	var expected := Rules.initial(START, end)
	if book.notes.slice(0, 2) != expected.notes:
		return false
	var owned := []
	var seen := {}
	var last := START
	for i in range(2, book.notes.size()):
		var item: Variant = book.notes[i]
		if not item is Dictionary or not item.get("source") is String:
			return false
		if item.get("id") != i + 1 or not item.get("at") is int:
			return false
		if item.at < last or item.at > now or not item.get("topic") is String:
			return false
		last = item.at
		var source: Variant = item.get("source")
		if source == "SCOUT":
			var offset: int = (last - START) % 720
			if offset < 60 or offset > 690 or offset % 15 != 0:
				return false
		elif (last - START) % 720 != 0:
			return false
		if item.topic == "wire":
			if seen.has("wire"):
				return false
			var value: String = state.config.event.value
			match source:
				"FENCE":
					if "RUMOUR" in owned or item.get("value") not in ["NORTH", "SOUTH"]:
						return false
					owned.append("RUMOUR")
					var bonus: Variant = item.get("library_bonus",0)
					if not bonus is int or bonus not in [0,1440,2880]:
						return false
					var expiry := mini(end,last+mini(2880,720+bonus))
					var rumour := Rules.note("wire",item.value,source,"dealer",false,last,expiry)
					if bonus:
						rumour["library_bonus"] = bonus
					Rules.record(expected,rumour)
				"INFORMANT", "SCOUT":
					seen.wire = true
					var origin := "watch_%d" % last
					if source == "INFORMANT":
						origin = "register"
						owned.append("FILE")
					elif not seen.has(state.config.event.site):
						return false
					Rules.record(expected, Rules.note("wire", value, source, origin, true, last, end))
				_:
					return false
		else:
			if item.topic not in Rules.SITES or seen.has(item.topic) or source not in ["ARCHIVE", "SCOUT"]:
				return false
			var site: Dictionary = state.config.sites[item.topic]
			var cell: Array = site.cell
			var tile: String = data.location.grid[cell[1]][cell[0]]
			if data.knowledge.visible_rows[cell[1]][cell[0]] != tile:
				return false
			if source == "ARCHIVE" and "MAP" not in owned:
				owned.append("MAP")
			seen[item.topic] = true
			Rules.record(expected, Rules.note(item.topic, site.label if tile == "." else "WALL",
				source, "survey_" + item.topic, true, last, end))
	if expected.notes != book.notes or book.owned != owned:
		return false
	for id: String in Rules.SITES:
		var cell: Array = state.config.sites[id].cell
		if not seen.has(id) and ("MAP" in owned or data.knowledge.visible_rows[cell[1]][cell[0]] != "?"):
			return false
	return _valid_trace(book, now, state.config.event.site)


static func _valid_trace(book: Dictionary, now: int, wire_site: String) -> bool:
	if now == START:
		return book.trace.is_empty()
	if book.trace.is_empty() or book.trace.size() > Rules.SITES.size():
		return false
	var last := now - 720
	var visited := []
	var total := 0
	for step: Variant in book.trace:
		if not step is Dictionary or step.get("site") not in Rules.SITES or step.site in visited:
			return false
		if not step.get("at") is int or step.at < last + 60 or step.at > now - 30 or step.at % 15 != 0:
			return false
		var found := 0
		for note: Dictionary in book.notes:
			if note.source == "SCOUT" and note.at == step.at and (wire_site if note.topic == "wire" else note.topic) == step.site:
				found += 1
		if not step.get("found") is int or step.found != found:
			return false
		total += found
		visited.append(step.site)
		last = step.at
	return total == book.notes.filter(func(n: Dictionary) -> bool:
		return n.source == "SCOUT" and n.at > now - 720).size()
