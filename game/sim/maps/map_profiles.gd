@tool
extends RefCounted

const Lots = preload("valuables.gd")
const Access = preload("res://sim/maps/approaches.gd")
const World = preload("res://sim/maps/world.gd")
const Solo = preload("res://sim/time/solo_time.gd")
const Player = preload("res://meta/player.gd")
const Economy = preload("res://meta/economy.gd")
const Workshop = preload("res://data/workshop.gd")


## Profile wzorcowe bez postaci używają bazowego udźwigu.
static func capacity(s: Dictionary) -> int:
	if not s.hero.has("origin") or not s.get("ranks") is Array or s.ranks.size() < 3 or not s.ranks[2] is int:
		return Lots.Kit.CAPACITY
	return Lots.Kit.CAPACITY*(100+Player.capacity_bonus(s))/100


## Z odczytanego stanu bierzemy wyłącznie dane potrzebne do próby. Bez zmian w zapisie.
static func snapshot(s: Dictionary) -> Dictionary:
	if not s.get("hero") is Dictionary or not s.hero.get("kit") is Dictionary \
			or not s.get("profile") is Dictionary or not s.hero.kit.get("picks",0) is int \
			or s.hero.kit.get("picks",0) not in range(Workshop.MAX_STOCK+1):
		return {}
	var p := {"level":s.profile.get("level"),"guild":s.hero.get("guild"),"gold":s.profile.get("gold"),
		"reputation":s.profile.get("reputation"),"minute":s.get("minute"),"fatigue":s.get("fatigue")}
	p.lures = s.hero.kit.get("lure",0)
	var limit := capacity(s)
	if limit != Lots.Kit.CAPACITY:
		p.capacity = limit
	if not _valid_stats(p) or not Economy.valid(s):
		return {}
	var stock := Economy.stock(s)
	p.tool = stock.selected
	p.kind = "" if stock.selected == "" else stock.tools[stock.selected].kind
	p.hp = 0 if stock.selected == "" else stock.tools[stock.selected].hp
	return p


static func _valid_stats(p: Dictionary) -> bool:
	for key in ["level","guild","gold","reputation","minute","fatigue","lures"]:
		if not p.get(key) is int:
			return false
	return p.level in range(1,31) and p.guild in range(Player.OFFER.size()) and p.gold >= 0 \
		and p.reputation >= 0 and Player.guild(p.guild,p.reputation) == p.guild \
		and p.lures in range(Access.Market.MAX_LURES+1) \
		and p.fatigue in range(101) and p.minute >= 0 and p.minute < 9999*1440


static func _valid_snapshot(p: Dictionary) -> bool:
	if not Lots.valid_capacity(p.get("capacity",Lots.Kit.CAPACITY)) or not _valid_stats(p) or not p.get("tool") is String or not p.get("hp") is int \
			or not p.get("kind") is String:
		return false
	if p.tool.is_empty():
		return p.kind.is_empty() and p.hp == 0
	return p.tool.to_int() > 0 and str(p.tool.to_int()) == p.tool \
		and p.kind in Workshop.RECIPES and p.hp >= 10 and p.hp <= 100


static func _try(w: Dictionary, p: Dictionary, gate: Dictionary, deadline: int, scout: bool) -> Dictionary:
	var clock := Solo.new(p.minute,p.fatigue,p.gold)
	if scout:
		if not clock.act("scout") or clock.minute+1440 > deadline:
			return {"code":"TIME_WINDOW","plans":[],"rejected":[]}
		gate = World.gate_at(w,clock.minute)
	if gate.is_empty():
		return {"code":"FACT_UNAVAILABLE","plans":[],"rejected":[]}
	var profile_key := JSON.stringify([p,scout]).sha256_text()
	var result := Access.run(w,{"scout":true,"wait_min":clock.minute-gate.from,
		"deadline_min":deadline,"capacity":p.get("capacity",Lots.Kit.CAPACITY),"lures":p.lures,"uses":int(p.hp >= 10),"fatigue":clock.fatigue},gate,profile_key)
	result.scout_min = clock.minute-p.minute
	result.cost = p.gold-clock.gold
	result.fatigue = clock.fatigue
	result.eligible = result.get("threshold",{}).get("eligible",0)
	if result.has("threshold"):
		for plan: Dictionary in result.plans:
			_wear(plan,p.hp)
	return result


## Próby są niezależne. Podaj przedział, gdy tylko część prób zużyła sprzęt.
static func _wear(plan: Dictionary, hp: int) -> void:
	var uses := int(hp >= 10)
	plan.hp_after = hp
	plan.hp_max = 0
	for sample: Dictionary in plan.samples:
		var spent: int = uses-sample.get("uses",uses)
		sample.hp_after = maxi(0,hp-Workshop.WEAR*spent)
		plan.hp_after = mini(plan.hp_after,sample.hp_after)
		plan.hp_max = maxi(plan.hp_max,sample.hp_after)


static func player_plan(w: Dictionary, p: Dictionary, deadline: int, evidence: Dictionary, allow_scout: bool) -> Dictionary:
	if not _valid_snapshot(p) or p.minute/1440+1 != w.day:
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
	return compare_snapshot(w,snapshot(state),deadline,evidence,allow_scout)


static func compare_snapshot(w: Dictionary, profile: Dictionary, deadline: int, evidence: Dictionary,
		allow_scout: bool) -> Dictionary:
	var reference := Access.run_reference(w)
	var player := {"code":reference.code}
	if reference.has("threshold"):
		player = player_plan(w,profile,deadline,evidence,allow_scout)
	return {"reference":reference,"player":player,
		"available":reference.code == "THRESHOLD_MET" and player.code == "PLAN_OK"}


static func visit_state(state: Dictionary, training_kit: bool) -> Dictionary:
	if not training_kit:
		return state
	# Wytrych tylko w kopii wizyty. Nie zużywamy narzędzia właściciela.
	var visit := state.duplicate(true)
	visit.hero.kit.picks = 1
	visit.erase("goods")
	visit.goods = Economy.stock(visit)
	visit.goods.selected = "1"
	return visit
