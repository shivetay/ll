extends RefCounted

const Report = preload("res://debug_board/zone_report.gd")
const Access = preload("res://sim/maps/approaches.gd")
const World = preload("res://sim/maps/world.gd")
const Evidence = Access.Trials.Evidence


static func summarize(plan: Dictionary, k: int) -> Dictionary:
	if not plan.get("samples") is Array or plan.samples.size() != Evidence.COUNT:
		return {}
	var seeds := {}
	var hits := 0
	var failures := {}
	var margin := -1
	var fastest := 1800
	var slowest := 0
	for sample: Variant in plan.samples:
		if not sample is Dictionary or not sample.get("seed") is String or sample.seed.is_empty() \
				or seeds.has(sample.seed) or not sample.get("code") is String:
			return {}
		seeds[sample.seed] = true
		if sample.code != "SUCCESS":
			if sample.code not in Report.REASONS:
				return {}
			failures[sample.code] = failures.get(sample.code,0)+1
			continue
		if not sample.get("tick") is int or sample.tick <= 0 or sample.tick >= 1800 \
				or not sample.get("margin_s") is int or sample.margin_s < 0 or sample.margin_s > 1800-sample.tick:
			return {}
		hits += 1
		fastest = mini(fastest,sample.tick)
		slowest = maxi(slowest,sample.tick)
		margin = sample.margin_s if hits == 1 else mini(margin,sample.margin_s)
	var threshold := Evidence.threshold([{"hits":hits,"margin_s":margin}],k)
	return {"hits":hits,"fast":fastest if hits else 0,"slow":slowest,
		"margin":margin,"failures":failures,"required":threshold.minutes*60,
		"passed":threshold.eligible == 1}


## Osobne wyszukiwanie dla każdej bramy. Limit pięciu planów obciąłby szóstą parę.
static func generate(w: Dictionary, player: Dictionary, recon: Dictionary, deadline: int,
		source_id: String) -> Array:
	var reports := []
	# Odtwarzamy obsadę dnia wizyty z kanonicznymi faktami przed walidacją.
	w = World.populate(w.map,w.day)
	var gate := World.gate_at(w,player.start_min)
	if gate.is_empty() or player.start_min != recon.start+720:
		return []
	for point: Array in recon.entries+[recon.gate]:
		var entry := Vector2i(point[0],point[1])
		var options := {"entry":entry,"scout":true,"wait_min":player.start_min-gate.from,
			"deadline_min":deadline,"fatigue":player.fatigue,"uses":1,"lures":1}
		var result := Access.run(w,options,gate,"debug")
		if result.code not in ["PLAN_OK","NO_ELIGIBLE"]:
			return []
		var row := {}
		for plan: Dictionary in result.plans:
			if plan.entry != entry:
				return []
			var summary := summarize(plan,w.map.k)
			if summary.is_empty():
				return []
			summary.id = Report.identity(source_id,point,plan.method)
			summary.run = execute(w,options,gate,plan,summary.id)
			row[plan.method] = summary
		for rejected: Dictionary in result.rejected:
			if rejected.entry != entry:
				return []
			if rejected.method not in row:
				row[rejected.method] = {"blocked":rejected.reason,
					"id":Report.identity(source_id,point,rejected.method)}
		reports.append(row)
	return reports


## Osobny przebieg na tej samej trasie, bez wyboru wyniku z prognozy.
static func execute(w: Dictionary, options: Dictionary, gate: Dictionary, plan: Dictionary,
		id: String) -> Dictionary:
	var start: int = gate.from+options.wait_min
	var key := ("single-1/"+id+"/"+str(start)).sha256_text()
	for sample: Dictionary in plan.samples:
		if sample.seed == key:
			return {}
	var world := w.duplicate()
	world.facts = [gate.duplicate(true)]
	var request := options.duplicate()
	var door: Access.Door
	if plan.method not in Access.Market.METHODS:
		door = Access.Door.new(w.map,options,plan.method)
		request.keys = door.keys()
	var visit := Access.Trials.Visit.new(world,request,start)
	visit.door = door
	if door == null:
		visit.market = Access.Market.new(world,options)
	var outcome := visit.sample(plan,key,true)
	var steps := []
	if outcome.entry_tick >= 0:
		steps.append(["ENTER",0,outcome.entry_tick])
	var labels := {"key":"GET_KEY","open":"FORCE" if plan.method == "force" else "OPEN",
		"return":"GIVE_BACK","take":"TAKE","distract":"DISTRACT"}
	# Podejście jest ukończone także wtedy, gdy okno kończy się podczas zabierania.
	if plan.method == "quiet" and (outcome.has("interrupted_at") or not outcome.journal.is_empty()):
		var arrival: int = outcome.interrupted_at if outcome.has("interrupted_at") else outcome.journal[0][1]
		steps.append(["QUIET",outcome.entry_tick,arrival])
	for event: Array in outcome.journal:
		steps.append([labels[event[0]],event[1],event[2]])
	var previous: int = steps.back()[2] if not steps.is_empty() else 0
	steps.append(["EXIT" if outcome.code == "SUCCESS" else "STOP",previous,outcome.tick])
	if outcome.taken != steps.any(func(s: Array) -> bool: return s[0] == "TAKE") \
			or outcome.returns.has(Access.Door.KEY) != steps.any(func(s: Array) -> bool: return s[0] == "GIVE_BACK"):
		return {}
	var spent := false
	if plan.method == "force":
		spent = outcome.uses < door.uses
	elif plan.method == "distract":
		spent = outcome.lures < visit.market.lures
	var run := {"id":id,"steps":steps,"code":outcome.code,"spent":spent}
	if outcome.has("interrupted_at"):
		run.interrupted_at = outcome.interrupted_at
	return run
