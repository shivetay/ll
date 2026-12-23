extends GutTest

const Trials = preload("res://sim/maps/trials.gd")
const World = preload("res://sim/maps/world.gd")
const Check = preload("res://sim/maps/validation.gd")


func test_occupied_start_delays_entry_until_npc_leaves() -> void:
	var w := World.populate(World.Maps.new().build("inn",1,14),1)
	var request := {"wait_min":29,"entry":Vector2i(0,2)}
	var report := Trials.run(w,request)
	var delayed := 0
	var blocked_seed := ""
	for sample: Dictionary in report.plans[0].samples:
		if sample.offsets.N28 == 0:
			assert_eq(sample.get("entry_tick",-1),2)
			assert_gte(sample.tick,report.plans[0].elapsed_s+2)
			delayed += 1
			blocked_seed = sample.seed
	assert_eq(delayed,2)
	var visit := Trials.Visit.new(w,{"window_s":2},29)
	var blocked := visit.sample(report.plans[0],blocked_seed)
	assert_eq(blocked.code,"TIME_WINDOW")
	assert_null(blocked.cell)


func test_sample_cannot_skip_required_contact() -> void:
	var w := World.populate(World.Maps.new().build("palace",16,0),1)
	var request := {"scout":true,"contact":w.staff[0].id}
	var visit := Trials.Visit.new(w,request,720)
	var plain: Dictionary = Check.run(w,{"scout":true}).plans.front()
	assert_ne(visit.sample(plain,"x").code,"SUCCESS")
	var valid: Dictionary = Check.run(w,request).plans.front()
	assert_eq(visit.sample(valid,"x").code,"SUCCESS")


func test_sample_requires_key_even_when_route_avoids_lock() -> void:
	var w := World.populate(World.Maps.new().build("market",1,0),1)
	var key := {"id":"a","source":Vector2i.ZERO,"lock":w.map.hidden,"due_s":1800}
	var request := {"entry":w.client.entries[0],"keys":[key]}
	var visit := Trials.Visit.new(w,request,0)
	var plain: Dictionary = Check.run(w).plans.front()
	assert_ne(visit.sample(plain,"x").code,"SUCCESS")
	var valid: Dictionary = Check.run(w,request).plans.front()
	assert_eq(visit.sample(valid,"x").code,"SUCCESS")
	valid.events.back().data.due_s += 10
	assert_ne(visit.sample(valid,"x").code,"SUCCESS")


func test_identical_approaches_cannot_fill_quota() -> void:
	var w := World.populate(World.Maps.new().build("market",1,0),1)
	var p: Dictionary = Trials.run(w,{"scout":true}).plans[0]
	var result := Trials.summary([p,p,p,p],1)
	assert_eq(result.threshold.eligible,1)
	assert_eq(result.missing,3)
	assert_false(result.threshold.met)


func test_only_independently_qualified_plans_count_regardless_of_order() -> void:
	var low := {"entry":Vector2i.ZERO,"hits":22,"margin_s":800}
	var late := {"entry":Vector2i.ZERO,"hits":32,"margin_s":1}
	var ok := {"entry":Vector2i.ZERO,"hits":23,"margin_s":300}
	var other := {"entry":Vector2i.RIGHT,"hits":23,"margin_s":300}
	assert_eq(Trials.summary([low,late],1).threshold.eligible,0)
	assert_eq(Trials.summary([low,late,ok,other,ok],1).threshold.eligible,2)
	assert_eq(Trials.summary([ok,other,late,low],1).threshold.eligible,2)


func test_missing_return_fails_and_does_not_change_next_sample() -> void:
	var w := World.populate(World.Maps.new().build("market",1,0),1)
	var key := {"id":"a","source":Vector2i.ZERO,"lock":w.map.target,"due_s":1800}
	var request := {"keys":[key]}
	var visit := Trials.Visit.new(w,request,0)
	var valid: Dictionary = Check.run(w,request).plans.front()
	var broken := valid.duplicate(true)
	broken.events.pop_back()
	assert_eq(visit.sample(broken,"x").code,"NO_PLAN")
	assert_eq(visit.sample(valid,"x").code,"SUCCESS")
