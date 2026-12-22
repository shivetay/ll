extends GutTest

const F = preload("interaction_fixture.gd")


func test_social_retry_requires_time_argument_and_rank_and_settles_only_final_result() -> void:
	for i in 32:
		var seed := "%016x" % i
		var probe := F.visit(seed)
		probe.open_dialogue("leon")
		if probe.play("A26","leon","seal").code != "CARD_FAILED":
			continue
		for condition in ["ok","too_late","no_argument","rank"]:
			var v := F.visit(seed)
			v.hero.charisma = 5 if condition == "rank" else 6
			v.state.holders.leon.dialogue.until = 239 if condition == "too_late" else 240
			v.state.arguments.seal = 1 if condition == "no_argument" else 2
			v.backup = {"stance":"cautious","rules":[
				{"id":7,"step":0,"when":"CARD_FAILED","action":["retry",2]}]}
			v.open_dialogue("leon")
			var r := v.play("A26","leon","seal")
			assert_eq(v.tick,240 if condition == "ok" else 120)
			assert_eq(v.control.used.has(7),condition == "ok")
			assert_eq(v.state.trust.leon,3 if r.code == "OK" else 0)
			assert_eq(v.state.decisions["job/pass"].accepted,r.code == "OK")
			assert_eq(v.trace.filter(func(row): return row.has("trust_change")).size(),1)
			var next := F.Keys.Visit.new(v.state,v.hero,seed)
			next.state.arguments.seal = 2
			next.open_dialogue("leon")
			assert_ne(next.play("A26","leon","seal").code,"OK")
			assert_eq(next.state.arguments.seal,2)
			assert_eq(next.state.trust,v.state.trust)
		return
	fail_test("Brak scenariusza odmowy")


func test_refused_original_cannot_be_bypassed_by_old_or_reopened_offer() -> void:
	var v := F.visit()
	v.play("A19","silk","")
	assert_true(v.open_dialogue("leon"))
	var scene := {"id":"ball","version":1,"requires_original":true,"prop":true}
	assert_eq(v.assess_role("leon",scene).code,"REFUSED")
	assert_false(v.open_dialogue("leon"))
	assert_eq(v.play("A25","leon","ball").code,"UNAVAILABLE")
	assert_eq(v.tick,60)


func test_changing_offer_during_speech_never_awards_replacement_goal() -> void:
	var v := F.visit()
	v.open_dialogue("leon")
	v.begin("A26","leon","seal")
	v.state.holders.leon.dialogue.goal = "other"
	var r := v.finish()
	assert_eq(r.code,"STALE_INFO")
	assert_false(r.has("roll"))
	assert_true(v.state.decisions.is_empty())
	assert_eq(v.state.arguments.seal,1)


func test_denied_plant_uses_backup_without_transfer() -> void:
	var v := F.visit()
	v.backup = {"stance":"cautious","rules":[
		{"id":3,"step":0,"when":"CARD_FAILED","action":["return","east"]}]}
	v.begin("A22","tray","letter")
	v.state.sites.tray.accepts = false
	var r := v.finish()
	assert_eq(r.code,"REFUSED")
	assert_true(v.control.used.has(3))
	assert_true(v.control.returning)
	assert_eq(v.state.items.letter.owner,"bag")
	assert_true(v.state.proofs.is_empty())


func test_trust_caps_and_no_charge_for_unavailable_excuse() -> void:
	var outcomes := {}
	for i in 24:
		var v := F.visit("%016x" % i)
		v.open_dialogue("leon")
		v.state.trust.leon = 99
		var r := v.play("A26","leon","seal")
		if r.code == "OK":
			assert_eq(v.state.trust.leon,100)
			assert_eq(r.trust_change,1)
			outcomes["upper"] = true
		v = F.visit("%016x" % i)
		v.open_dialogue("leon")
		v.state.trust.leon = -99
		r = v.play("A25","leon","ball")
		if r.code == "CARD_FAILED":
			assert_eq(v.state.trust.leon,-100)
			assert_eq(r.trust_change,-1)
			outcomes["lower"] = true
	assert_eq(outcomes.size(),2)
	for reason in ["option","skill"]:
		var v := F.visit()
		v.state.holders.leon.dialogue.excuse = reason == "skill"
		v.hero.cunning = 1 if reason == "skill" else 2
		v.open_dialogue("leon")
		assert_ne(v.play("A25","leon","ball").code,"OK")
		assert_eq(v.tick,0)
		assert_eq(v.state.trust.leon,1)
