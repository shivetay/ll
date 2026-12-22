extends RefCounted

const Cards = preload("res://data/interaction_actions.gd")
const Graph = preload("res://sim/map/route_graph.gd")
const Solo = preload("res://sim/time/solo_time.gd")
const Effects = preload("visit_effects.gd")

var _state: Dictionary
var _hero: Dictionary
var _effects: Effects


func _init(state: Dictionary, hero: Dictionary, effects: Effects) -> void:
	_state = state
	_hero = hero
	_effects = effects


static func _cell(pair: Array) -> Vector2i:
	return Vector2i(pair[0],pair[1])


## Przeszkody są nakładką na stały układ. Kolejna wizyta używa tych samych pól.
func route(start: String, goal: String) -> Dictionary:
	var graph := Graph.new(_state.rows,_state.points,1)
	for id: String in _state.sites:
		var site: Dictionary = _state.sites[id]
		if site.kind == "movable":
			graph.blocked[_cell(site.cell)] = id
	return graph.route(start,goal)


func contact(q: Dictionary, position: Vector2i) -> String:
	var site: Dictionary = _state.get("sites",{}).get(q.target,{})
	if not site.get("known",false) or not site.get("available",true) or site.kind != Cards.ROWS[q.action].kind:
		return "UNAVAILABLE"
	if position.distance_squared_to(_cell(site.cell)) > (1 if q.action == "A24" else 0):
		return "RANGE"
	if q.has("source") and q.source != site.cell:
		return "STALE_INFO"
	return ""


func _destination(q: Dictionary, site: Dictionary, position: Vector2i) -> String:
	if _hero.get("strength",0) < 3:
		return "SKILL"
	if site.get("moved",false) or q.item != "" or not site.has("to"):
		return "TARGET"
	var dest := _cell(site.to)
	if _cell(site.cell).distance_squared_to(dest) != 1 or site.to != q.get("dest",site.to):
		return "TARGET"
	if dest.y < 0 or dest.y >= _state.rows.size() or dest.x < 0 or dest.x >= _state.rows[dest.y].length() \
			or _state.rows[dest.y][dest.x] != ".":
		return "BLOCKED"
	if position == dest or position == _cell(site.cell):
		return "OCCUPIED"
	for actor: Dictionary in _state.holders.values():
		if actor.get("available",true) and actor.cell == site.to:
			return "OCCUPIED"
	for dog: Effects.Dog in _effects.dogs.values():
		if dog.cell == dest:
			return "OCCUPIED"
	for other: Dictionary in _state.sites.values():
		if other.cell == site.to:
			return "OCCUPIED"
	q.dest = site.to.duplicate()
	return ""


func _check(q: Dictionary, position: Vector2i) -> String:
	var error := contact(q,position)
	if error != "":
		return error
	var site: Dictionary = _state.sites[q.target]
	if q.action == "A24":
		return _destination(q,site,position)
	var stage: Dictionary = _state.get("stages",{}).get(q.target,{})
	if stage.get("kind") != Cards.ROWS[q.action].stage or _state.proofs.has(stage.id) \
			or stage != q.get("stage",stage):
		return "STAGE"
	if not site.get("accepts",true):
		return "REFUSED"
	var item: Dictionary = _state.items.get(q.item,{})
	if item.get("owner") != "bag":
		return "MISSING"
	if q.action == "A22":
		if stage.item != q.item or stage.recipient != site.get("recipient"):
			return "TARGET"
	else:
		var original: Dictionary = _state.items.get(stage.original,{})
		if stage.original == q.item or site.get("original") != stage.original or original.get("owner") != q.target \
				or item.get("replica_of") != stage.original:
			return "TARGET"
		if q.item != stage.item and (not item.get("personal",false) or _hero.get("cunning",0) < 5):
			return "SKILL"
		if _state.bag.mass - item.mass + original.mass > _effects.capacity():
			return "HEAVY"
	q.stage = stage.duplicate(true)
	return ""


func begin(q: Dictionary, position: Vector2i) -> String:
	var error := _check(q,position)
	if error != "":
		return error
	q.source = _state.sites[q.target].cell.duplicate()
	var row: Dictionary = Cards.ROWS[q.action]
	var clock := Solo.new(0,_hero.get("fatigue",0))
	var strong: bool = _hero.get("strong",false) or _hero.get("strength",0) >= 5
	q.end_s = q.start_s + clock.physical(row.seconds,strong,q.start_s,_effects.dragon_end())[2]
	q.noise = row.noise
	return ""


func finish(q: Dictionary, position: Vector2i) -> String:
	var error := _check(q,position)
	if error != "":
		return error
	var site: Dictionary = _state.sites[q.target]
	if q.action == "A24":
		site.cell = q.dest.duplicate()
		site.moved = true
		return "OK"
	## Wszystkie warunki sprawdzone przed pierwszą zmianą właściciela.
	var item: Dictionary = _state.items[q.item]
	var proof := {"site":q.target,"item":q.item,"kind":q.stage.kind}
	item.owner = q.target
	_state.bag.mass -= item.mass
	if q.action == "A22":
		_state.bag.free += 1
		proof.recipient = site.recipient
	else:
		var original: Dictionary = _state.items[q.stage.original]
		original.owner = "bag"
		_state.bag.mass += original.mass
		site.original = q.item
		proof.original = q.stage.original
	_state.proofs[q.stage.id] = proof
	return "OK"
