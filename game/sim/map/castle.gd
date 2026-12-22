extends RefCounted

const View = preload("res://sim/recon/knowledge_view.gd")
const Graph = preload("route_graph.gd")

## Podział mgły autora scenariusza M0.1. Gracz dostaje tylko projekcję.
const OBSERVED_MIN := 960
const PUBLIC_POINTS := ["west", "south", "bell", "seal", "book", "east"]
const FOG_ZONES := [["tower", "loft"], ["plate"]]


## Granica M0.1. Kopiuj tylko wartości z jawnego szkicu, nigdy rekordy świata.
static func project(data: Dictionary, allow_observations := true) -> View:
	var view := View.new()
	var loc: Dictionary = data.location
	view.revision = data.knowledge.rev
	view.minute = data.world.minute
	view.deadline = data.contract.deadline_min
	view.window = data.contract.window_s.duplicate()
	view.rows = data.knowledge.visible_rows.duplicate()
	view.rules = {"move": data.rules.move, "use": data.rules.use,
		"take": data.rules.take, "exit": data.rules.exit}
	if data.contract.id == "recon" and view.window == [0, 1800]:
		view.rules.merge({"cards": 1, "gold": data.profile.gold, "fatigue": data.profile.fatigue})
	if data.has("k4"):
		view.rules.merge(data.k4)
		allow_observations = allow_observations and data.k4.get("survey",false)
		if data.k4.has("survey_at"):
			var at: int = data.k4.survey_at
			view.notes.add("leon","desk","client",1000,at,at+1440,view.deadline)
	for id: String in PUBLIC_POINTS:
		if not loc.points.has(id):
			continue
		var cell: Array = loc.points[id]
		if view.rows[cell[1]][cell[0]] == ".":
			view.points[id] = cell.duplicate()
	for id: String in ["west", "south"]:
		if id in loc.entries and view.points.has(id):
			view.entries.append(id)
	if loc.exit == "east" and view.points.has("east"):
		view.exit_id = "east"
	if view.rules.has("cards") and not loc.has("security_version"):
		## Zapis M1 sprzed LL-019 miał stałe punkty interakcji.
		view.objects.merge({"light": "bell", "cover": "west", "lock": "seal"})
	elif view.rules.has("cards"):
		view.rules["security"] = 1
		if loc.has("patrol_version"):
			view.rules["patrol"] = 1
			if allow_observations and data.world.minute > OBSERVED_MIN:
				view.rules["observed"] = 1
		if loc.has("courtyard"):
			view.rules["courtyard"] = 1
			if allow_observations and data.world.minute > OBSERVED_MIN:
				view.rules["wind_known"] = 1
		if loc.points.has("plate"):
			var cell: Array = loc.points.plate
			if view.rows[cell[1]][cell[0]] == ".":
				view.points["passage"] = cell.duplicate()
	for item: Dictionary in loc.objects:
		if view.rules.has("cards") and item.kind in ["light", "cover", "lock"] and view.points.has(item.point):
			view.objects[item.kind] = item.point
		if item.id in ["desk", "ledger"] and view.points.has(item.point):
			view.objects[item.id] = item.point
	if data.has("design"):
		view.rules["handover"] = loc.guards[0].shift[1]
		if view.rules.has("observed"):
			view.rules["routes"] = _known_routes(data.design.routes, view.points)
	var targets := visible_objects(loc, view) if data.has("design") else view.objects
	for fact: Dictionary in data.knowledge.facts:
		if view.minute >= OBSERVED_MIN and (view.points.has(fact.target) or targets.has(fact.target)):
			view.notes.add(fact.id, fact.target, fact.source, fact.confidence,
				OBSERVED_MIN, fact.expires_min, view.deadline)
	return view


## Karty używają rodzaju obiektu, a autor i fakty jego ID z paczki.
static func visible_objects(loc: Dictionary, view: View) -> Dictionary:
	var visible := {}
	for item: Dictionary in loc.objects:
		var key: String = item.id if item.id in ["desk", "ledger"] else item.kind
		if view.objects.get(key) == item.point:
			visible[item.id] = item.point
	return visible


static func _known_routes(routes: Array, points: Dictionary) -> Array:
	var result := []
	for route: Array in routes:
		var known := []
		for stop: Dictionary in route:
			if points.has(stop.point):
				known.append(stop.duplicate())
			elif not known.is_empty() and known.back().point == "":
				known.back().duration_s += stop.duration_s
			else:
				known.append({"point": "", "face": "S", "duration_s": stop.duration_s})
		result.append(known)
	return result


static func planner(data: Dictionary) -> Graph:
	return project(data).graph()


static func execution(data: Dictionary) -> Graph:
	var loc: Dictionary = data.location
	var graph := Graph.new(loc.grid, loc.points, data.rules.move)
	## Dla wspólnego pola wybieramy najmniejsze ID w każdej kategorii.
	var traps := {}
	for id: String in loc.blocked:
		_keep_first(graph.blocked, graph.points[id], id)
	for item: Dictionary in loc.objects:
		if item.kind == "trap" and item.point in loc.blocked:
			_keep_first(traps, graph.points[item.point], item.id)
	graph.blocked.merge(traps, true)
	return graph


static func _keep_first(index: Dictionary, cell: Vector2i, id: String) -> void:
	if not index.has(cell) or id < index[cell]:
		index[cell] = id


## Stan po zmianie bloku. Ukończenia ruchu na granicy obsługuje wcześniejsza faza.
static func on_duty(data: Dictionary, tick: int) -> Array[String]:
	var active: Array[String] = []
	for guard: Dictionary in data.location.guards:
		if guard.shift[0] <= tick and tick < guard.shift[1]:
			active.append(guard.id)
	active.sort()
	return active
