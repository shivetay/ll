extends GutTest

const F = preload("interaction_fixture.gd")


func test_both_answers_are_deterministic_and_settle_once() -> void:
	for action in ["A25","A26"]:
		var results := {}
		for i in 24:
			var traces := []
			for repeat in 2:
				var v := F.visit("%016x" % i)
				v.hero.fatigue = 90
				var excuse: bool = action == "A25"
				var item := "ball" if excuse else "seal"
				assert_true(v.open_dialogue("leon"))
				var r := v.play(action,"leon",item)
				assert_eq(r.chance,5000 if excuse else 5500)
				assert_eq(r.end_s,30 if excuse else 120)
				var win: bool = r.roll < r.chance
				results[r.code] = true
				assert_eq(r.code == "OK",win)
				assert_eq(r.answer,"ACCEPTED" if win else "REFUSED")
				assert_eq(v.state.arguments.seal,2 if excuse else 1)
				assert_eq(v.state.trust.leon,1 + ((0 if win else -2) if excuse else (2 if win else -1)))
				if not excuse and not win:
					assert_eq(r.fallback,"side")
				traces.append(v.trace.duplicate(true))
				var after := v.state.duplicate(true)
				assert_ne(v.play(action,"leon",item).code,"OK")
				assert_eq(v.state,after)
			assert_eq(traces[0],traces[1])
		assert_eq(results.size(),2)


func test_doubt_opens_excuse_and_reread_keeps_resolution() -> void:
	for i in 32:
		var v := F.visit("%016x" % i)
		v.state.holders.leon.dialogue.requires_role = true
		v.play("A19","silk","")
		var scene := {"id":"ball","version":1,"role":"merchant"}
		if v.assess_role("leon",scene).code != "DOUBT":
			continue
		var r := v.play("A25","leon","ball")
		assert_eq(v.state.arguments.seal,2)
		if r.code == "OK":
			assert_eq(v.assess_role("leon",scene).code,"ACCEPTED")
			assert_false(v.open_dialogue("leon"))
			return
	fail_test("Brak skutecznej wymówki po wątpliwości")


func test_contact_window_and_interrupt_charge_only_at_start() -> void:
	for change in ["lost","window","interrupt","exact"]:
		var v := F.visit()
		v.state.holders.leon.dialogue.until = 119 if change == "window" else 120
		assert_true(v.open_dialogue("leon"))
		var q := v.begin("A26","leon","seal")
		if change == "window":
			assert_eq(q.code,"SHIFT_END")
			assert_eq(v.state.arguments.seal,2)
			continue
		assert_eq(v.state.arguments.seal,1)
		assert_false(q.has("roll"))
		v.advance_to(5)
		if change == "lost":
			v.state.holders.leon.cell = [2,0]
		var r := v.interrupt(119) if change == "interrupt" else v.finish()
		assert_eq(r.has("roll"),change == "exact")
		if change != "exact":
			assert_eq(v.state.trust.leon,1)
			assert_eq(v.state.arguments.seal,1)
		if change == "lost":
			assert_eq(v.tick,6)


func test_requirements_before_payment_and_spent_excuse() -> void:
	for change in ["closed","actor","argument","skill","excuse"]:
		var v := F.visit()
		if change != "closed":
			v.open_dialogue("leon")
		if change == "skill":
			v.hero.charisma = 2
		if change == "excuse":
			v.begin("A25","leon","ball")
			v.interrupt(10)
			assert_ne(v.play("A25","leon","ball").code,"OK")
		else:
			var r := v.play("A26","other" if change == "actor" else "leon","x" if change == "argument" else "seal")
			assert_ne(r.code,"OK")
			assert_eq(v.tick,0)
		assert_eq(v.state.arguments.seal,2)
		assert_eq(v.state.trust.leon,1)
