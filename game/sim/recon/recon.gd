extends RefCounted

const Solo = preload("res://sim/time/solo_time.gd")
const RNG = preload("res://sim/event_rng.gd")
const SITES := ["bell", "book", "south"]
const OFFERS := ["RUMOUR", "FILE", "MAP"]


## Waga w połówkach. Jedno zaokrąglenie dla całego pakietu.
static func price(level: int, halves: int, heat: int, wit: int, standard_heat := false, discount := 0) -> int:
	var tier := clampi(heat / 25, 0, 3)
	var multiplier: int = ([100, 110, 120, 130] if standard_heat else [100, 110, 200, 200])[tier]
	var cost := (10 + 4 * level) * halves * (100 - clampi(3 * wit + discount, 0, 20)) * multiplier
	return (cost + 19999) / 20000


static func note(topic: String, value: String, source: String, origin: String,
		proof: bool, at: int, until: int) -> Dictionary:
	return {"topic": topic, "value": value, "source": source, "origin": origin,
		"proof": proof, "at": at, "until": until}


static func initial(now: int, deadline: int) -> Dictionary:
	var book := {"notes": [], "owned": [], "trace": []}
	record(book, note("goal", "LEDGER", "CLIENT", "order", true, now, deadline))
	record(book, note("wire", "NORTH", "CLIENT", "guest", false, now, mini(now + 720, deadline)))
	return book


static func record(book: Dictionary, report: Dictionary) -> void:
	var copy := report.duplicate(true)
	for old: Dictionary in book.notes:
		if old.origin != copy.origin or old.topic != copy.topic:
			continue
		if old.source == copy.source:
			return
		copy = old.duplicate(true)
		copy.source = report.source
		break
	copy.id = book.notes.size() + 1
	book.notes.append(copy)


static func status(book: Dictionary, topic: String, time: int) -> String:
	var proofs := {}
	var claims := {}
	var origins := {}
	var known := false
	for item: Dictionary in book.notes:
		if item.topic != topic or time < item.at:
			continue
		known = true
		if time >= item.until:
			continue
		if item.proof:
			proofs[item.value] = true
		else:
			claims[item.value] = true
			origins[item.origin] = true
	if not proofs.is_empty():
		return "PROOF" if proofs.size() == 1 else "DISPUTE"
	if claims.size() > 1:
		return "DISPUTE"
	if origins.size() > 1:
		return "AGREE"
	if not origins.is_empty():
		return "RUMOUR"
	return "EXPIRED" if known else "UNKNOWN"


## Stan konkretnej relacji, niezależny od potwierdzenia innej wartości tematu.
static func note_status(panel: Dictionary, item: Dictionary) -> String:
	if panel.now >= item.until:
		return "EXPIRED"
	if item.proof:
		return "PROOF"
	if item.topic == "wire" and panel.wire == "PROOF":
		for other: Dictionary in panel.notes:
			if other.topic == item.topic and other.proof and other.value != item.value \
					and other.at <= panel.now and panel.now < other.until:
				return "CHALLENGED"
	return "RUMOUR"


static func rumour_until(now: int, deadline: int, bonus: int) -> int:
	return mini(deadline,now+mini(2880,720+bonus))


static func library_bonus(level: int) -> int:
	return 2880 if level == 5 else (1440 if level >= 3 else 0)


static func fits(now: int, deadline: int) -> bool:
	return now + 720 + 1440 <= deadline


static func seen(start: int, end: int, event_start: int, event_end: int) -> bool:
	return mini(end, event_end) - maxi(start, event_start) >= 15


## Wycenę obliczamy tylko z jawnej oferty i notatek.
static func quote(book: Dictionary, offer: String, level: int, heat: int, wit: int, now: int, discount := 0) -> int:
	if offer not in OFFERS or offer in book.owned:
		return 0
	var halves := 0
	if offer == "MAP":
		for site: String in SITES:
			if status(book, site, now) != "PROOF":
				halves += 1
	elif status(book, "wire", now) != "PROOF":
		halves = 1 if offer == "RUMOUR" else 2
	return price(level, halves, heat, wit, offer in ["MAP","RUMOUR"], discount)


## Jeden blok. Każde dojście trwa 30 min, powrót również.
static func itinerary(sites: Array, wait: int, duration: int) -> Array:
	if sites.is_empty() or wait < 0 or wait > 720 or wait % 15 != 0 or duration < 30 or duration > 180 or duration % 15 != 0:
		return []
	var route := []
	var used := {}
	var cursor := wait
	for site: Variant in sites:
		if not site is String or site not in SITES or used.has(site):
			return []
		used[site] = true
		cursor += 30
		route.append({"site": site, "start": cursor, "end": cursor + duration})
		cursor += duration
	return route if cursor + 30 <= 720 else []


