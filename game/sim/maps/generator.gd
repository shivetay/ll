@tool
extends RefCounted

const Kit = preload("catalog.gd")
const Rng = preload("res://core/rng.gd")
const Audit = preload("audit.gd")
const FAMILIES := {
	"tavern":{"limit":10,"goal":"B01","pool":["B01","B05","S01","S07"]},
	"merchant":{"limit":22,"goal":"T02","pool":["B05","S02","S07","T04"]},
	"workshop":{"limit":10,"goal":"T08","pool":["B04","B05","S07","T08"]}}
const VERSION := "rooms-1"
var kit := Kit.new()


static func stream(key: String, purpose: String) -> Rng:
	var digest := (key+"/"+purpose).sha256_text()
	return Rng.new(digest.left(15).hex_to_int(),digest.substr(15,15).hex_to_int())


static func _connect(graph: Dictionary, p: Vector2i, side: int, code := "I") -> void:
	var q: Vector2i = p + Kit.DIR[side]
	graph[p][side] = code
	graph[q][(side+2)%4] = code


## Kupiec ma obieg wokół podwórza, pozostałe rodziny dwie połączone amfilady.
static func _layout(family: String, k: int, rng: Rng) -> Dictionary:
	var merchant := family == "merchant"
	var w := 3 + int(k >= 6) + int(k >= 16)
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
		var sides := [1,3,0]
		for i in 3:
			var p: Vector2i = outside[i]
			graph[p] = "----"
			_connect(graph,p,sides[i])
			graph[p][(sides[i]+2)%4] = "X"
	return graph


func _fit(ids: Array, ports: String, rng: Rng) -> Dictionary:
	var options := []
	for id: String in ids:
		for variant in ["A","B"]:
			for turn in 4:
				if kit.fits(id,variant,turn,ports):
					options.append([id,variant,turn])
	if options.is_empty():
		return {}
	var chosen: Array = options[rng.next_u32()%options.size()]
	return kit.room(chosen[0],chosen[1],chosen[2],ports)


func build(family: String, k: int, seed_value: int, attempt := 0) -> Dictionary:
	if not FAMILIES.has(family) or k < 1 or k > FAMILIES[family].limit or attempt < 0 or attempt >= 8:
		return {}
	var key := "%s/%s/%d/%d/%d" % [VERSION,family,k,seed_value,attempt]
	var graph := _layout(family,k,stream(key,"graph"))
	var entries := []
	var edges := 0
	for p: Vector2i in graph:
		var ports: String = graph[p]
		if "X" in ports:
			entries.append(p)
		edges += 4 - ports.count("-") - ports.count("X")
	var front: Array = {"tavern":["S07","S01","B01"],"workshop":["B04","B05","B04"],"merchant":[]}[family]
	var depth := Audit.distances(graph,entries)
	var best := -1
	var candidates := []
	for p: Vector2i in graph:
		if p in entries or "P" in graph[p] or (p.y == 0 and p.x >= 0 and p.x < front.size()):
			continue
		if depth[p] > best:
			best = depth[p]
			candidates.clear()
		if depth[p] == best:
			candidates.append(p)
	if candidates.is_empty():
		return {}
	var target: Vector2i = candidates[stream(key,"objects").next_u32()%candidates.size()]
	var hidden: Vector2i = entries[stream(key,"knowledge").next_u32()%entries.size()]
	var rng := stream(key,"prefabs")
	var rooms := {}
	var merchant_hall := true
	var signature := [VERSION,family,k,hidden.x,hidden.y,target.x,target.y]
	for p: Vector2i in graph:
		var ports: String = graph[p]
		var ids: Array = FAMILIES[family].pool
		if p in entries:
			ids = ["E01"] if family == "tavern" else ["E05"]
		elif "P" in ports:
			ids = ["L06"] if "I" in ports else ["P03"]
		elif p == target:
			ids = [FAMILIES[family].goal]
		elif p.y == 0 and p.x >= 0 and p.x < front.size():
			ids = [front[p.x]]
		elif merchant_hall and family == "merchant":
			ids = ["S07"]
			merchant_hall = false
		var room := _fit(ids,ports,rng)
		if room.is_empty():
			return {}
		rooms[p] = room
		signature.append([p.x,p.y,room.id,room.variant,room.turns,ports,room.rows,room.stations[0].x,room.stations[0].y])
	var start: Vector2i = entries[1] if entries[0] == hidden else entries[0]
	var world := {"routes":Audit.routes(graph,start,target),"family":family,"k":k,"seed":seed_value,"attempt":attempt,"rooms":rooms,
		"entries":entries,"hidden":hidden,"target":target,"edges":edges>>1,"version":VERSION,
		"signature":JSON.stringify(signature).sha256_text()}
	return world if check(world) == "" else {}


func check(world: Dictionary) -> String:
	if not FAMILIES.has(world.family) or world.k < 1 or world.k > FAMILIES[world.family].limit:
		return "NO_TEMPLATE"
	if world.rooms.get(world.target,{}).get("id") != FAMILIES[world.family].goal:
		return "MISSING_TARGET"
	return Audit.check(world,kit)
