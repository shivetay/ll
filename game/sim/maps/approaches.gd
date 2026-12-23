@tool
extends RefCounted

const Trials = preload("trials.gd")
const Door = preload("door.gd")
const World = preload("world.gd")
const Check = preload("validation.gd")
const MAX_PLANS := 5


static func _candidate(w: Dictionary, request: Dictionary, door: Door, entry: Vector2i,
		known: Dictionary, start_min: int) -> Dictionary:
	var reason := door.reason()
	if reason != "":
		return {"code":reason}
	var keys := door.keys()
	var orders := []
	reason = Check._prepare(w,keys,orders,known)
	if reason != "":
		return {"code":reason}
	var grid := Check.Route.new(w,keys)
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
	Trials.evaluate(plan,visit,w.map.signature,start_min)
	return plan


static func run(w: Dictionary, options: Dictionary) -> Dictionary:
	var request := options.duplicate()
	for field in ["uses","key_version","discreet","due_s"]:
		if options.has(field) and typeof(options[field]) != (TYPE_BOOL if field == "discreet" else TYPE_INT):
			return {"code":"BAD_REQUEST","plans":[],"rejected":[]}
		request.erase(field)
	if request.has("keys") or request.has("contact") or options.get("uses",0) < 0:
		return {"code":"BAD_REQUEST","plans":[],"rejected":[]}
	var result := Check.run(w,request)
	result.rejected = []
	result.version = "a08-1"
	if result.code != "OK":
		return result
	result.plans = []
	var door := Door.new(w.map,options,"key")
	if door.crossing.is_empty():
		result.code = "NO_DOOR"
		return result
	# Wariant ujawnia przejście i miejsce klucza podczas tego samego zwiadu co dodatkową bramę.
	var facts := World.scout(w) if request.get("scout",false) else []
	var known := World.player(w,result.start_min,facts)
	if w.map.hidden not in known.entries:
		result.code = "FACT_UNAVAILABLE"
		return result
	result.source = door.source
	result.crossing = door.crossing
	var day: int = result.start_min/1440+1
	var current := w.duplicate()
	if day != w.day:
		current.staff = World.populate(w.map,day).staff
		current.day = day
	for entry: Vector2i in known.entries:
		if request.has("entry") and request.entry != entry:
			continue
		for method in ["key","force"]:
			var variant := Door.new(w.map,options,method)
			var plan := {"code":"SEARCH_LIMIT"}
			if result.plans.size() < MAX_PLANS:
				plan = _candidate(current,request,variant,entry,known,result.start_min)
			if plan.code != "OK":
				result.rejected.append({"entry":entry,"method":method,"reason":plan.code})
				continue
			result.plans.append(plan)
			if Trials.Evidence.threshold([plan],w.map.k).eligible == 0:
				result.rejected.append({"entry":entry,"method":method,
					"reason":"HITS" if plan.hits < Trials.Evidence.REQUIRED else "MARGIN"})
	result.merge(Trials.summary(result.plans,w.map.k))
	result.code = "THRESHOLD_MET" if result.threshold.met else "BELOW_THRESHOLD"
	return result
