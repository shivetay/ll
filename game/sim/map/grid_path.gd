@tool
extends RefCounted

## A* na jednej kondygnacji. Kolejka malejąca, najlepszy węzeł na końcu.
class NodeCost:
	var cell: Vector2i
	var cost: int
	var estimate: int

	func _init(point: Vector2i, spent: int, goal: Vector2i, seconds: int) -> void:
		cell = point
		cost = spent
		estimate = (absi(goal.x - cell.x) + absi(goal.y - cell.y)) * seconds


static func _later(a: NodeCost, b: NodeCost) -> bool:
	if a.cost + a.estimate != b.cost + b.estimate:
		return a.cost + a.estimate > b.cost + b.estimate
	if a.estimate != b.estimate:
		return a.estimate > b.estimate
	return a.cell.y > b.cell.y if a.cell.y != b.cell.y else a.cell.x > b.cell.x


static func _open(rows: Array, cell: Vector2i, blocked: Dictionary) -> bool:
	return cell.y >= 0 and cell.y < rows.size() and cell.x >= 0 \
		and cell.x < rows[cell.y].length() and rows[cell.y][cell.x] == "." \
		and not blocked.has(cell)


## ID są rozwiązywane wyłącznie w obrębie przekazanego grafu.
## Niepoprawna para zwraca pustą tablicę. Brak blokady obsługuje wywołujący.
static func resolve_edge(rows: Array, edge: Array, points: Dictionary = {}) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	if edge.size() != 2:
		return []
	for endpoint in edge:
		var cell: Vector2i
		if endpoint is String and points.has(endpoint):
			cell = points[endpoint]
		elif endpoint is Vector2i:
			cell = endpoint
		elif endpoint is Array and endpoint.size() == 2 and endpoint[0] is int and endpoint[1] is int:
			if endpoint[0] < 0 or endpoint[1] < 0 or endpoint[1] >= rows.size() \
					or endpoint[0] >= rows[endpoint[1]].length():
				return []
			cell = Vector2i(endpoint[0], endpoint[1])
		else:
			return []
		if not _open(rows, cell, {}):
			return []
		cells.append(cell)
	var delta := (cells[0] - cells[1]).abs()
	if delta.x + delta.y != 1:
		return []
	return cells


## Zwraca oba końce trasy. Zamknięcie dotyczy jednej krawędzi w obu kierunkach.
static func find(rows: Array, start: Vector2i, goal: Vector2i, seconds: int,
		blocked: Dictionary = {}, closed: Array = []) -> Array[Vector2i]:
	var edge: Array[Vector2i] = []
	if not closed.is_empty():
		edge = resolve_edge(rows, closed)
		if edge.is_empty():
			return []
	return find_cells(rows, start, goal, seconds, blocked, edge)


## Wspólne wyszukiwanie po sprawdzeniu końców krawędzi przez resolve_edge.
static func find_cells(rows: Array, start: Vector2i, goal: Vector2i, seconds: int,
		blocked: Dictionary, closed: Array[Vector2i]) -> Array[Vector2i]:
	if seconds <= 0 or not _open(rows, start, blocked) or not _open(rows, goal, blocked):
		return []
	var queue: Array[NodeCost] = [NodeCost.new(start, 0, goal, seconds)]
	var costs := {start: 0}
	var previous := {}
	while not queue.is_empty():
		var node: NodeCost = queue.pop_back()
		var cell := node.cell
		if node.cost != costs[cell]:
			continue
		if cell == goal:
			var path: Array[Vector2i] = [goal]
			while cell != start:
				cell = previous[cell]
				path.append(cell)
			path.reverse()
			return path
		for delta: Vector2i in [Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN]:
			var next := cell + delta
			if not _open(rows, next, blocked):
				continue
			if closed.size() == 2 and cell in closed and next in closed:
				continue
			var cost := node.cost + seconds
			if costs.has(next) and costs[next] <= cost:
				continue
			previous[next] = cell
			costs[next] = cost
			var candidate := NodeCost.new(next, cost, goal, seconds)
			queue.insert(queue.bsearch_custom(candidate, _later), candidate)
	return []
