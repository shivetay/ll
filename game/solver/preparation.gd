@tool
extends RefCounted

const Level = preload("res://addons/ll_levels/level.gd")
const Recon = Level.Recon
const Solo = preload("res://sim/time/solo_time.gd")


## Warianty są rozłączne. Nie obciążaj jednej wizyty kosztem pozostałych.
static func options(source: Dictionary) -> Array:
	var result := []
	var book := Recon.initial(source.world.minute, source.contract.deadline_min)
	for rest: String in (["", "nap", "sleep", "rest"] if source.profile.fatigue >= 50 else [""]):
		var data := source.duplicate(true)
		var clock := Solo.new(data.world.minute, data.profile.fatigue, data.profile.gold)
		if rest != "" and not clock.act(rest):
			continue
		if clock.minute + 1440 > data.contract.deadline_min:
			continue
		data.world.minute = clock.minute
		data.profile.fatigue = clock.fatigue
		_add(result, source, data, book.duplicate(true), rest, [])
		if not Recon.fits(clock.minute, data.contract.deadline_min):
			continue
		var config := Level.config(data)
		for site: Dictionary in data.design.sites:
			if site.cost > data.profile.gold:
				continue
			## Zachowaj najwcześniejszą obserwację oraz pierwszy termin obejmujący wydarzenie.
			var first := true
			for delay in range(0, 661 - site.minutes, 15):
				var route := Recon.itinerary([site.id], delay, site.minutes)
				if route.is_empty():
					break
				var trial := data.duplicate(true)
				var notes := book.duplicate(true)
				trial.profile.gold -= site.cost
				Recon.scout(trial, notes, config, route)
				var proof := Recon.status(notes, "wire", trial.world.minute) == "PROOF"
				if first or proof:
					_add(result, source, trial, notes, rest, route)
				if proof or site.id != config.event.site:
					break
				first = false
	return result


static func _add(options: Array, source: Dictionary, data: Dictionary, book: Dictionary,
		rest: String, route: Array) -> void:
	var start := maxi(source.plan.start_min, data.world.minute)
	## Odpoczynek zużywa czas, ale nie odsłania nowych obserwacji.
	var observed: bool = not route.is_empty() or source.world.minute > Level.Castle.OBSERVED_MIN
	var view := Level.Castle.project(data, observed)
	view.notes.add_reports(book.notes)
	if view.exit_id == "" or not view.objects.has("desk") or not view.objects.has("ledger"):
		return
	if proof_id(view, "ledger", start * 60, start * 60 + 1) == "":
		return
	options.append({"data": data, "view": view, "reports": book.notes, "start": start,
		"gold": source.profile.gold - data.profile.gold, "minutes": start - source.world.minute,
		"rest": rest, "route": route, "observed": observed})


static func proof_id(view: Level.Castle.View, target: String, begin: int, end: int) -> String:
	for fact: Dictionary in view.notes.entries(view.minute):
		if fact.target != target or fact.status != "confirmed":
			continue
		if target == "wire" and fact.get("value") != "SOUTH":
			continue
		if view.notes.covers(fact.id, begin, end):
			return fact.id
	return ""
