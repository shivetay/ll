@tool
extends RefCounted

const Sites = preload("sites.gd")
const Kit = preload("catalog.gd")
const Rng = preload("res://core/rng.gd")
const Neighbors = preload("neighbors.gd")
const Audit = preload("audit.gd")
const LEGACY := ["tavern","merchant","workshop"]
const FAMILIES := {
	"market":{"min":1,"limit":15,"goal":"P02"},
	"inn":{"min":1,"limit":10,"goal":"B01"},
	"warehouse":{"min":1,"limit":30,"goal":"B05"},
	"guild":{"min":6,"limit":30,"goal":"T01"},
	"manor":{"min":6,"limit":30,"goal":"T05"},
	"townhall":{"min":11,"limit":30,"goal":"T04"},
	"exchange":{"min":6,"limit":30,"goal":"T08"},
	"palace":{"min":16,"limit":30,"goal":"T02"},
	"castle":{"min":11,"limit":30,"goal":"T01"},
	"tavern":{"limit":10,"goal":"B01","pool":["B01","B05","S01","S07"]},
	"merchant":{"limit":22,"goal":"T02","pool":["B05","S02","S07","T04"]},
	"workshop":{"limit":10,"goal":"T08","pool":["B04","B05","S07"]}}
const VERSION := "rooms-2"
const ATTEMPTS := 8
var kit := Kit.new()


static func seed_for_version(quest: String, version: String, variant: String,
		family: String, k: int, attempt: int) -> int:
	var parts := [quest,version,variant,family,k,attempt]
	return JSON.stringify(parts).sha256_text().left(8).hex_to_int() & 0x7fffffff


static func stream(key: String, purpose: String) -> Rng:
	var digest := (key+"/"+purpose).sha256_text()
	return Rng.new(digest.left(15).hex_to_int(),digest.substr(15,15).hex_to_int())


static func _width(k: int) -> int:
	return 3 + int(k >= 6) + int(k >= 16)


static func _connect(graph: Dictionary, p: Vector2i, side: int, code := "I") -> void:
	var q: Vector2i = p + Kit.DIR[side]
	graph[p][side] = code
	graph[q][(side+2)%4] = code


## Kupiec ma obieg wokół podwórza, pozostałe rodziny dwie połączone amfilady.
static func _layout(family: String, k: int, rng: Rng) -> Dictionary:
	var merchant := family == "merchant"
	var w := _width(k)
	var h := 3 if merchant else 2
	var graph := {}
	for y in h:
		for x in w:
			graph[Vector2i(x,y)] = "----"
	for x in w-1:
		for y in h:
			_connect(graph,Vector2i(x,y),1,"P" if merchant and y == 1 else "I")
	for x in w:
		if x == 0 or x == w-1:
			for y in h-1:
				_connect(graph,Vector2i(x,y),2)
		elif merchant:
			_connect(graph,Vector2i(x,rng.next_u32()%2),2,"P")
		elif rng.next_u32()%2:
			_connect(graph,Vector2i(x,0),2)
	if merchant:
		var corners := [Vector2i.ZERO,Vector2i(w-1,2),Vector2i(0,2),Vector2i(w-1,0)]
		var offset := rng.next_u32()%4
		for i in (3 if k <= 10 else 2):
			var p: Vector2i = corners[(offset+i)%4]
			graph[p][[0,2,3,1][(offset+i)%4]] = "X"
	else:
		var outside := [Vector2i(-1,0),Vector2i(w,rng.next_u32()%2),Vector2i(rng.next_u32()%w,2)]
		## Zostaw narożnik z dwoma przejściami dla izby wagi.
		if family == "workshop" and outside[2].x == 0:
			outside[2] = Vector2i(1,2)
		var sides := [1,3,0]
		for i in 3:
			var p: Vector2i = outside[i]
			graph[p] = "----"
			_connect(graph,p,sides[i])
			graph[p][(sides[i]+2)%4] = "X"
	return graph


func _fit(id: String, ports: String, rng: Rng) -> Dictionary:
	var options := []
	for variant in ["A","B"]:
		for turn in 4:
			if kit.fits(id,variant,turn,ports):
				options.append([variant,turn])
	if options.is_empty():
		return {}
	var chosen: Array = options[rng.next_u32()%options.size()]
	return kit.room(id,chosen[0],chosen[1],ports)


