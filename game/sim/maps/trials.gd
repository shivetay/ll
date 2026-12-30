@tool
extends RefCounted

const Check = preload("validation.gd")
const Stages = preload("res://sim/contract_stages.gd")
const Visit = preload("trial_visit.gd")
const Market = Visit.Market
const Evidence = preload("threshold.gd")
const VERSION := "trials-1"
const ACCESS_VERSION := "a08-1"


## Kontekst pozwala porównać podejścia, ale próbki należą do jednej trasy.
static func _route_id(plan: Dictionary, k: int) -> String:
	return JSON.stringify([plan.context_id,k,plan.get("entry"),plan.method,plan.get("via"),
		plan.get("path"),plan.get("events")]).sha256_text()


## Punkty tylko za faktyczne zdarzenia. Zwrot innego klucza nie kończy etapu.
static func progress(method: String, item_id: String, sample: Dictionary) -> int:
	var events := []
	if sample.get("taken_id") == item_id:
		events.append("TAKE")
	var returns: Variant = sample.get("returns")
	if returns is Dictionary and returns.has(Visit.Door.KEY):
		var tick: Variant = returns[Visit.Door.KEY]
		if tick is int and tick > 0 and tick <= Visit.Door.Timing.KEY_DUE:
			events.append("GIVE_BACK")
	if sample.get("code") == "SUCCESS" and sample.get("extracted_id") == item_id:
		events.append("EXIT")
	return Stages.score(Stages.theft(method),events)


static func _route_evidence(plan: Dictionary, k: int) -> bool:
	if not plan.get("samples") is Array or plan.samples.size() != Evidence.COUNT:
		return false
	var item_id := ""
	if not plan.get("events") is Array:
		return false
	for event: Variant in plan.events:
		if not event is Dictionary or not event.get("data") is Dictionary:
			return false
		if event.get("kind") == "take" and event.data.has("prize"):
			var prize: Variant = event.data.prize
			if not prize is Dictionary or not prize.get("id") is String or prize.id.is_empty() or item_id != "":
				return false
			item_id = prize.id
	var route := _route_id(plan,k)
	var seeds := {}
	var hits := 0
	var margin := -1
	for sample: Variant in plan.samples:
		if not sample is Dictionary or not sample.get("seed") is String or seeds.has(sample.seed) \
				or sample.get("entry") != plan.get("entry") or sample.get("method") != plan.method \
				or sample.get("k") != k or sample.get("context_id") != plan.context_id \
				or sample.get("route_id") != route:
			return false
		seeds[sample.seed] = true
		if item_id != "":
			var percent := progress(plan.method,item_id,sample)
			if not is_same(sample.get("progress"),percent) or (percent == 100) != (sample.get("code") == "SUCCESS"):
				return false
		if sample.get("code") == "SUCCESS":
			if not sample.get("margin_s") is int:
				return false
			hits += 1
			margin = sample.margin_s if hits == 1 else mini(margin,sample.margin_s)
	return hits == plan.get("hits") and margin == plan.get("margin_s")


static func summary(plans: Array, k: int, personal := false) -> Dictionary:
	# Najpierw oceń każdy plan osobno, potem policz różne pary bramy i metody.
	var eligible := {}
	var variant := ""
	var context := ""
	for plan: Dictionary in plans:
		var method: String = plan.get("method","walk")
		var expected := VERSION if method == "walk" else ACCESS_VERSION
		var key: String = plan.get("context_id","")
		if method in Market.METHODS:
			expected = Market.VERSION
		if (personal and key.is_empty()) or (variant != "" and context != key) \
				or plan.get("personal",false) != personal or (personal and method == "walk") \
				or (method not in ["walk","key","force"] and method not in Market.METHODS) \
				or plan.get("variant",VERSION) != expected \
				or (variant != "" and variant != expected):
			eligible.clear()
			break
		variant = expected
		context = key
		if method != "walk" and (key.is_empty() or not _route_evidence(plan,k)):
			continue
		if plan.get("entry") is Vector2i and Evidence.threshold([plan],k).eligible == 1:
			eligible[[plan.entry,method]] = plan
	var threshold := Evidence.threshold(eligible.values(),k)
	if personal:
		threshold.methods = 1
		threshold.met = threshold.eligible >= 1
	return {"threshold":threshold,"missing":maxi(0,threshold.methods-threshold.eligible)}


static func run(w: Dictionary, request: Dictionary) -> Dictionary:
	var report := Check.run(w,request)
	if report.code != "OK":
		return report
	report.version = VERSION
	var visit := Visit.new(w,request,report.start_min)
	for plan: Dictionary in report.plans:
		evaluate(plan,visit,report.signature,report.start_min)
	report.merge(summary(report.plans,report.k))
	report.code = "THRESHOLD_MET" if report.threshold.met else "BELOW_THRESHOLD"
	return report


static func evaluate(plan: Dictionary, visit: Visit, signature: String, start_min: int) -> void:
	plan.variant = VERSION if visit.door == null else ACCESS_VERSION
	# Dane poprzedniego wykonania nie mogą przejść do nowej oceny.
	plan.personal = not visit.profile_key.is_empty()
	var context := [signature,start_min,visit.window,visit.gate_from,visit.gate_until,visit.profile_key]
	if not visit.prize.is_empty():
		context.append(visit.prize)
	if visit.market != null:
		plan.variant = Market.VERSION
		var market := visit.market
		context.append_array([Market.VERSION,market.lures,market.discreet,market.seconds,market.lead])
	if visit.door != null:
		var door := visit.door
		context.append_array([door.uses,door.key_version,door.due_s,door.discreet])
	if plan.has("via"):
		context.append(plan.via)
	plan.context_id = JSON.stringify(context).sha256_text()
	var route := _route_id(plan,visit.k) if plan.variant != VERSION else ""
	plan.erase("hp_after")
	plan.erase("hp_max")
	plan.samples = []
	plan.hits = 0
	plan.route_margin_s = plan.get("route_margin_s",plan.margin_s)
	plan.margin_s = -1
	plan.failures = {}
	for i in Evidence.COUNT:
		var key := "%s/%s/%d/%d" % [VERSION,signature,start_min/1440,i]
		var sample := visit.sample(plan,key.sha256_text())
		if not route.is_empty():
			sample.context_id = plan.context_id
			sample.route_id = route
			if visit.door != null:
				sample.entry = plan.entry
				sample.method = plan.method
				sample.k = visit.k
		if visit.prize.has("id"):
			sample.progress = progress(plan.method,visit.prize.id,sample)
		plan.samples.append(sample)
		if sample.code == "SUCCESS":
			plan.hits += 1
			plan.margin_s = sample.margin_s if plan.hits == 1 else mini(plan.margin_s,sample.margin_s)
		else:
			plan.failures[sample.code] = plan.failures.get(sample.code,0)+1
