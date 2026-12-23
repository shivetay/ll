@tool
extends RefCounted

const Check = preload("validation.gd")
const Visit = preload("trial_visit.gd")
const Evidence = preload("res://solver/evidence.gd")
const VERSION := "trials-1"
const ACCESS_VERSION := "a08-1"


static func summary(plans: Array, k: int, personal := false) -> Dictionary:
	# Najpierw oceń każdy plan osobno, potem policz różne pary bramy i metody.
	var eligible := {}
	var variant := ""
	for plan: Dictionary in plans:
		var method: String = plan.get("method","walk")
		var expected := VERSION if method == "walk" else ACCESS_VERSION
		if plan.get("personal",false) != personal or (personal and method == "walk") \
				or method not in ["walk","key","force"] or plan.get("variant",VERSION) != expected \
				or (variant != "" and variant != expected):
			eligible.clear()
			break
		variant = expected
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
	plan.samples = []
	plan.hits = 0
	plan.route_margin_s = plan.margin_s
	plan.margin_s = -1
	plan.failures = {}
	for i in Evidence.COUNT:
		var key := "%s/%s/%d/%d" % [VERSION,signature,start_min/1440,i]
		var sample := visit.sample(plan,key.sha256_text())
		plan.samples.append(sample)
		if sample.code == "SUCCESS":
			plan.hits += 1
			plan.margin_s = sample.margin_s if plan.hits == 1 else mini(plan.margin_s,sample.margin_s)
		else:
			plan.failures[sample.code] = plan.failures.get(sample.code,0)+1
