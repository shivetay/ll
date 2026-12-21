extends RefCounted

const City = preload("city.gd")
const World = City.World
const PEOPLE := ["Borys","Wiktor","Miedzianek"]
const MEMORY := 4320


static func valid(s: Dictionary) -> bool:
	var entries: Variant = s.get("echoes",{})
	if not entries is Dictionary:
		return false
	for id: Variant in entries:
		var e: Variant = entries[id]
		if not id is String or id.is_empty() or not e is Dictionary or not e.get("people") is Dictionary \
				or not e.get("yard") is bool or not e.get("root") is String or not entries.has(e.root) \
				or e.get("contract") not in ["ACTIVE","DONE","FAILED"] or e.get("result") not in ["CAUGHT","ESCAPE","SUCCESS","PARTIAL"]:
			return false
		for field: String in ["at","heat","alert","alarm"]:
			if not e.get(field) is int or e[field] < 0 or e[field] > World.MAX_MINUTE:
				return false
		if e.has("final_alert") and (e.contract != "ACTIVE" or not e.final_alert is int \
				or e.final_alert < 0 or e.final_alert > e.alert):
			return false
		if e.alert > 100 or e.alarm > 3 or not e.get("rumours") is Dictionary:
			return false
		for who: Variant in e.people:
			if who not in PEOPLE or not e.people[who] is int or e.people[who] < e.at or e.people[who] > s.minute:
				return false
		for receiver: Variant in e.rumours:
			var sender: Variant = e.rumours[receiver]
			if receiver not in ["Borys","Wiktor"] or sender not in ["Borys","Wiktor"] or sender == receiver or not e.people.has(sender):
				return false
	for id: String in entries:
		var e: Dictionary = entries[id]
		var parent: Dictionary = entries[e.root]
		if parent.root != e.root or parent.yard != e.yard or parent.at > e.at:
			return false
		if id != e.root and (parent.contract != "ACTIVE" or e.contract == "ACTIVE"):
			return false
	return true


static func alert(s: Dictionary, id: String, minute: int) -> int:
	var row: Dictionary = s.get("echoes",{}).get(id,{})
	if row.is_empty():
		return 0
	if row.has("final_alert"):
		return row.final_alert
	if row.contract != "ACTIVE":
		return row.alert
	## Pierwszy świt zamyka dzień incydentu, dopiero drugi rozlicza pełną dobę.
	var days := maxi(0,minute / World.DAY - row.at / World.DAY - 1)
	return maxi(0,row.alert - 10*days)


static func abandon(s: Dictionary, id: String) -> bool:
	var row: Dictionary = s.get("echoes",{}).get(id,{})
	if row.get("contract") != "ACTIVE" or row.has("final_alert"):
		return false
	row.final_alert = alert(s,id,s.minute)
	return true


static func record(s: Dictionary, r: Dictionary, parent := "") -> void:
	if not r.has("visit_id") or r.get("dry",false) or not r.has("outcome"):
		return
	if not s.has("echoes"):
		s.echoes = {}
	var id: String = r.visit_id
	if s.echoes.has(id):
		return
	var at: int = s.minute if City.allowed(s) else r.get("return_min",s.minute)
	var root := id
	var value := 0
	if r.number == 2 and s.echoes.has(parent) and s.echoes[parent].contract == "ACTIVE" \
			and s.echoes[parent].yard == r.courtyard:
		root = parent
		value = alert(s,parent,at)
	if r.peak_alarm >= 2:
		value += 25
	if r.outcome == "CAUGHT" and r.contract == "ACTIVE":
		value += 40
	## M1 ma jedne drzwi i jedno światło. Liczymy wyłącznie jawne skutki.
	var effects: Dictionary = r.effects if r.get("effects") is Dictionary else {}
	if effects.get("trace",false):
		value += 25
	elif effects.get("door",false):
		value += 5
	if effects.get("dark",false):
		value += 5
	s.echoes[id] = {"root":root,"at":at,"yard":r.courtyard,"contract":r.contract,
		"result":r.outcome,"alarm":r.peak_alarm,"alert":mini(value,100),"heat":s.profile.heat,"people":{},"rumours":{}}


static func tell(s: Dictionary, id: String, who: String) -> bool:
	if not City.allowed(s) or who not in PEOPLE or not City.present(who,s.minute):
		return false
	var e: Dictionary = s.get("echoes",{}).get(id,{})
	if e.is_empty() or e.people.has(who) or s.minute < e.at:
		return false
	e.people[who] = s.minute
	## Jedno źródło (wizyta) i jedno przekazanie w trakcie wspólnego dyżuru.
	if who in ["Borys","Wiktor"]:
		var other := "Wiktor" if who == "Borys" else "Borys"
		if City.present(other,s.minute) and not e.people.has(other) and not e.rumours.has(other):
			e.rumours[other] = who
	return true


static func remembers(s: Dictionary, id: String, who: String, minute: int) -> bool:
	var row: Dictionary = s.get("echoes",{}).get(id,{})
	if row.is_empty():
		return false
	var source: String = who if row.people.has(who) else row.rumours.get(who,"")
	if not row.people.has(source):
		return false
	var duration := MEMORY if source == who else World.DAY
	return minute >= row.people[source] and minute < row.people[source]+duration


static func snapshot(s: Dictionary, id: String, days: int) -> Dictionary:
	var entries: Dictionary = s.get("echoes",{})
	if not entries.has(id):
		return {}
	var then: Dictionary = entries[id]
	var latest := id
	for other: String in entries:
		if entries[other].root == then.root and other != then.root:
			latest = other
	var now: int = maxi(s.minute,entries[latest].at)
	var future := mini(World.MAX_MINUTE,now+clampi(days,1,7)*World.DAY)
	return {"then":then.duplicate(true),"now":now,"future":future,"current":alert(s,latest,now),
		"forecast":alert(s,latest,future),"heat":s.profile.heat,"contract":"ABANDONED" if entries[latest].has("final_alert") else entries[latest].contract}
