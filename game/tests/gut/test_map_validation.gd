extends GutTest

const World = preload("res://sim/maps/world.gd")
const Check = preload("res://sim/maps/validation.gd")


func test_all_families_report_real_round_trips_without_changing_world() -> void:
	var gen := World.Maps.new()
	for family: String in gen.FAMILIES:
		var w := World.populate(gen.build(family,gen.FAMILIES[family].limit,41),2)
		var original := w.duplicate(true)
		var before := Check.run(w)
		assert_eq(before.code,"FACT_UNAVAILABLE")
		var result := Check.run(w,{"scout":true})
		assert_eq(result.code,"OK",family)
		assert_eq_deep(result,Check.run(w,{"scout":true}))
		assert_eq_deep(w,original)
		assert_eq(result.finish_min,1440+720+1440)
		assert_eq(result.plans.size(),w.map.entries.size())
		for plan: Dictionary in result.plans:
			assert_eq(plan.path.front(),plan.path.back())
			assert_has(plan.path,w.map.target*12+w.map.rooms[w.map.target].stations[0])
			assert_eq(plan.elapsed_s,(plan.path.size()-1)*World.STEP+Check.ACTION)
			for i in range(1,plan.path.size()):
				assert_eq(plan.path[i-1].distance_squared_to(plan.path[i]),1)
		print("LL041 ",family," K",w.map.k," seed=",result.seed," ",before.code," / ",result.code,
			" approaches=",result.plans.size()," margin_s=",result.plans[0].margin_s)


func test_hidden_entry_and_world_deadline_boundaries() -> void:
	var w := World.populate(World.Maps.new().build("market",1,0),1)
	assert_eq(Check.run(w).plans.size(),2)
	var request := {"entry":w.map.hidden,"deadline_min":2160}
	assert_eq(Check.run(w,request).code,"FACT_UNAVAILABLE")
	request.scout = true
	assert_eq(Check.run(w,request).code,"OK")
	request.deadline_min -= 1
	assert_eq(Check.run(w,request).code,"TIME_WINDOW")
	request.deadline_min = 5000
	request.wait_min = 1440
	assert_eq(Check.run(w,request).code,"FACT_UNAVAILABLE")


func test_required_contact_needs_fresh_proof_and_a_full_work_interval() -> void:
	var w := World.populate(World.Maps.new().build("palace",16,0),1)
	var request := {"contact":w.staff[0].id}
	assert_eq(Check.run(w,request).code,"FACT_UNAVAILABLE")
	request.scout = true
	assert_eq(Check.run(w,request).code,"OK")
	request.wait_min = 120
	assert_eq(Check.run(w,request).code,"NPC_UNAVAILABLE")
	request.contact = "missing"
	assert_eq(Check.run(w,request).code,"NPC_UNAVAILABLE")


func test_missing_target_and_strict_exit_boundary() -> void:
	var w := World.populate(World.Maps.new().build("market",1,0),1)
	var result := Check.run(w)
	var plan: Dictionary = result.plans.front()
	var request := {"entry":plan.entry,"window_s":plan.elapsed_s}
	assert_eq(Check.run(w,request).code,"TIME_WINDOW")
	request.window_s += 1
	assert_eq(Check.run(w,request).code,"OK")
	w.objects.erase("%d/%d/I0" % [w.map.target.x,w.map.target.y])
	assert_eq(Check.run(w).code,"MISSING_TARGET")


func test_corrupt_inputs_do_not_grant_facts_or_allow_absent_npc() -> void:
	var w := World.populate(World.Maps.new().build("palace",16,0),1)
	var actor: Dictionary = w.staff[0]
	var request := {"scout":true,"contact":actor.id}
	actor.blocks[1].kind = "break"
	assert_eq(Check.run(w,request).code,"NPC_UNAVAILABLE")
	actor.blocks[1].kind = "work"
	w.client.entries.append(w.map.hidden)
	assert_eq(Check.run(w).code,"BAD_WORLD")
	w.client.entries.erase(w.map.hidden)
	w.facts.clear()
	assert_eq(Check.run(w,request).code,"FACT_UNAVAILABLE")
	assert_eq(Check.run(w,{"keys":null}).code,"BAD_REQUEST")


func test_author_report_localized_and_removed_from_player_notes() -> void:
	for locale in ["pl","en"]:
		var panel: Variant = preload("res://addons/ll_levels/maps/preview.gd").new()
		panel.lang = load("res://data/localization/editor/%s.po" % locale)
		add_child_autofree(panel)
		var heading := "Wykonalność" if locale == "pl" else "Feasibility"
		assert_true(panel.notes.text.contains(heading))
		panel.clock.value += 60
		assert_true(panel.notes.text.contains(heading))
		for i in [1,2]:
			panel.mode.select(i)
			panel.refresh_view()
			assert_false(panel.notes.text.contains(heading))
