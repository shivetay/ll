extends RefCounted

const Graph = preload("route_graph.gd")

## Podział mgły autora scenariusza M0.1. Gracz dostaje tylko projekcję.
const FOG_ZONES := [["tower", "loft"], ["plate"]]


static func planner(data: Dictionary) -> Graph:
	return Graph.new(data.knowledge.visible_rows, data.location.points, data.rules.move)


static func execution(data: Dictionary) -> Graph:
	var loc: Dictionary = data.location
	var graph := Graph.new(loc.grid, loc.points, data.rules.move)
	for id: String in loc.blocked:
		graph.blocked[graph.points[id]] = id
	for item: Dictionary in loc.objects:
		if item.kind == "trap" and item.point in loc.blocked:
			graph.blocked[graph.points[item.point]] = item.id
	return graph


## Stan po zmianie bloku. Ukończenia ruchu na granicy obsługuje wcześniejsza faza.
static func on_duty(data: Dictionary, tick: int) -> Array[String]:
	var active: Array[String] = []
	for guard: Dictionary in data.location.guards:
		if guard.shift[0] <= tick and tick < guard.shift[1]:
			active.append(guard.id)
	active.sort()
	return active
