@tool
extends RefCounted

const Pricing = preload("offer_pricing.gd")
const Profiles = preload("res://sim/maps/map_profiles.gd")
const Stages = preload("res://sim/contract_stages.gd")
const Record = preload("res://core/offline/board_record.gd")
const Visit = preload("res://core/offline/offer_run.gd")
const Billing = preload("settlement.gd")


## Rozliczenie na kopii profilu przed publikacją nowej tablicy.
static func apply(s: Dictionary, report: Dictionary, owner := "") -> bool:
	var a: Dictionary = s.board.active
	var id: String = a.id
	var offer: Dictionary = a.offer
	var price: Dictionary = offer.price
	if s.minute < a.start or s.minute+720 != report.start or s.billing.entries.has(id) or s.hero.awards.has(id) \
			or not price.get("skulls") is int or price.skulls not in range(1,6):
		return false
	if s.board.get("version","").begins_with("player-"):
		if s.get("theft",{}).get("report") != report or not Record.valid(s,owner) \
				or not Visit.valid_pending(s) or not Pricing.valid_publication(s) or not Pricing.valid_contract(offer):
			return false
		var progress := Stages.report(report)
		if progress < 0 or (progress == 100) != (report.run.code == "SUCCESS"):
			return false
	var p := Profiles.snapshot(Profiles.visit_state(s,report.training))
	if p.is_empty() or p.tool != report.tool or p.hp != report.hp or p.lures != report.lures:
		return false
	var clock := Profiles.Solo.new(p.minute,p.fatigue,p.gold)
	if owner != "":
		clock.meal = Profiles.Player.City.stock(s).meal
	var seconds: int = report.run.steps.back()[2]
	if not clock.act("scout") or clock.minute != report.start or clock.fatigue != report.fatigue \
			or not clock.visit(price.skulls,seconds,0) or clock.minute != report.finish:
		return false
	var before := Billing._balances(s)
	var fatigue: int = s.fatigue
	var spent := ""
	if report.run.spent:
		if report.method == "distract":
			s.hero.kit.lure -= 1
			spent = "lure"
		elif report.training:
			spent = "training"
		else:
			var tool: Dictionary = s.goods.tools[report.tool]
			tool.hp -= Profiles.Workshop.WEAR
			if tool.hp < 10:
				s.goods.selected = ""
			spent = "pick"
	s.minute = clock.minute
	s.fatigue = clock.fatigue
	var decay := Billing.activity(s,2160)
	var done: bool = report.run.code == "SUCCESS"
	# Symulacja nie potwierdza schwytania. Nie losujemy konfiskaty ani grzywny.
	var reason := "done" if done else "escape"
	var cost := Billing.penalty(reason,offer.k,p.gold,a.protected)
	if done:
		var reward: Array = price.reward
		Profiles.Player.reward(s,reward[1],reward[2],reward[0])
		s.hero.awards[id] = true
		s.billing.losses = 0
		decay += 8
	else:
		Profiles.Player.reward(s,0,-cost.loss)
		s.billing.losses += 1
	s.profile.heat = clampi(s.profile.heat+cost.heat-decay,0,100)
	s.billing.entries[id] = {"before":before,"after":Billing._balances(s),"reason":reason,
		"bags":2 if done else 0,"fine":0,"roll":-1,"lost":"","loot":"delivered" if done else "lost",
		"losses":s.billing.losses,"storm":offer.storm >= 3,"spent":spent,
		"start":report.start-720,"finish":s.minute,"fatigue_before":fatigue,"fatigue_after":s.fatigue}
	if owner != "":
		Profiles.Player.Study.advance(s,"DONE" if done else "FAILED")
		Profiles.Player.City.finish_visit(s,true)
		Profiles.Player.Stock.sync(s,owner)
	s.billing.last_theft = id
	return true
