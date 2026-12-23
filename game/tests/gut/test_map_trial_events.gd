extends GutTest

const Trials = preload("res://sim/maps/trials.gd")
const World = preload("res://sim/maps/world.gd")
const Check = preload("res://sim/maps/validation.gd")


func test_return_is_part_of_each_sample_and_uses_critical_margin() -> void:
	var w := World.populate(World.Maps.new().build("market",1,0),1)
	var key := {"id":"a","source":Vector2i.ZERO,"lock":w.map.target,"due_s":1800}
	var request := {"entry":w.client.entries[0],"keys":[key]}
	key.due_s = Check.run(w,request).plans[0].returns.a
	var report := Trials.run(w,request)
	var plan: Dictionary = report.plans.front()
	assert_eq(plan.hits,32)
	assert_eq(plan.margin_s,0)
	assert_eq(report.threshold.eligible,0)
	for sample: Dictionary in plan.samples:
		assert_eq(sample.returns.a,key.due_s)
	key.due_s -= 1
	assert_eq(Trials.run(w,request).code,"KEY_LATE")


func test_contact_has_per_sample_shift_and_requires_proof() -> void:
	var w := World.populate(World.Maps.new().build("palace",16,0),1)
	var request := {"contact":w.staff[0].id}
	assert_eq(Trials.run(w,request).code,"FACT_UNAVAILABLE")
	request.scout = true
	var plan: Dictionary = Trials.run(w,request).plans.front()
	var offsets := {}
	for sample: Dictionary in plan.samples:
		offsets[sample.offsets[request.contact]] = true
		assert_eq(sample.contact,request.contact)
	assert_gt(offsets.size(),1)
	assert_eq(plan.hits,32)


func test_delayed_visit_does_not_refresh_expiring_gate() -> void:
	var w := World.populate(World.Maps.new().build("market",1,0),1)
	var request := {"scout":true,"entry":w.map.hidden,"wait_min":1439,"deadline_min":5000}
	var report := Trials.run(w,request)
	assert_eq(report.plans[0].hits,0)
	assert_eq(report.plans[0].failures.FACT_UNAVAILABLE,32)


func test_late_meeting_fails_only_on_samples_with_early_break() -> void:
	var w := World.populate(World.Maps.new().build("palace",16,0),1)
	var report := Trials.run(w,{"scout":true,"wait_min":102,"contact":w.staff[0].id,"entry":Vector2i(4,2)})
	var plan: Dictionary = report.plans.front()
	assert_eq(plan.hits,25)
	assert_eq(plan.failures,{"NPC_UNAVAILABLE":7})
	assert_eq(report.threshold.eligible,0)
	for sample: Dictionary in plan.samples:
		if sample.code == "NPC_UNAVAILABLE":
			assert_false(sample.taken)


func test_wait_for_moving_npc_can_delay_return_after_taking_target() -> void:
	var w := World.populate(World.Maps.new().build("inn",1,3),1)
	var key := {"id":"a","source":Vector2i.ZERO,"lock":w.map.target,"due_s":197}
	var request := {"wait_min":27,"keys":[key],"entry":w.map.routes[0][0]}
	var report := Trials.run(w,request)
	var plan: Dictionary = report.plans.front()
	assert_eq(plan.returns.a,197)
	assert_eq(plan.hits,14)
	assert_eq(plan.failures,{"KEY_LATE":18})
	for sample: Dictionary in plan.samples:
		assert_true(sample.taken)
		if sample.code == "KEY_LATE":
			assert_gt(sample.tick,key.due_s)
			assert_false(sample.returns.has("a"))


func test_hidden_exit_limits_margin_before_expiry() -> void:
	var w := World.populate(World.Maps.new().build("market",1,0),1)
	var request := {"scout":true,"entry":w.map.hidden,"wait_min":1435,"deadline_min":5000}
	var report := Trials.run(w,request)
	var plan: Dictionary = report.plans.front()
	assert_eq(plan.hits,32)
	assert_eq(plan.margin_s,300-plan.elapsed_s)
	assert_eq(report.threshold.eligible,0)
