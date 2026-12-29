extends GutTest

const P = preload("res://sim/maps/map_profiles.gd")
const W = P.World
const Trials = P.Access.Trials


func _equipped() -> Dictionary:
	var s := {"minute":2159,"fatigue":0,"profile":{"level":30,"gold":0,"reputation":3000},
		"hero":{"guild":5,"kit":{"picks":1}}}
	s.goods = P.Economy.stock(s)
	s.goods.tools["1"].hp = 10
	s.goods.selected = "1"
	return s


func test_personal_evidence_cannot_cross_profiles_or_scout_windows() -> void:
	var w := W.populate(W.Maps.new().build("tavern",1,41),2)
	var s := _equipped()
	var proof := W.gate_at(w,s.minute)
	var plans: Array = P.compare(w,s,4319,proof,false).player.plans
	var other: Array = P.compare(w,s,4319,W.gate_at(w,2158),false).player.plans
	assert_eq(Trials.summary(plans+other,1,true).threshold.eligible,0)
	s.goods.tools["1"].hp = 15
	other = P.compare(w,s,4319,proof,false).player.plans
	assert_eq(Trials.summary(other+plans,1,true).threshold.eligible,0)
	s.goods.selected = ""
	other = P.compare(w,s,4319,proof,false).player.plans
	assert_eq(Trials.summary(plans+other,1,true).threshold.eligible,0)
	assert_eq(Trials.summary(other+other,1,true).threshold.eligible,3)


func test_reference_recalculation_replaces_personal_context() -> void:
	var w := W.populate(W.Maps.new().build("tavern",1,41),2)
	var s := _equipped()
	var plan: Dictionary = P.compare(w,s,4319,W.gate_at(w,s.minute),false).player.plans[1]
	var visit := Trials.Visit.new(w,{"scout":true},2160)
	visit.door = P.Access.Door.new(w.map,{"uses":1},"force")
	Trials.evaluate(plan,visit,w.map.signature,2160)
	assert_eq(plan.hits,32)
	assert_false(plan.get("personal",false))
	assert_false(plan.has("hp_after"))
	assert_eq(Trials.summary([plan],1,true).threshold.eligible,0)
	assert_eq(Trials.summary([plan],1).threshold.eligible,1)


func test_wear_depends_on_actual_start_even_when_scout_expires() -> void:
	for family in ["castle","tavern"]:
		var w := W.populate(W.Maps.new().build(family,30 if family == "castle" else 1,41),2)
		var report := P.compare(w,_equipped(),3600,W.gate_at(w,720),false)
		var force: Dictionary = report.player.plans[1]
		assert_eq(force.method,"force")
		assert_eq(force.failures.get("FACT_UNAVAILABLE"),32)
		for sample: Dictionary in force.samples:
			assert_eq(sample.uses,1 if family == "castle" else 0)
		assert_eq(force.hp_after,10 if family == "castle" else 5)


func test_rank_must_be_retained_not_necessarily_newly_earned() -> void:
	var w := W.populate(W.Maps.new().build("castle",30,41),2)
	var s := _equipped()
	for reputation in [0,2549,-1]:
		s.profile.reputation = reputation
		assert_eq(P.compare(w,s,4319).player.code,"BAD_PROFILE")
	s.profile.reputation = 2550
	assert_true(P.compare(w,s,4319).available)
	s.profile.erase("reputation")
	assert_true(P.snapshot(s).is_empty())


func test_partial_tool_use_reports_range_across_independent_trials() -> void:
	var plan := {"samples":[{"uses":1},{"uses":0},{"uses":0}]}
	P._wear(plan,10)
	assert_eq(plan.hp_after,5)
	assert_eq(plan.hp_max,10)
	assert_eq(plan.samples[0].hp_after,10)
	assert_eq(plan.samples[1].hp_after,5)
	assert_eq(plan.samples[2].hp_after,5)
