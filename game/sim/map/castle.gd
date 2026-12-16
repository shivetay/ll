extends RefCounted

const Graph = preload("route_graph.gd")

## Podział mgły autora scenariusza M0.1. Gracz dostaje tylko projekcję.
const PUBLIC_POINTS := ["west", "south", "bell", "seal", "book", "east"]
const FOG_ZONES := [["tower", "loft"], ["plate"]]


static func planner(data: Dictionary) -> Graph:
	## Widoczna podłoga nie odkrywa etykiet ze stref mgły.
	var known := {}
	for id: String in PUBLIC_POINTS:
		if data.location.points.has(id):
			known[id] = data.location.points[id]
	return Graph.new(data.knowledge.visible_rows, known, data.rules.move)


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
