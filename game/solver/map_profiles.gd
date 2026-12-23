@tool
extends RefCounted

const Access = preload("res://sim/maps/approaches.gd")
const World = preload("res://sim/maps/world.gd")
const Solo = preload("res://sim/time/solo_time.gd")
const Player = preload("res://meta/player.gd")
const Economy = preload("res://meta/economy.gd")
const Workshop = preload("res://data/workshop.gd")


## Z odczytanego stanu bierzemy wyłącznie dane potrzebne do próby. Bez zmian w zapisie.
static func snapshot(s: Dictionary) -> Dictionary:
	if not s.get("hero") is Dictionary or not s.hero.get("kit") is Dictionary \
			or not s.get("profile") is Dictionary or not s.hero.kit.get("picks",0) is int \
			or s.hero.kit.get("picks",0) not in range(Workshop.MAX_STOCK+1):
		return {}
	var p := {"level":s.profile.get("level"),"guild":s.hero.get("guild"),"gold":s.profile.get("gold"),
		"minute":s.get("minute"),"fatigue":s.get("fatigue")}
	for key: String in p:
		if not p[key] is int:
			return {}
	if p.level not in range(1,31) or p.guild not in range(Player.OFFER.size()) or p.gold < 0 \
			or p.fatigue not in range(101) or p.minute < 0 or p.minute >= 9999*1440 or not Economy.valid(s):
		return {}
	var stock := Economy.stock(s)
	p.hp = 0 if stock.selected == "" else stock.tools[stock.selected].hp
	return p


static func _try(w: Dictionary, p: Dictionary, gate: Dictionary, deadline: int, scout: bool) -> Dictionary:
	var clock := Solo.new(p.minute,p.fatigue,p.gold)
	if scout:
		if not clock.act("scout") or clock.minute+1440 > deadline:
			return {"code":"TIME_WINDOW","plans":[],"rejected":[]}
		gate = World.gate_at(w,clock.minute)
	if gate.is_empty():
		return {"code":"FACT_UNAVAILABLE","plans":[],"rejected":[]}
	var result := Access.run(w,{"scout":true,"wait_min":clock.minute-gate.from,
		"deadline_min":deadline,"uses":int(p.hp >= 10),"fatigue":clock.fatigue},gate)
	result.scout_min = clock.minute-p.minute
	result.cost = p.gold-clock.gold
	result.fatigue = clock.fatigue
	result.eligible = result.get("threshold",{}).get("eligible",0)
	if result.has("threshold"):
		for plan: Dictionary in result.plans:
			plan.hp_after = p.hp-(Workshop.WEAR if plan.method == "force" else 0)
	return result


static func _player(w: Dictionary, p: Dictionary, deadline: int, evidence: Dictionary, allow_scout: bool) -> Dictionary:
	if p.is_empty() or p.minute/1440+1 != w.day:
		return {"code":"BAD_PROFILE"}
	if w.map.k > Player.OFFER[p.guild]:
		return {"code":"RANK_LIMIT"}
	if w.map.k > p.level+3:
		return {"code":"LEVEL_LIMIT"}
	if p.minute+1440 > deadline:
		return {"code":"TIME_WINDOW"}
	var known := {"code":"FACT_UNAVAILABLE"}
	if evidence.get("from") is int and evidence.from <= p.minute and evidence.from > p.minute-1440 \
			and evidence == World.gate_at(w,evidence.from):
		known = _try(w,p,evidence,deadline,false)
		if known.code == "PLAN_OK" or p.minute+2160 > deadline:
			return known
	return _try(w,p,{},deadline,true) if allow_scout else known


## Jedna wizyta po przedmiot. Oba warianty bez zakupów, eliksirów i premii pochodzenia.
static func compare(w: Dictionary, state: Dictionary, deadline: int, evidence: Dictionary = {},
		allow_scout := true) -> Dictionary:
	var reference := Access.run(w,{"scout":true,"uses":1})
	var player := {"code":reference.code}
	if reference.has("threshold"):
		player = _player(w,snapshot(state),deadline,evidence,allow_scout)
	return {"reference":reference,"player":player,
		"available":reference.code == "THRESHOLD_MET" and player.code == "PLAN_OK"}