func _roles(family: String, graph: Dictionary, depth: Dictionary, rng: Rng) -> Dictionary:
	var front: Array = {"tavern":["S07","S01","B01"],"workshop":["B04","B05","B04"],"merchant":[]}[family]
	var choices := {}
	var adjacent := Neighbors.links(graph)
	var positions := graph.keys()
	positions.sort()
	var special := []
	for p: Vector2i in positions:
		var ports: String = graph[p]
		if "X" in ports:
			choices[p] = ["E01","E05"] if family == "tavern" else ["E05"]
		elif "P" in ports:
			choices[p] = ["L06"] if "I" in ports else ["P03"]
		elif p.y == 0 and p.x >= 0 and p.x < front.size():
			choices[p] = [front[p.x]]
		else:
			var pool: Array = FAMILIES[family].pool
			var offset := rng.next_u32()%pool.size()
			choices[p] = pool.slice(offset)+pool.slice(0,offset)
			if family == "merchant" or (family == "workshop" and adjacent[p].size() == 2):
				special.append(p)
	var ids := {}
	if family == "tavern":
		## Kuchnia jest już w stałym skrzydle. Inne kuchnie też mogą być celem.
		return ids if Neighbors.assign(ids,positions,choices,adjacent) else {}
	## Najpierw osadź obowiązkowy gabinet lub izbę wagi na najgłębszym zgodnym polu.
	special.sort_custom(func(a: Vector2i,b: Vector2i) -> bool:
		return depth[a] > depth[b] if depth[a] != depth[b] else a < b)
	for p: Vector2i in special:
		var previous: Array = choices[p]
		choices[p] = [FAMILIES[family].goal]
		if Neighbors.assign(ids,positions,choices,adjacent):
			return ids
		choices[p] = previous
	return {}


static func _deepest(rooms: Dictionary, depth: Dictionary, goal: String) -> Array:
	var candidates := []
	var best := -1
	for p: Vector2i in rooms:
		if rooms[p].id != goal:
			continue
		if depth[p] > best:
			best = depth[p]
			candidates.clear()
		if depth[p] == best:
			candidates.append(p)
	candidates.sort()
	return candidates


func build(family: String, k: int, seed_value: int, attempt := 0) -> Dictionary:
	if not FAMILIES.has(family) or k < FAMILIES[family].get("min",1) or k > FAMILIES[family].limit or attempt < 0 or attempt >= ATTEMPTS:
		return {}
	var key := "%s/%s/%d/%d/%d" % [VERSION,family,k,seed_value,attempt]
	var layout := stream(key,"graph")
	var site := {} if family in LEGACY else Sites.create(family,k,layout)
	var graph: Dictionary = _layout(family,k,layout) if site.is_empty() else site.graph
	var entries := []
	var edges := 0
	var positions := graph.keys()
	positions.sort()
	for p: Vector2i in positions:
		var ports: String = graph[p]
		if "X" in ports:
			entries.append(p)
		edges += 4 - ports.count("-") - ports.count("X")
	var depth := Audit.distances(graph,entries)
	var rng := stream(key,"prefabs")
	var ids: Dictionary = _roles(family,graph,depth,rng) if site.is_empty() else site.ids
	if ids.is_empty():
		return {}
	var rooms := {}
	for p: Vector2i in positions:
		var room := _fit(ids[p],graph[p],rng)
		if room.is_empty():
			return {}
		rooms[p] = room
	var candidates := _deepest(rooms,depth,FAMILIES[family].goal)
	if candidates.is_empty():
		return {}
	var target: Vector2i = candidates[stream(key,"objects").next_u32()%candidates.size()]
	var hidden: Vector2i = entries[stream(key,"knowledge").next_u32()%entries.size()]
	var start: Vector2i = entries[1] if entries[0] == hidden else entries[0]
	var world := {"routes":Audit.routes(graph,start,target),"family":family,"k":k,"seed":seed_value,"attempt":attempt,"rooms":rooms,
		"entries":entries,"hidden":hidden,"target":target,"edges":edges>>1,"version":VERSION}
	world.signature = _signature(world)
	return world if check(world) == "" else {}


static func _signature(w: Dictionary) -> String:
	var data := [w.version,w.family,w.k,w.seed,w.attempt,w.hidden.x,w.hidden.y,w.target.x,w.target.y]
	var positions: Array = w.rooms.keys()
	positions.sort()
	for p: Vector2i in positions:
		var r: Dictionary = w.rooms[p]
		data.append([p.x,p.y,r.id,r.variant,r.turns,r.ports,r.rows,r.stations[0].x,r.stations[0].y])
	return JSON.stringify(data).sha256_text()


func check(world: Dictionary, expected_version := VERSION) -> String:
	var problem := Audit.check(world,kit)
	if problem != "":
		return problem
	if world.version != expected_version or world.attempt < 0 or world.attempt >= ATTEMPTS:
		return "BAD_VERSION"
	if not FAMILIES.has(world.family) or world.k < FAMILIES[world.family].get("min",1) or world.k > FAMILIES[world.family].limit:
		return "NO_TEMPLATE"
	var width := _width(world.k)
	var count := width*3 if world.family == "merchant" else width*2+3
	if world.family not in LEGACY:
		var size := Sites.size_for(world.family,world.k)
		count = size.x*size.y + (0 if size.y == 3 else (3 if world.k <= 10 else 2))
	if world.rooms.size() != count or world.entries.size() != (2 if world.k > 10 else 3):
		return "BAD_SCALE"
	var goal: String = FAMILIES[world.family].goal
	if world.rooms.get(world.target,{}).get("id") != goal:
		return "MISSING_TARGET"
	var graph := {}
	for p: Vector2i in world.rooms:
		graph[p] = world.rooms[p].ports
	if world.target not in _deepest(world.rooms,Audit.distances(graph,world.entries),goal):
		return "MISSING_TARGET"
	return "" if world.signature == _signature(world) else "BAD_SIGNATURE"
