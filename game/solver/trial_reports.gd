extends RefCounted

const Access = preload("res://sim/maps/approaches.gd")
const World = preload("res://sim/maps/world.gd")
const Evidence = Access.Trials.Evidence


static func summarize(plan: Dictionary, k: int) -> Dictionary:
	if plan.samples.size() != Evidence.COUNT:
		return {}
	var fastest := 1800
	var slowest := 0
	for sample: Dictionary in plan.samples:
		if sample.code == "SUCCESS":
			fastest = mini(fastest,sample.tick)
			slowest = maxi(slowest,sample.tick)
	var threshold := Evidence.threshold([plan],k)
	return {"hits":plan.hits,"fast":fastest if plan.hits else 0,"slow":slowest,
		"margin":plan.margin_s,"failures":plan.failures,"required":threshold.minutes*60,
		"passed":threshold.eligible == 1}


## Osobne wyszukiwanie dla każdej bramy. Limit pięciu planów obciąłby szóstą parę.
static func generate(w: Dictionary, player: Dictionary, recon: Dictionary, deadline: int) -> Array:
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
			row[plan.method] = summarize(plan,w.map.k)
		for rejected: Dictionary in result.rejected:
			if rejected.method not in row:
				row[rejected.method] = {"blocked":rejected.reason}
		reports.append(row)
	return reports
