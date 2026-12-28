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
	"merchant":[["N13"],["N05","N16","N31","N32"]],
	"workshop":[["N07","N08"],["N09","N34","N35"]],
	"market":[["N21","N36"],["N04","N30","N34"]],
	"inn":[["N27","N28"],["N10","N11","N23"]],
	"warehouse":[["N02","N25"],["N05","N09","N25"]],
	"guild":[["N16","N20"],["N17","N18","N29"]],
	"manor":[["N13"],["N12","N15","N33"]],
	"townhall":[["N19","N14"],["N03","N20","N24"]],
	"exchange":[["N06"],["N05","N31","N35"]],
	"palace":[["N12","N15"],["N13","N30","N14"]],
	"castle":[["N24","N26"],["N22","N23"]]}


## Goście rodziny mogą odwiedzić wskazane strefy poza swoim miejscem pracy.
## Tylko w tle, bez przejmowania obowiązkowej obsługi.
const VISITS := {"N17":["T01"],"N26":["T04"],"N28":["L05","S01"],
	"N29":["S03"],"N30":["P01","S06"],"N36":["P01"]}


## Dodatkowe dyżury poza dokładnymi wariantami home/away z katalogu.
## Para moduł/interakcja nie rozszerza uprawnień na cały pokój.
const DUTIES := {
	"N02":["E06/I10"],"N03":["S02/I09"],"N05":["S07/I23","B05/I31"],
	"N06":["T08/I30"],"N11":["B01/I18"],
	"N12":["S08/I27","S06/I27"],"N13":["T02/I24","S08/I05","S08/I27"],
	"N15":["S08/I27","S06/I27"],"N16":["T01/I33"],"N18":["L06/I20"],
	"N19":["B07/I24"],"N20":["T01/I33"],"N22":["S02/I09"],
	"N23":["E05/I08","E05/I09"],"N24":["T04/I02","S02/I09"],
	"N25":["E06/I11"],"N26":["T04/I02"],"N31":["B05/I06"],
	"N32":["S01/I23","L06/I20"],"N34":["P01/I18"],"N35":["B04/I30"]}


static func _has_id(evidence: Dictionary, key: String) -> bool:
	return evidence.get(key) is String and not evidence[key].strip_edges().is_empty()


static func _extra_allowed(kind: String, evidence: Dictionary) -> bool:
	match kind:
		"I37":
			return _has_id(evidence,"original") and _has_id(evidence,"delivered_replica") \
				and evidence.original != evidence.delivered_replica
		"I38":
			return evidence.get("delivery","") in ["send","receive"] \
				and _has_id(evidence,"shipment") and evidence.shipment == evidence.get("expected_shipment") \
				and _has_id(evidence,"recipient") and evidence.recipient == evidence.get("expected_recipient")
		"I39":
			return evidence.get("hideout","") in ["known","discoverable"]
		"I40":
			return _has_id(evidence,"light") and evidence.get("light_action") == true
	return false


static func _furniture(room: Dictionary, corner: int) -> Vector2i:
	var inset := 2 if CATALOG.data[room.id].props[corner] == "C" else 1
	return Maps.Kit.rotate(Vector2i(inset if corner%2 == 0 else 11-inset,
		inset if corner < 2 else 11-inset),room.turns)


static func objects(map: Dictionary, evidence: Dictionary = {}) -> Dictionary:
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
		if not data.extra.is_empty() and _extra_allowed(data.extra[0],evidence.get(p,{})):
			result[prefix+"I3"] = {"type":data.extra[0],"cell":p*12+room.stations[3],"room":p}
	return result


