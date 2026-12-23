extends GutTest

const World = preload("res://sim/maps/world.gd")
const Access = preload("res://sim/maps/approaches.gd")


func test_actions_take_time_at_the_door_and_open_it_once() -> void:
	var w := World.populate(World.Maps.new().build("tavern",1,41),1)
	var result := Access.run(w,{"scout":true,"uses":2})
	for plan: Dictionary in result.plans:
		var force: bool = plan.method == "force"
		var count := 0
		for e: Dictionary in plan.events:
			if e.kind == "open":
				count += 1
				assert_eq(e.data.cell,plan.path[e.at])
				assert_eq(plan.path[e.at+1],e.data.inside)
		assert_eq(count,1)
		assert_eq(plan.elapsed_s,(plan.path.size()-1)*2+(61 if force else 33))
		for sample: Dictionary in plan.samples:
			assert_eq(sample.code,"SUCCESS")
			assert_true(sample.opened)
			assert_eq(sample.uses,1 if force else 2)
			assert_eq(sample.trace,force)
			assert_eq(sample.noise,700 if force else 200)
			assert_eq(sample.returns.size(),0 if force else 1)


func test_key_deadline_counts_opening_and_return_action() -> void:
	var w := World.populate(World.Maps.new().build("tavern",1,41),1)
	var request := {"scout":true,"uses":0}
	var plan: Dictionary = Access.run(w,request).plans.front()
	request.due_s = plan.returns.a08
	var exact := Access.run(w,request)
	assert_eq(exact.plans.front().margin_s,0)
	request.due_s -= 1
	var late := Access.run(w,request)
	assert_eq(late.rejected.front().reason,"KEY_LATE")
	request.due_s = 1200
	request.window_s = plan.elapsed_s
	assert_eq(Access.run(w,request).rejected.front().reason,"TIME_WINDOW")


func test_cannot_skip_opening_or_spend_tool_without_proof() -> void:
	var w := World.populate(World.Maps.new().build("tavern",1,41),1)
	var request := {"scout":true,"uses":1}
	var plan: Dictionary = Access.run(w,request).plans[1]
	assert_eq(plan.method,"force")
	var visit := Access.Trials.Visit.new(w,request,720)
	visit.door = Access.Door.new(w.map,request,"force")
	var broken := plan.duplicate(true)
	broken.events.pop_front()
	assert_eq(visit.sample(broken,"a").code,"LOCKED")
	var unknown := Access.Trials.Visit.new(w,{},0)
	unknown.door = visit.door
	var denied := unknown.sample(plan,"a")
	assert_eq(denied.code,"FACT_UNAVAILABLE")
	assert_eq(denied.uses,1)
	assert_eq(denied.noise,0)
	assert_eq(visit.sample(plan,"a").code,"SUCCESS")


func test_expiring_knowledge_and_rejected_methods_preserve_limits() -> void:
	var w := World.populate(World.Maps.new().build("tavern",1,41),1)
	var request := {"scout":true,"uses":1,"wait_min":1440,"deadline_min":5000}
	assert_eq(Access.run(w,request).code,"FACT_UNAVAILABLE")
	request.wait_min = 1439
	var report := Access.run(w,request)
	assert_eq(report.missing,4)
	for plan: Dictionary in report.plans:
		assert_eq(plan.failures.FACT_UNAVAILABLE,32)
	assert_eq(Access.run(w,{"uses":-1}).code,"BAD_REQUEST")
