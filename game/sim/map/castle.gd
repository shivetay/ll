extends RefCounted

const View = preload("res://sim/recon/knowledge_view.gd")
const Graph = preload("route_graph.gd")

## Podział mgły autora scenariusza M0.1. Gracz dostaje tylko projekcję.
const OBSERVED_MIN := 960
const PUBLIC_POINTS := ["west", "south", "bell", "seal", "book", "east"]
const FOG_ZONES := [["tower", "loft"], ["plate"]]


## Granica M0.1. Kopiuj tylko wartości z jawnego szkicu, nigdy rekordy świata.
static func project(data: Dictionary) -> View:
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
			if data.world.minute > OBSERVED_MIN:
				view.rules["observed"] = 1
		if loc.has("courtyard"):
			view.rules["courtyard"] = 1
			if data.world.minute > OBSERVED_MIN:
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
			## Zachowaj czas pobytu poza znaną częścią trasy bez jej nazw i kierunków.
			var routes: Array = data.design.routes.duplicate(true)
			for route: Array in routes:
				for stop: Dictionary in route:
					if not view.points.has(stop.point):
						stop.point = ""
						stop.face = "S"
			view.rules["routes"] = routes
	for fact: Dictionary in data.knowledge.facts:
		if view.minute >= OBSERVED_MIN and (view.points.has(fact.target) or view.objects.has(fact.target)):
			view.notes.add(fact.id, fact.target, fact.source, fact.confidence,
				OBSERVED_MIN, fact.expires_min, view.deadline)
	return view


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