static func uncover(data: Dictionary, book: Dictionary, config: Dictionary, site: String,
		source: String, at: int) -> void:
	var point: Array = config.sites[site].cell
	var rows: Array = data.knowledge.visible_rows
	var row: String = rows[point[1]]
	var value: String = data.location.grid[point[1]][point[0]]
	rows[point[1]] = row.left(point[0]) + value + row.substr(point[0] + 1)
	record(book, note(site, config.sites[site].label if value == "." else "WALL",
		source, "survey_" + site, true, at, data.contract.deadline_min))


## M1 obsługuje potwierdzoną linkę na południu. Pogłoska nie jest dowodem.
static func wire_provable(data: Dictionary, event: Dictionary) -> bool:
	if not data.has("design"):
		return true
	return event.value == "SOUTH" and data.location.objects.any(func(item: Dictionary) -> bool:
		return item.kind == "trap" and item.id == "wire" and item.point == "south")


static func purchase(data: Dictionary, book: Dictionary, config: Dictionary, product: String, wit: int, library_level := 0) -> void:
	var now: int = data.world.minute
	var deadline: int = data.contract.deadline_min
	match product:
		"MAP":
			for site: String in SITES:
				if status(book, site, now) != "PROOF":
					uncover(data, book, config, site, "ARCHIVE", now)
		"FILE":
			if not wire_provable(data, config.event):
				return
			record(book, note("wire", config.event.value, "INFORMANT", "register", true, now, deadline))
		"RUMOUR":
			var rng := RNG.open(data.seed, [data.sim, "generator", "dealer", "recon.wire", data.contract.rev])
			var tier := clampi(data.profile.heat / 25, 0, 3)
			var penalty: int = [0, 3, 6, 10][tier]
			var accuracy := clampi(65 + 3 * wit - penalty + (5 if library_level == 5 else 0), 60, 95)
			var claim: String = config.event.value if rng.next_u32() % 100 < accuracy else "NORTH"
			var bonus := library_bonus(library_level)
			var expiry := rumour_until(now,deadline,bonus)
			var item := note("wire",claim,"FENCE","dealer",false,now,expiry)
			if bonus:
				item["library_bonus"] = bonus
			record(book,item)
	book.owned.append(product)


static func scout(data: Dictionary, book: Dictionary, config: Dictionary, route: Array) -> void:
	var now: int = data.world.minute
	var event: Dictionary = config.event
	var trace := []
	for stop: Dictionary in route:
		var site: String = stop.site
		var at: int = now + stop.end
		var before: int = book.notes.size()
		if status(book, site, at) != "PROOF":
			uncover(data, book, config, site, "SCOUT", at)
		if site == event.site and wire_provable(data, event) \
				and status(book, "wire", at) != "PROOF" and book.notes.any(func(n: Dictionary) -> bool:
			return n.topic == site and n.value != "WALL"):
			var offset: int = maxi(0, (now + stop.start - event.start) / event.period) * event.period
			if seen(now + stop.start, at, event.start + offset, event.end + offset):
				record(book, note("wire", event.value, "SCOUT", "watch_%d" % at,
					true, at, data.contract.deadline_min))
		trace.append({"site": site, "at": at, "found": book.notes.size() - before})
	book.trace = trace
	var clock := Solo.new(now, data.profile.fatigue, data.profile.gold)
	clock.act("scout")
	data.world.minute = clock.minute
	data.profile.fatigue = clock.fatigue
	data.plan.start_min = clock.minute


static func valid_config(config: Variant, data: Dictionary) -> bool:
	if not config is Dictionary or config.get("contract") != data.contract.id or config.get("level") != 1:
		return false
	if not config.get("sites") is Dictionary or not config.get("event") is Dictionary:
		return false
	var event: Dictionary = config.event
	if event.get("site") not in SITES or event.get("value") not in ["SOUTH", "NORTH"]:
		return false
	if not event.get("start") is int or not event.get("end") is int or not event.get("period") is int:
		return false
	if event.start < 0 or event.end > data.contract.deadline_min or event.end <= event.start or event.period < event.end - event.start:
		return false
	var points := ["tower", "loft", "plate"]
	for i in SITES.size():
		var site: Variant = config.sites.get(SITES[i])
		if not site is Dictionary or not site.get("label") is String or not site.get("cell") is Array:
			return false
		if site.cell.size() != 2 or not site.cell[0] is int or not site.cell[1] is int:
			return false
		if site.label != ["TOWER", "LOFT", "PASSAGE"][i] or site.cell != data.location.points.get(points[i]):
			return false
	return true
