extends GutTest

const World = preload("res://sim/maps/world.gd")
const Check = preload("res://sim/maps/validation.gd")


func test_second_gate_tile_fits_without_counting_a_second_approach() -> void:
	var w := World.populate(World.Maps.new().build("market",1,0),1)
	var request := {"entry":Vector2i(3,1),"window_s":118}
	var report := Check.run(w,request)
	assert_eq(report.code,"OK")
	assert_eq(report.plans.size(),1)
	if not report.plans.is_empty():
		var plan: Dictionary = report.plans.front()
		assert_eq(plan.elapsed_s,117)
		assert_eq(plan.path.front(),Vector2i(47,18))
		assert_eq(plan.path.front(),plan.path.back())
	request.window_s = 117
	assert_eq(Check.run(w,request).code,"TIME_WINDOW")


func test_hidden_key_source_needs_current_proof_even_from_public_entry() -> void:
	var w := World.populate(World.Maps.new().build("market",1,0),1)
	var key := {"id":"a","source":w.map.hidden,"lock":w.map.target,"due_s":1800}
	var request := {"keys":[key],"entry":w.client.entries[0],"deadline_min":5000}
	assert_eq(Check.run(w,request).code,"FACT_UNAVAILABLE")
	request.scout = true
	assert_eq(Check.run(w,request).code,"OK")
	request.wait_min = 720
	assert_eq(Check.run(w,request).code,"OK")
	request.wait_min = 1440
	assert_eq(Check.run(w,request).code,"FACT_UNAVAILABLE")


func test_wait_uses_same_posts_as_fresh_instance_on_visit_day() -> void:
	var map := World.Maps.new().build("workshop",3,15)
	var w := World.populate(map,1)
	var next := World.populate(map,2)
	var original := w.duplicate(true)
	var delayed := Check.run(w,{"wait_min":1440})
	assert_eq(delayed.code,"OK")
	assert_eq_deep(delayed.plans,Check.run(next).plans)
	for plan: Dictionary in delayed.plans:
		for actor: Dictionary in next.staff:
			assert_false(actor.post in plan.path)
	assert_eq_deep(w,original)


func test_contact_must_reference_a_real_catalog_interaction() -> void:
	var w := World.populate(World.Maps.new().build("palace",16,0),1)
	var lead: Dictionary = w.staff.front()
	w.objects[lead.object].type = "M01"
	assert_eq(Check.run(w,{"scout":true,"contact":lead.id}).code,"BAD_WORLD")


func test_corrupt_movement_or_later_blocks_are_rejected_before_sampling() -> void:
	var w := World.populate(World.Maps.new().build("palace",16,0),1)
	var request := {"scout":true,"contact":w.staff[0].id}
	for index in [0,1,2,3,4]:
		var broken := w.duplicate(true)
		broken.staff[0].blocks[index] = null
		assert_eq(Check.run(broken,request).code,"BAD_WORLD",str(index))
	w.staff[1].blocks[4].path.clear()
	assert_eq(Check.run(w,request).code,"BAD_WORLD")


func test_wait_does_not_replace_yesterdays_evidence_with_new_shift() -> void:
	var w := World.populate(World.Maps.new().build("palace",16,0),1)
	var request := {"scout":true,"wait_min":720,"entry":w.map.hidden}
	assert_eq(Check.run(w,request).code,"OK")
	request.contact = w.staff.front().id
	assert_eq(Check.run(w,request).code,"FACT_UNAVAILABLE")
