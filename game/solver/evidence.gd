@tool
extends RefCounted

const Prep = preload("preparation.gd")
const Heist = preload("res://sim/visit/heist.gd")
const Bag = Heist.Bag
const Preview = Heist.Preview
const COUNT := 32
const REQUIRED := 23


static func method(plan: Dictionary) -> String:
	var access := "walk"
	var guard := "pass"
	for step: Array in plan.steps:
		if step[0] == "A09":
			access = "rope"
		if step[0] in ["A05", "A06", "A07"]:
			guard = step[1]
	return "/".join([plan.entry, access, guard, plan.steps.back()[1]])


static func pack(context: Dictionary, node: Dictionary) -> Dictionary:
	var plan := {"entry": node.entry, "start_min": context.start, "steps": node.steps}
	var view := Heist.Castle.View.new()
	view.resume(context.view.snapshot())
	var climb: int = plan.steps.find(["A09", "rope"])
	if climb >= 0 and view.graph().route("south", "seal").code == "OK":
		plan["backup"] = {"stance": "cautious", "rules": [
			{"id": 1, "step": climb, "when": "CARD_FAILED", "action": ["A12", "bypass"]}]}
	plan["bag"] = Bag.suggest(plan, view.rules.gold, view)
	if not Bag.equip(view, plan):
		return {}
	var check := Preview.new(view).evaluate(plan.entry, plan.start_min, plan.steps, plan.get("backup", Heist.Backup.DEFAULT))
	if not check.errors.is_empty() or check.forecast.warning != "":
		return {}
	var facts := []
	var tests := 0
	for q: Dictionary in check.trial:
		tests += int(q.chance > 0)
		var target := ""
		if q.action == "A13":
			target = "ledger"
		elif q.action == "A11" or (q.action != "A09" and q.cells.size() > 1 and q.cells[0] == view.points.get("south")):
			target = "wire"
		if target != "":
			var offset: int = context.start * 60
			var proof := Prep.proof_id(view, target, offset + q.start_s, offset + q.end_s)
			if proof == "" and (target == "ledger" or q.action == "A11"):
				return {"missing": true}
			if proof != "" and proof not in facts:
				facts.append(proof)
	if tests > 3:
		return {}
	return {"method": method(plan), "plan": plan, "facts": facts, "tests": tests,
		"gold": context.gold, "minutes": context.minutes, "rest": context.rest, "route": context.route,
		"hits": 0, "samples": [], "margin_s": view.window[1] - Heist.Backup.RETURN_MARGIN}


## Odnoga lub przerwanie może przesunąć interakcję względem wyceny planera.
static func covered(context: Dictionary, timeline: Array) -> bool:
	var start: int = context.start * 60
	for step: Dictionary in timeline:
		if step.action not in ["A13", "A11"]:
			continue
		var target := "ledger" if step.action == "A13" else "wire"
		if Prep.proof_id(context.view, target, start + step.start_s, start + step.end_s) == "":
			return false
	return true


## Każdy plan dostaje te same strumienie prób dla tego samego zamku.
static func sample(context: Dictionary, record: Dictionary) -> void:
	var world: Dictionary = context.data.duplicate(true)
	world.plan.merge(record.plan, true)
	var seed := ("LL029/v1/%s/%d" % [world.seed, record.samples.size()]).sha256_text().left(16)
	world.seed = seed
	var run := Heist.execute(world, -1, context.reports, {}, context.observed)
	var code: String = run.code
	if code == "SUCCESS":
		if not run.discoveries.is_empty():
			code = "UNKNOWN_TRAP"
		elif not covered(context, run.timeline):
			code = "EXPIRED"
		elif run.return_min > world.contract.deadline_min:
			code = "LATE"
		else:
			record.hits += 1
			record.margin_s = mini(record.margin_s, world.contract.window_s[1] - Heist.Backup.RETURN_MARGIN - run.tick)
	record.samples.append({"seed": seed, "code": code, "tick": run.get("tick", -1), "digest": run.get("digest", "")})


static func threshold(plans: Array, k: int) -> Dictionary:
	var methods := maxi(1, 4 - k / 10)
	var minutes := maxi(1, 5 - k / 8)
	var eligible := 0
	for plan: Dictionary in plans:
		if plan.hits >= REQUIRED and plan.margin_s >= minutes * 60:
			eligible += 1
	var target := 10 + 6 * k
	return {"k": k, "methods": methods, "minutes": minutes, "eligible": eligible, "met": eligible >= methods,
		"target": target, "minimum": (9 * target + 9) / 10, "maximum": 11 * target / 10}
