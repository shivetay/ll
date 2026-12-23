@tool
extends RefCounted

const Kit = preload("catalog.gd")
const Rng = preload("res://core/rng.gd")


static func size_for(family: String, k: int) -> Vector2i:
	if family in ["guild","palace"]:
		return Vector2i(4+int(k>=16)+int(k>=23),3)
	return Vector2i(3+int(k>=6)+int(k>=16)+int(k>=23),2)


static func _link(graph: Dictionary, p: Vector2i, side: int, code: String) -> void:
	var q: Vector2i = p+Kit.DIR[side]
	graph[p][side] = code
	graph[q][(side+2)%4] = code


static func _gate(graph: Dictionary, ids: Dictionary, p: Vector2i, side: int, id: String, code: String) -> void:
	var q: Vector2i = p+Kit.DIR[side]
	graph[q] = "----"
	_link(graph,p,side,code)
	graph[q][side] = "X"
	ids[q] = id


## Krużganek i pałac mają zewnętrzny obieg. W środku biegnie ścieżka ogrodowa.
static func _garden(family: String, k: int, w: int, graph: Dictionary, ids: Dictionary, rng: Rng) -> void:
	for x in w:
		ids[Vector2i(x,0)] = "S03"
		ids[Vector2i(x,2)] = "B05"
		ids[Vector2i(x,1)] = "P03" if x > 0 and x < w-1 else "L06"
		if x < w-1:
			for y in 3:
				_link(graph,Vector2i(x,y),1,"P" if y == 1 else "I")
	for x in [0,w-1]:
		for y in 2:
			_link(graph,Vector2i(x,y),2,"I")
	var gates := [Vector2i.ZERO,Vector2i(w-1,2),Vector2i(0,2)]
	for i in (3 if k<=10 else 2):
		ids[gates[i]] = "E05"
		graph[gates[i]][[0,2,3][i]] = "X"
	var goal_x := 1+rng.next_u32()%(w-2)
	if family == "palace":
		ids[Vector2i(2,0)] = "S06"
		_link(graph,Vector2i(1,0),1,"A")
		_link(graph,Vector2i(2,0),1,"A")
		ids[Vector2i(goal_x,2)] = "T02"
	else:
		ids[Vector2i(goal_x,2)] = "T01"
		ids[Vector2i(1,0)] = "B07"
		_link(graph,Vector2i(w-2,1),2,"P")
		ids[Vector2i(w-2,2)] = "L06"
		if goal_x == w-2:
			ids[Vector2i(1,2)] = "T01"


static func create(family: String, k: int, rng: Rng) -> Dictionary:
	var size := size_for(family,k)
	var w := size.x
	var graph := {}
	var ids := {}
	for y in size.y:
		for x in w:
			graph[Vector2i(x,y)] = "----"
	if size.y == 3:
		_garden(family,k,w,graph,ids,rng)
		return {"graph":graph,"ids":ids}
	var market := family == "market"
	var mixed := family in ["inn","warehouse"]
	var threshold := 1 if family == "warehouse" else w-2
	for x in w:
		var outside := market or (mixed and x <= threshold)
		for y in 2:
			var p := Vector2i(x,y)
			ids[p] = "L05" if outside else "B05"
			if mixed and x == threshold:
				ids[p] = "D04"
			if x < w-1:
				_link(graph,p,1,"P" if market or (mixed and x < threshold) else "I")
		var cross := x == 0 or x == w-1 or (mixed and x == threshold)
		if family == "castle" and x == w/2:
			cross = true
		if family in ["warehouse","townhall","market"] and rng.next_u32()%2 == 1:
			cross = true
		if cross:
			_link(graph,Vector2i(x,0),2,"P" if outside else "I")
	var west := "E03" if market else ("E05" if not mixed else ("E04" if family == "inn" else "E06"))
	_gate(graph,ids,Vector2i.ZERO,3,west,"P" if market or mixed else "I")
	_gate(graph,ids,Vector2i(w-1,1),1,"E03" if market else "E05","P" if market else "I")
	if k <= 10:
		_gate(graph,ids,Vector2i(0,1),2,"E03" if market or mixed else "E05","P" if market or mixed else "I")
	var mid := 1+rng.next_u32()%(w-2)
	match family:
		"market":
			for x in w:
				ids[Vector2i(x,0)] = "P01"
			ids[Vector2i(mid,1)] = "P02"
		"inn":
			ids[Vector2i(w-1,0)] = "S01"
			ids[Vector2i(w-1,1)] = "B01"
		"warehouse":
			ids[Vector2i(w-1,0)] = "S07"
		"manor":
			ids[Vector2i(0,0)] = "S08"
			ids[Vector2i(1,0)] = "L07"
			ids[Vector2i(2,0)] = "S08"
			_link(graph,Vector2i.ZERO,1,"A")
			_link(graph,Vector2i.RIGHT,1,"A")
			ids[Vector2i(mid,1)] = "T05"
		"townhall":
			ids[Vector2i.ZERO] = "S02"
			ids[Vector2i.RIGHT] = "T04"
			ids[Vector2i(2,0)] = "S05"
			ids[Vector2i(1,1)] = "B07"
			_link(graph,Vector2i.RIGHT,2,"I")
		"exchange":
			ids[Vector2i(mid,0)] = "T08"
			ids[Vector2i(mid-1,0)] = "S07"
			ids[Vector2i(mid,1)] = "T02"
		"castle":
			ids[Vector2i.ZERO] = "S02"
			ids[Vector2i.RIGHT] = "T04"
			ids[Vector2i(mid,1)] = "T01"
			ids[Vector2i(w-1,0)] = "S08"
	return {"graph":graph,"ids":ids}
