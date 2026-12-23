@tool
extends RefCounted

const Maps = preload("generator.gd")
const Schedule = preload("schedule.gd")
const DATA = preload("res://data/maps/world.json")
const CATALOG = preload("res://data/maps/catalog.json")
const STEP := Schedule.STEP
## Pierwsza grupa obsługuje zlecenie, druga zapewnia usługę. Pozostałe role to tło.
const CAST := {
	"tavern":[["N10","N11"],["N01","N02","N32","N33"]],
	"merchant":[["N13"],["N05","N12","N31"]],
	"workshop":[["N07","N08"],["N09","N34","N35"]],
	"market":[["N21","N36"],["N04","N30","N34"]],
	"inn":[["N27","N28"],["N10","N11","N23"]],
	"warehouse":[["N02"],["N05","N09","N25"]],
	"guild":[["N16","N20"],["N17","N18","N29"]],
	"manor":[["N13"],["N12","N15","N33"]],
	"townhall":[["N19","N14"],["N03","N20","N24"]],
	"exchange":[["N06"],["N05","N31","N35"]],
	"palace":[["N12","N15"],["N13","N30","N14"]],
	"castle":[["N24","N26"],["N22","N23","N25","N27"]]}


## Goście rodziny mogą odwiedzić wskazane strefy poza swoim miejscem pracy.
## Tylko w tle, bez przejmowania obowiązkowej obsługi.
const VISITS := {"N17":["T01"],"N26":["T04"],"N28":["L05","S01"],
	"N29":["S03"],"N30":["P01","S06"],"N36":["P01"]}


static func _furniture(room: Dictionary, corner: int) -> Vector2i:
	var inset := 2 if CATALOG.data[room.id].props[corner] == "C" else 1
	return Maps.Kit.rotate(Vector2i(inset if corner%2 == 0 else 11-inset,
		inset if corner < 2 else 11-inset),room.turns)


static func objects(map: Dictionary) -> Dictionary:
	var result := {}
	var positions: Array = map.rooms.keys()
	positions.sort()
	for p: Vector2i in positions:
		var room: Dictionary = map.rooms[p]
		var data: Dictionary = DATA.data.rooms[room.id]
		var prefix := "%d/%d/" % [p.x,p.y]
		for i in 4:
			if data.furniture[i] != null:
				result[prefix+"M"+str(i)] = {"type":data.furniture[i],"cell":p*12+_furniture(room,i),"room":p}
		var items: Array = data[room.variant]
		for i in items.size():
			var slot := 0 if i == 0 else 2
			result[prefix+"I"+str(slot)] = {"type":items[i],"cell":p*12+room.stations[slot],"room":p}
		if not data.extra.is_empty():
			result[prefix+"I3"] = {"type":data.extra[0],"cell":p*12+room.stations[3],"room":p}
	return result


static func _staff(map: Dictionary, day: int, items: Dictionary) -> Array:
	var parent := Schedule.paths(map)
	var cast: Array = CAST[map.family]
	var key := "staff-1/"+str(map.signature)
	var rng := Maps.stream(key,"actors")
	var occupied := {}
	var actors := []
	var roles := [cast[0],cast[1]]
	var extra := 1+int(map.k>=6)+int(map.k>=11)+int(map.k>=16)+int(map.k>=23)
	var background: Array = DATA.data.actors.keys()
	background.sort()
	for i in extra:
		roles.append(background)
	for role in roles.size():
		var options := []
		var best := -1
		for id: String in roles[role]:
			if occupied.has(id):
				continue
			var a: Dictionary = DATA.data.actors[id]
			var phase := (day-1+id.substr(1).to_int())%7
			if role >= 2 and phase == 6:
				continue
			for ref: String in items:
				var obj: Dictionary = items[ref]
				if not ref.ends_with("I0") and not ref.ends_with("I2"):
					continue
				if occupied.has(ref) or not parent.has(obj.cell):
					continue
				var room: Dictionary = map.rooms[obj.room]
				var site: String = room.id+room.variant
				var score := 10 if site == a.home else (8 if site == a.away else 0)
				if role < 2 and score == 0:
					if room.id == a.home.left(3) or room.id == a.away.left(3):
						score = 5
					elif room.id in ["L05","D04","L07","L06"] or room.id.begins_with("E"):
						continue
				if role >= 2 and score == 0:
					if not (id in cast[0] or id in cast[1]) or room.id not in VISITS.get(id,[]):
						continue
					score = 10
				if role == 0 and obj.room == map.target:
					score += 3
				if score > best:
					best = score
					options.clear()
				if score == best:
					options.append([id,ref,phase])
		if options.is_empty():
			if role < 2:
				return []
			break
		var choice: Array = options[rng.next_u32()%options.size()]
		var actor_id: String = choice[0]
		var ref: String = choice[1]
		var shift: String = DATA.data.actors[actor_id].shift
		var post: Vector2i = items[ref].cell
		var jitter := Maps.stream(key+"/day/"+str(day),actor_id).next_u32()%5-2
		var blocks := Schedule.blocks(day,int(DATA.data.shifts[shift]),Schedule.path(parent,post),
			role >= 2 and choice[2] == 5,jitter)
		if blocks.is_empty():
			return []
		occupied[ref] = true
		occupied[actor_id] = true
		actors.append({"id":actor_id,"object":ref,"post":post,"shift":shift,"blocks":blocks})
	return actors


static func populate(map: Dictionary, day: int) -> Dictionary:
	if day < 1 or day > 9999 or Maps.new().check(map) != "":
		return {}
	var items := objects(map)
	var staff := _staff(map,day,items)
	if staff.is_empty():
		return {}
	var start := (day-1)*1440
	var known: Array = map.entries.duplicate()
	known.erase(map.hidden)
	known.sort()
	var facts := []
	for topic in ["gate","shift"]:
		facts.append({"topic":topic,"source":"scout","owner":map.signature,"from":start+720,
			"until":start+2160,"invalidated_by":"layout" if topic=="gate" else "schedule"})
	return {"map":map,"objects":items,"day":day,"staff":staff,"facts":facts,
		"client":{"target":map.target,"entries":known,"staff":[]}}


static func at(actor: Dictionary, second: int) -> Dictionary:
	return Schedule.at(actor,second)


## Szkic zawiera tylko jawne punkty. Nigdy nie przekazujemy klientowi geometrii autora.
static func scout(w: Dictionary) -> Array:
	var result: Array = w.facts.duplicate(true)
	var actor: Dictionary = w.staff[0]
	for fact: Dictionary in result:
		if fact.topic == "gate":
			fact.value = w.map.hidden
		else:
			fact.value = {"id":actor.id,"start":actor.blocks[1].start,"end":actor.blocks[1].end}
	return result


static func player(w: Dictionary, minute: int, observations: Array = []) -> Dictionary:
	var result: Dictionary = w.client.duplicate(true)
	for fact: Dictionary in observations:
		if minute < fact.from or minute >= fact.until or fact.owner != w.map.signature:
			continue
		if fact.topic == "gate" and fact.value not in result.entries:
			result.entries.append(fact.value)
		elif fact.topic == "shift" and fact.from/1440 == w.day-1 and fact.value not in result.staff:
			result.staff.append(fact.value.duplicate(true))
	return result
