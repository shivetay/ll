@tool
extends RefCounted

const Trials = preload("trials.gd")
const Door = preload("door.gd")
const Check = preload("validation.gd")
const Market = Trials.Market
const MAX_PLANS := 5


static func _candidate(w: Dictionary, request: Dictionary, door: Door, entry: Vector2i,
		known: Dictionary, start_min: int, profile_key: String, via: Variant = null) -> Dictionary:
	var reason := door.reason()
	if reason != "":
		return {"code":reason}
	var keys := door.keys()
	var orders := []
	reason = Check._prepare(w,keys,orders,known)
	if reason != "":
		return {"code":reason}
	var grid := Check.Route.new(w,keys)
	grid.via = via
	grid.door = door
	var target: Vector2i = w.map.target*12+w.map.rooms[w.map.target].stations[0]
	var plan := grid.trace(w,entry,orders.front(),target,{},start_min*60,request.get("window_s",1800))
	if plan.code != "OK":
		return plan
	plan.method = door.method
	var scenario := request.duplicate()
	scenario.keys = door.keys()
	var visit := Trials.Visit.new(w,scenario,start_min)
	visit.door = door
	visit.profile_key = profile_key
	Trials.evaluate(plan,visit,w.map.signature,start_min)
	return plan


## Po zwiadzie o 17:00 profil wzorcowy czeka do 08:30 kolejnego dnia.
## Obie obsady P02 są wtedy na zmianie. Gracz zachowuje własny czas wizyty.
static func run_reference(w: Dictionary, equipped := true, discreet := false) -> Dictionary:
	var options := {"scout":true,"uses":int(equipped),"discreet":discreet}
	if w.get("map") is Dictionary and w.map.get("family") == "market" and w.get("day") is int:
		options.merge({"wait_min":930,"deadline_min":(w.day-1)*1440+3090,"lures":int(equipped)})
	return run(w,options)


static func _open_plan(w: Dictionary, request: Dictionary, market: Market, method: String,
		entry: Vector2i, start_min: int, profile_key: String, via: Variant = null) -> Dictionary:
	var error := market.reason(method)
	if error != "":
		return {"code":error}
	var grid := market.grid
	grid.via = via
	grid.approach[market.target] = market.rear if method == "quiet" else market.side
	var window: int = request.get("window_s",1800)
	var plan := grid.trace(w,entry,[],market.target,{},start_min*60,window)
	if plan.code != "OK":
		return plan
	plan.method = method
	if method == "distract":
		plan.elapsed_s += market.seconds
		plan.margin_s -= market.seconds
		if plan.elapsed_s >= window:
			return {"code":"TIME_WINDOW"}
		plan.events.push_front({"at":plan.events[0].at-1,"kind":"distract","data":{"cell":market.side}})
	var visit := Trials.Visit.new(w,request,start_min)
	visit.market = market
	visit.profile_key = profile_key
	Trials.evaluate(plan,visit,w.map.signature,start_min)
	return plan


static func run(w: Dictionary, options: Dictionary, gate: Dictionary = {},
		profile_key := "", map_version := Check.World.Maps.VERSION, via: Variant = null) -> Dictionary:
	var open_site: bool = w.get("map") is Dictionary and w.map.get("family") == "market"
	var version := Market.VERSION if open_site else Trials.ACCESS_VERSION
	var invalid := {"code":"BAD_REQUEST","plans":[],"rejected":[],"version":version}
	if gate.is_empty() and not profile_key.is_empty():
		return invalid
	var request := options.duplicate()
	for field in ["uses","lures","key_version","discreet","due_s","fatigue"]:
		if options.has(field) and typeof(options[field]) != (TYPE_BOOL if field == "discreet" else TYPE_INT):
			return invalid
		request.erase(field)
	if request.has("keys") or request.has("contact") or options.get("uses",0) < 0 \
			or options.get("lures",0) not in range(Market.MAX_LURES+1) \
			or options.get("fatigue",0) not in range(101):
		return invalid
	var context := {}
	var result := Check.prepare_visit(w,request,context,gate,map_version)
	result.rejected = []
	result.version = version
	if result.code != "OK":
		return result
	var known: Dictionary = context.known
	if via != null and (not via is Vector2i or via not in known.entries or not request.has("entry") or via == request.entry):
		return invalid
	if w.map.hidden not in known.entries:
		result.code = "FACT_UNAVAILABLE"
		return result
	var methods := ["key","force"]
	var market: Market
	if open_site:
		market = Market.new(context.world,options)
		methods = Market.METHODS
		if gate.is_empty():
			result.visit_world = context.world
	else:
		var door := Door.new(w.map,options,"key")
		if door.crossing.is_empty():
			result.code = "NO_DOOR"
			return result
		result.source = door.source
		result.crossing = door.crossing
	var personal := not gate.is_empty()
	if personal:
		profile_key = JSON.stringify([profile_key,options.get("fatigue",0),request.get("deadline_min")]).sha256_text()
	for entry: Vector2i in known.entries:
		if request.has("entry") and request.entry != entry:
			continue
		for method in methods:
			var plan := {"code":"SEARCH_LIMIT"}
			if result.plans.size() < MAX_PLANS:
				if market != null:
					plan = _open_plan(context.world,request,market,method,entry,result.start_min,profile_key,via)
				else:
					var variant := Door.new(w.map,options,method)
					plan = _candidate(context.world,request,variant,entry,known,result.start_min,profile_key,via)
			if plan.code != "OK":
				result.rejected.append({"entry":entry,"method":method,"reason":plan.code})
				continue
			result.plans.append(plan)
			if Trials.Evidence.threshold([plan],w.map.k).eligible == 0:
				var reason := "HITS" if plan.hits < Trials.Evidence.REQUIRED else "MARGIN"
				if plan.failures.has("OVER_CAPACITY"):
					reason = "OVER_CAPACITY"
				result.rejected.append({"entry":entry,"method":method,"reason":reason})
	result.merge(Trials.summary(result.plans,w.map.k,personal,w.get("prize",{})))
	if personal:
		result.code = "PLAN_OK" if result.threshold.met else "NO_ELIGIBLE"
		if result.threshold.met:
			result.visit_world = context.world
	else:
		result.code = "THRESHOLD_MET" if result.threshold.met else "BELOW_THRESHOLD"
	return result
