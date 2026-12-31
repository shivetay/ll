@tool
extends RefCounted

const Item = preload("contract_item.gd")
const Access = preload("res://sim/maps/approaches.gd")


## Osobny przebieg na tej samej trasie, bez wyboru wyniku z prognozy.
static func execute(w: Dictionary, options: Dictionary, gate: Dictionary, plan: Dictionary,
		id: String, proof := {}) -> Dictionary:
	proof.clear()
	if not Item.valid_target(w):
		return {}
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
	if outcome.code in ["MISSING_TARGET","OVER_CAPACITY"]:
		return {}
	if w.has("prize"):
		if not Access.Trials.valid_progress(plan.method,w.prize,outcome):
			return {}
		proof.merge(w.prize)
		proof.taken = outcome.get("taken_id","")
		proof.extracted = outcome.get("extracted_id","")
		for field in ["taken_condition","handover","taken_value"]:
			if outcome.has(field):
				proof[field] = outcome[field]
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
