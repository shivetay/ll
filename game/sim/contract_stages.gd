@tool
extends RefCounted


static func node(id: String, weight: int, after := [], mode := "ALL") -> Dictionary:
	return {"id":id,"weight":weight,"after":after,"mode":mode,"visit":1}


static func theft(method: String) -> Array:
	if method == "key":
		return [node("TAKE",60),node("GIVE_BACK",10,["TAKE"]),node("EXIT",30,["GIVE_BACK"])]
	if method in ["force","quiet","distract"]:
		return [node("TAKE",60),node("EXIT",40,["TAKE"])]
	return []


static func for_item(method: String, item: Dictionary) -> Array:
	var graph := theft(method)
	if item.has("owner") and not graph.is_empty():
		graph[0].weight = 40
		graph.append(node("HANDOVER",20,["EXIT"]))
	return graph


## W jednej wizycie alternatywy mają wspólne wymagania i jedno wyjście ANY.
## Każdy wybór zastępuje całą grupę, więc suma wag jest taka sama na każdej drodze.
static func _compile(graph: Array) -> Dictionary:
	var nodes := {}
	var consumers := {}
	var group := {}
	var total := 0
	for n: Variant in graph:
		if not n is Dictionary or not n.get("id") is String or n.id.is_empty() or n.id == "STOP" or nodes.has(n.id) \
				or not n.get("weight") is int or n.weight <= 0 or n.weight > 100 \
				or n.get("mode") not in ["ALL","ANY"] or not is_same(n.get("visit"),1) \
				or not n.get("after") is Array or (n.mode == "ANY" and n.after.size() < 2):
			return {}
		nodes[n.id] = n
		total += n.weight
		var seen := {}
		for parent: Variant in n.after:
			if not parent is String or seen.has(parent):
				return {}
			seen[parent] = true
			consumers[parent] = consumers.get(parent,0)+1
	var ordered := {}
	while ordered.size() < nodes.size():
		var count := ordered.size()
		for n: Dictionary in graph:
			if ordered.has(n.id) or not ordered.has_all(n.after):
				continue
			ordered[n.id] = true
			if n.mode == "ANY":
				var first: Dictionary = nodes[n.after[0]]
				for id: String in n.after:
					var option: Dictionary = nodes[id]
					if consumers[id] != 1 or option.weight != first.weight \
							or option.mode != first.mode or option.after.size() != first.after.size() \
							or not first.after.all(func(parent: String) -> bool: return parent in option.after):
						return {}
					group[id] = n.id
				total -= first.weight*(n.after.size()-1)
		if ordered.size() == count:
			return {} # cykl lub brak poprzednika
	return {"nodes":nodes,"group":group} if total == 100 else {}


static func valid(graph: Array) -> bool:
	return not _compile(graph).is_empty()


static func score(graph: Array, events: Array, earned := {}) -> int:
	earned.clear()
	var compiled := _compile(graph)
	if compiled.is_empty():
		return -1
	var chosen := {}
	var percent := 0
	for id: Variant in events:
		if id == "STOP":
			break
		if earned.has(id) or not compiled.nodes.has(id):
			continue
		var n: Dictionary = compiled.nodes[id]
		if n.mode == "ALL" and not earned.has_all(n.after):
			continue
		if n.mode == "ANY" and not chosen.has(id):
			continue
		if compiled.group.has(id):
			var choice: String = compiled.group[id]
			if chosen.has(choice):
				continue
			chosen[choice] = id
		earned[id] = n.weight
		percent += n.weight
	return percent


## Wywołujący sprawdza trasę, egzemplarz i kolejność kroków. Procent nie jest
## osobnym polem zapisu i nie może zastąpić potwierdzenia wyniesienia.
static func report(r: Dictionary, earned := {}) -> int:
	var events := []
	var item: Dictionary = r.get("item",{})
	if item.has("lot") and item.get("taken","") != "" and item.get("taken_value") != item.lot.value:
		earned.clear()
		return -1
	for step: Array in r.run.steps:
		events.append(step[0])
	if item.has("owner") and item.get("condition") == "intact" and item.get("taken_condition") == "intact" \
			and item.get("extracted") == item.id and item.get("taken") == item.id \
			and item.get("handover") == {"id":item.id,"owner":item.owner,"condition":"intact"}:
		events.append("HANDOVER")
	return score(for_item(r.method,item),events,earned)
