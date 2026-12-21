extends RefCounted

const Graph = preload("stage_graph.gd")
const Solo = preload("res://sim/time/solo_time.gd")
const World = preload("res://sim/time/world_time.gd")
const TERMS = preload("res://data/contract_catalogue.gd").TERMS


static func active(s: Dictionary) -> bool:
	return s.get("contract",{}).get("status") == "active"


static func offer(id: String, start: int, level: int, guild: int) -> Dictionary:
	return {"id":id,"start":start,"deadline":start+TERMS.minutes,"level":level,"guild":guild,
		"terms":TERMS.duplicate(true),"key":id+"/key","receipt":"","status":"active","closed":-1,
		"scout":-1,"proofs":[]}


static func slack(s: Dictionary) -> int:
	return s.contract.deadline - s.minute - (2-s.contract.proofs.size()) * World.DAY


static func weight(c: Dictionary) -> int:
	var total := 0
	for proof in c.proofs:
		total += c.terms.graph[proof.stage][0]
	return total


static func apply(s: Dictionary, op: String, target: String, id: String) -> bool:
	if not is_same(s.get("trained"),true) or not s.has("hero"):
		return false
	if op == "accept":
		if s.has("contract") or target != TERMS.version or id.is_empty() \
				or s.minute > World.MAX_MINUTE - TERMS.minutes or not Graph.valid(TERMS.graph):
			return false
		s.contract = offer(id,s.minute,s.profile.level,s.hero.guild)
		return true
	if not s.get("k4",{}).get("pending",{}).is_empty():
		return false
	if not active(s) or s.contract.id != target or s.minute >= s.contract.deadline:
		return false
	if op == "abandon":
		_close(s.contract,"abandoned",s.minute)
		return true
	if op == "scout" and s.contract.scout == -1 and s.contract.proofs.is_empty() and slack(s) >= 720:
		var clock := Solo.new(s.minute,s.fatigue,s.profile.gold)
		if clock.act("scout"):
			if s.has("k4"):
				s.k4.draft = {}
			s.contract.scout = s.minute
			s.minute = clock.minute
			s.fatigue = clock.fatigue
			return true
	return false


static func _close(c: Dictionary, status: String, minute: int) -> void:
	c.status = status
	c.closed = minute
	c.receipt = c.key


static func expire(s: Dictionary) -> void:
	if active(s) and s.minute >= s.contract.deadline:
		_close(s.contract,"expired",s.contract.deadline)


## Granica z symulacją. Interfejs nie wystawia dowodów wizyt.
static func record(s: Dictionary, id: String, visit: String, stage: String, entry: int, seconds: int, key: String, talk: Array = []) -> bool:
	if not active(s) or id != s.contract.id or visit.is_empty() or seconds <= 0 or stage not in ["signature","copy"]:
		return false
	var c: Dictionary = s.contract
	var t: Dictionary = c.terms
	var done := []
	for proof in c.proofs:
		if proof.visit == visit:
			return false
		done.append(proof.stage)
	## Bieżąca wizyta musi zostawić czas na wszystkie pozostałe etapy.
	if slack(s) < 0:
		return false
	if not Graph.ready(t.graph,stage,done) or not World.fits_block(s.minute,entry,seconds,c.deadline) \
			or not World.fits_window(entry,seconds,t.open[0],t.open[1]):
		return false
	if stage == "signature":
		var local: int = World.at(entry).clock * 60
		if not talk.is_empty() and (talk.size() != 2 or not talk[0] is int or not talk[1] is int \
				or talk[0] < 0 or talk[1] <= talk[0] or talk[1] > seconds):
			return false
		if key != "" or local + (0 if talk.is_empty() else talk[0]) < t.talk[0]*60 \
				or local + (seconds if talk.is_empty() else talk[1]) >= t.talk[1]*60:
			return false
	elif key != c.key or not Graph.ready(t.graph,"return",done+[stage]):
		return false
	c.proofs.append({"visit":visit,"stage":stage,"start":s.minute,"entry":entry,"seconds":seconds})
	if not talk.is_empty():
		c.proofs.back()["talk"] = talk.duplicate()
	s.minute += World.DAY
	if stage == "copy":
		_close(c,"done",s.minute)
	else:
		expire(s)
	return true


## Odtwórz chronologię, w tym obowiązkowy kwit zwrotu, bez ponawiania wypłat.
static func valid(s: Dictionary) -> bool:
	if not s.has("contract"):
		return true
	var c: Variant = s.contract
	if not c is Dictionary or not s.has("hero") or not is_same(s.get("trained"),true) \
			or not c.get("id") is String or c.id.is_empty() or not c.get("proofs") is Array or c.proofs.size() > 2:
		return false
	for field in ["level","guild","start","scout","closed","deadline"]:
		if not c.get(field) is int:
			return false
	if c.start < 0 or c.start > s.minute or c.start > World.MAX_MINUTE-TERMS.minutes \
			or c.level not in range(1,31) or c.guild not in range(6):
		return false
	var replay := {"minute":c.start,"contract":offer(c.id,c.start,c.level,c.guild)}
	if c.scout != -1:
		if c.scout != c.start:
			return false
		replay.contract.scout = c.start
		replay.minute += 720
	for p in c.proofs:
		if not p is Dictionary or not p.get("visit") is String or not p.get("stage") is String \
				or not p.get("start") is int or not p.get("entry") is int or not p.get("seconds") is int \
				or p.start < replay.minute or p.start > s.minute or p.seconds > 86400:
			return false
		replay.minute = p.start
		var key: String = replay.contract.key if p.stage == "copy" else ""
		if not p.get("talk",[]) is Array or not record(replay,c.id,p.visit,p.stage,p.entry,p.seconds,key,p.get("talk",[])):
			return false
	if replay.minute > s.minute:
		return false
	if c.get("status") == "failed" and active(replay) and c.closed >= replay.minute \
			and c.closed <= s.minute and c.closed <= replay.contract.deadline and s.has("k4"):
		_close(replay.contract,"failed",c.closed)
	if c.get("status") == "abandoned" and active(replay) and c.closed >= replay.minute \
			and c.closed <= s.minute and c.closed < replay.contract.deadline:
		_close(replay.contract,"abandoned",c.closed)
	replay.minute = s.minute
	expire(replay)
	return replay.contract == c
