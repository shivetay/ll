extends RefCounted

## Wiersz etapu zawiera wagę, ALL, ANY i wykluczenia.
static func ready(graph: Dictionary, id: String, done: Array) -> bool:
	if id in done or not graph.has(id) or "return" in done:
		return false
	var node: Array = graph[id]
	for other in done:
		if other in node[3] or id in graph[other][3]:
			return false
	for required in node[1]:
		if required not in done:
			return false
	for choice in node[2]:
		if choice in done:
			return true
	return node[2].is_empty()


static func valid(graph: Dictionary) -> bool:
	if not graph.has("return") or graph.size() > 12:
		return false
	var pending := {}
	for id in graph:
		var row: Variant = graph[id]
		if not id is String or not row is Array or row.size() != 4 or not row[0] is int \
				or row[0] < 0 or row[0] > 100 or (id == "return" and row[0] != 0):
			return false
		for group in row.slice(1):
			if not group is Array:
				return false
			for dep in group:
				if not dep is String or dep == id or not graph.has(dep):
					return false
		pending[id] = row[1] + row[2]
	while not pending.is_empty():
		var count := pending.size()
		for id in pending.keys():
			if not pending[id].any(func(dep: String) -> bool: return pending.has(dep)):
				pending.erase(id)
		if pending.size() == count:
			return false
	var seen := {}
	return _paths(graph,[],0,{},seen) and seen.size() == graph.size()


## Stan zależy od zbioru etapów. Różne kolejności nie mnożą kosztu walidacji.
static func _paths(graph: Dictionary, done: Array, total: int, visited: Dictionary, seen: Dictionary) -> bool:
	if "return" in done:
		return total == 100
	done.sort()
	if visited.has(done):
		return true
	visited[done] = true
	var advanced := false
	for id in graph:
		if ready(graph,id,done):
			seen[id] = true
			advanced = true
			if not _paths(graph,done+[id],total+graph[id][0],visited,seen):
				return false
	return advanced