static func _staff(map: Dictionary, day: int, items: Dictionary) -> Array:
	var parent := Schedule.paths(map)
	var cast: Array = CAST[map.family]
	var key := "staff-2/"+str(map.signature)
	var rng := Maps.stream(key,"actors")
	var occupied := {}
	var reserved := {}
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
					if (room.id+"/"+obj.type) not in DUTIES.get(id,[]):
						continue
					score = 5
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
		var cell: Vector2i = items[ref].cell
		var found := false
		for direction: Vector2i in Maps.Kit.DIR:
			var post := cell+direction
			var local: Vector2i = post-items[ref].room*12
			if local.x in range(4,8) or local.y in range(4,8):
				continue
			if not parent.has(post) or reserved.has(post):
				continue
			reserved[post] = true
			actors.append({"id":actor_id,"object":ref,"post":post,"shift":DATA.data.actors[actor_id].shift,
				"short_day":role >= 2 and choice[2] == 5})
			found = true
			break
		if not found:
			return []
		occupied[ref] = true
		occupied[actor_id] = true
	# Zajęte pola mogą kończyć marsz. Nie mogą prowadzić do innego stanowiska.
	parent = Schedule.paths(map,reserved)
	for obj: Dictionary in items.values():
		if obj.type.begins_with("I") and not parent.has(obj.cell):
			return []
	for actor: Dictionary in actors:
		var jitter := Maps.stream(key+"/day/"+str(day),actor.id).next_u32()%5-2
		var blocks := Schedule.blocks(day,int(DATA.data.shifts[actor.shift]),Schedule.path(parent,actor.post),
			actor.short_day,jitter)
		if blocks.is_empty():
			return []
		actor.blocks = blocks
	return actors


static func populate(map: Dictionary, day: int, evidence: Dictionary = {}) -> Dictionary:
	if day < 1 or day > 9999 or Maps.new().check(map) != "":
		return {}
	var items := objects(map,evidence)
	var staff := _staff(map,day,items)
	if staff.is_empty():
		return {}
	var known: Array = map.entries.duplicate()
	known.erase(map.hidden)
	known.sort()
	return {"map":map,"objects":items,"day":day,"staff":staff,"facts":sources(map,day),
		"client":{"target":map.target,"entries":known,"staff":[]}}


static func sources(map: Dictionary, day: int) -> Array:
	var start := (day-1)*1440
	var facts := []
	for topic in ["gate","shift"]:
		facts.append({"topic":topic,"source":"scout","owner":map.signature,"from":start+720,
			"until":start+(2160 if topic=="gate" else 1440),"invalidated_by":"layout" if topic=="gate" else "schedule"})
	return facts


static func at(actor: Dictionary, second: int) -> Dictionary:
	return Schedule.at(actor,second)


static func _shift(w: Dictionary) -> Dictionary:
	if w.staff.is_empty():
		return {}
	var actor: Dictionary = w.staff[0]
	return {"id":actor.id,"start":actor.blocks[1].start,"end":actor.blocks[1].end}


## Fakt A08 ma własny czas uzyskania, niezależny od porannej zmiany obsady.
static func gate_at(w: Dictionary, minute: int) -> Dictionary:
	if minute < 720 or minute >= 9999*1440:
		return {}
	for fact: Dictionary in w.facts:
		if fact.topic == "gate":
			return {"topic":"gate","source":"scout","owner":w.map.signature,"value":w.map.hidden,
				"from":minute,"until":minute+1440,"invalidated_by":"layout"}
	return {}


static func scout(w: Dictionary) -> Array:
	var result: Array = w.facts.duplicate(true)
	for fact: Dictionary in result:
		if fact.topic == "gate":
			fact.value = w.map.hidden
		else:
			fact.value = _shift(w)
	return result


## Szkic zawiera tylko jawne punkty. Nigdy nie przekazujemy klientowi geometrii autora.
static func player(w: Dictionary, minute: int, observations: Array = []) -> Dictionary:
	var result: Dictionary = w.client.duplicate(true)
	for fact: Dictionary in observations:
		if minute < fact.from or minute >= fact.until or fact.owner != w.map.signature:
			continue
		if fact.topic == "gate" and fact.value not in result.entries:
			result.entries.append(fact.value)
		elif fact.topic == "shift" and fact.from/1440 == minute/1440 \
				and fact.value == _shift(w) and fact.value not in result.staff:
			result.staff.append(fact.value.duplicate(true))
	return result
