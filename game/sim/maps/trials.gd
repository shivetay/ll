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


## Powiązanie ze światem wizyty jest niezależne od skrótu edytowalnej trasy.
static func _context_id(base: String, prize: Dictionary) -> String:
	return JSON.stringify([base,prize]).sha256_text()


static func _returned_in_time(sample: Dictionary, pickup: int, end: int) -> bool:
	var returns: Variant = sample.get("returns")
	if not returns is Dictionary or returns.size() != 1:
		return false
	var tick: Variant = returns.get(Visit.Door.KEY)
	return tick is int and pickup < tick and tick < end and tick <= Visit.Door.Timing.KEY_DUE


static func progress(method: String, prize: Dictionary, sample: Dictionary) -> int:
	if not prize.get("id") is String or prize.id.is_empty() or not prize.get("kind") is String:
		return 0
	if not prize.has("owner") and (prize.has("condition") or sample.has("taken_condition") or sample.has("handover")):
		return 0
	if prize.has("owner") and (prize.get("condition") != "intact" or not prize.owner is String or prize.owner.is_empty()):
		return 0
	if prize.has("lot"):
		var lot: Variant = prize.lot
		if not lot is Dictionary or not lot.get("k") is int or not Visit.Item.Lots.valid(lot,lot.k) \
				or not is_same(sample.get("taken_value"),lot.value):
			return 0
	elif sample.has("taken_value"):
		return 0
	var item_id: String = prize.id
	var pickup: Variant = sample.get("taken_tick")
	var end: Variant = sample.get("tick")
	if not is_same(sample.get("taken"),true) or sample.get("taken_id") != item_id \
			or not pickup is int or pickup <= 0 or not end is int or pickup > end:
		return 0
	if prize.has("owner") and sample.get("taken_condition") != "intact":
		return 0
	var events := ["TAKE"]
	if method == "key" and _returned_in_time(sample,pickup,end):
		events.append("GIVE_BACK")
	if sample.get("code") == "SUCCESS" and pickup < end and sample.get("extracted_id") == item_id:
		events.append("EXIT")
		if prize.has("owner"):
			var delivery := Visit.Item.handover(prize,item_id,sample.taken_condition)
			if not delivery.is_empty() and sample.get("handover") == delivery:
				events.append("HANDOVER")
	return Stages.score(Stages.for_item(method,prize),events)


static func valid_progress(method: String, prize: Dictionary, sample: Dictionary, trial := false) -> bool:
	var percent := progress(method,prize,sample)
	var success: bool = sample.get("code") == "SUCCESS"
	if trial and not is_same(sample.get("progress"),percent):
		return false
	if sample.has("taken_value") != (prize.has("lot") and percent > 0) \
			or sample.has("handover") != (prize.has("owner") and success) \
			or sample.has("taken_condition") != (prize.has("owner") and percent > 0) \
			or (percent == 100) != success \
			or not is_same(sample.get("taken"),percent > 0) or sample.has("extracted_id") != success \
			or sample.has("taken_id") != (percent > 0) or sample.has("taken_tick") != (percent > 0):
		return false
	if not sample.get("returns") is Dictionary:
		return false
	return sample.returns.is_empty() or (method == "key" and percent > 0 \
		and _returned_in_time(sample,sample.taken_tick,sample.tick))


static func _route_evidence(plan: Dictionary, k: int, expected: Dictionary) -> bool:
	if not plan.get("samples") is Array or plan.samples.size() != Evidence.COUNT \
			or not plan.get("events") is Array or not plan.get("context_base") is String:
		return false
	var prize := {}
	var takes := 0
	for event: Variant in plan.events:
		if not event is Dictionary or not event.get("data") is Dictionary:
			return false
		if event.get("kind") == "take":
			takes += 1
			if event.data.has("prize"):
				var target: Variant = event.data.prize
				if not target is Dictionary or not target.get("id") is String or target.id.is_empty():
					return false
				prize = target
	if takes != 1 or (not expected.is_empty() and prize != expected) \
			or _context_id(plan.context_base,prize) != plan.context_id:
		return false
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
		if not prize.is_empty() and not valid_progress(plan.method,prize,sample,true):
			return false
		if sample.get("code") == "SUCCESS":
			if not sample.get("margin_s") is int:
				return false
			hits += 1
			margin = sample.margin_s if hits == 1 else mini(margin,sample.margin_s)
	return hits == plan.get("hits") and margin == plan.get("margin_s")


static func summary(plans: Array, k: int, personal := false, prize := {}) -> Dictionary:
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
				or plan.get("personal",false) != personal or (method == "walk" and (personal or not prize.is_empty())) \
				or (method not in ["walk","key","force"] and method not in Market.METHODS) \
				or plan.get("variant",VERSION) != expected \
				or (variant != "" and variant != expected):
			eligible.clear()
			break
		variant = expected
		context = key
		if method != "walk" and (key.is_empty() or not _route_evidence(plan,k,prize)):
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
	if visit.market != null:
		plan.variant = Market.VERSION
		var market := visit.market
		context.append_array([Market.VERSION,market.lures,market.discreet,market.seconds,market.lead])
	if visit.door != null:
		var door := visit.door
		context.append_array([door.uses,door.key_version,door.due_s,door.discreet])
	if visit.prize.has("lot"):
		context.append(visit.capacity)
	if plan.has("via"):
		context.append(plan.via)
	plan.context_base = JSON.stringify(context).sha256_text()
	plan.context_id = _context_id(plan.context_base,visit.prize)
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
		if plan.variant != VERSION and visit.prize.has("id"):
			sample.progress = progress(plan.method,visit.prize,sample)
		plan.samples.append(sample)
		if sample.code == "SUCCESS":
			plan.hits += 1
			plan.margin_s = sample.margin_s if plan.hits == 1 else mini(plan.margin_s,sample.margin_s)
		else:
			plan.failures[sample.code] = plan.failures.get(sample.code,0)+1
