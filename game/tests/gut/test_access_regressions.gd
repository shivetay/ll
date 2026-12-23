extends GutTest

const Access = preload("res://sim/maps/approaches.gd")
const World = preload("res://sim/maps/world.gd")
const Trials = preload("res://sim/maps/trials.gd")


func test_force_requires_real_crossing_and_next_step_before_spending() -> void:
	var w := World.populate(World.Maps.new().build("tavern",1,41),1)
	var req := {"scout":true,"uses":1}
	var plan: Dictionary = Access.run(w,req).plans[1]
	var visit := Trials.Visit.new(w,req,720)
	visit.door = Access.Door.new(w.map,req,"force")
	var remote := plan.duplicate(true)
	remote.events[0] = {"at":0,"kind":"open","data":{"cell":plan.path[0]}}
	var detour := plan.duplicate(true)
	var at: int = plan.events[0].at
	detour.path.insert(at+1,plan.path[at-1])
	detour.path.insert(at+2,plan.path[at])
	detour.events[1].at += 2
	var incomplete := plan.duplicate(true)
	incomplete.events[0].data.erase("cell")
	for broken: Dictionary in [remote,detour,incomplete]:
		var failed := visit.sample(broken,"x")
		assert_eq(failed.code,"NO_PLAN")
		assert_eq(failed.uses,1)
		assert_eq(failed.noise,0)
	assert_eq(visit.sample(plan,"x").code,"SUCCESS")


func test_mixed_map_variants_are_rejected_in_both_orders() -> void:
	var w := World.populate(World.Maps.new().build("tavern",1,41),1)
	var base: Array = Trials.run(w,{"scout":true}).plans
	var doors: Array = Access.run(w,{"scout":true,"uses":1}).plans
	for plans: Array in [base+[doors[0]],[doors[0]]+base,doors+base]:
		var result := Trials.summary(plans,1)
		assert_false(result.threshold.met)
		assert_eq(result.threshold.eligible,0)
		assert_eq(result.missing,4)
	assert_true(Trials.summary(doors,1).threshold.met)


func test_scout_must_cover_pickup_open_and_return_even_at_public_gate() -> void:
	var w := World.populate(World.Maps.new().build("tavern",1,41),1)
	var req := {"scout":true,"uses":1,"entry":Vector2i(2,2)}
	var plans: Array = Access.run(w,req).plans
	for plan: Dictionary in plans:
		var door := Access.Door.new(w.map,req,plan.method)
		var visit := Trials.Visit.new(w,{"scout":true,"keys":door.keys()},0)
		visit.door = door
		var failed := visit.sample(plan,"x")
		assert_eq(failed.code,"FACT_UNAVAILABLE")
		assert_eq(failed.uses,1)
		assert_eq(failed.noise,0)
		if plan.method == "key":
			assert_lt(failed.tick,plan.events[1].at*2)
	req.deadline_min = 5000
	req.wait_min = 1438
	var late: Dictionary = Access.run(w,req).plans.front()
	assert_eq(late.failures.get("FACT_UNAVAILABLE",0),32)
	req.wait_min = 1437
	var valid: Dictionary = Access.run(w,req).plans.front()
	assert_eq(valid.hits,32)
	assert_eq(valid.margin_s,180-valid.returns.a08)


func test_short_window_reports_each_method_and_preserves_input_errors() -> void:
	var w := World.populate(World.Maps.new().build("tavern",1,41),1)
	var req := {"scout":true,"window_s":1,"uses":0}
	var result := Access.run(w,req)
	assert_eq(result.code,"BELOW_THRESHOLD")
	assert_eq(result.rejected.size(),6)
	for item: Dictionary in result.rejected:
		assert_eq(item.reason,"NO_TOOL" if item.method == "force" else "TIME_WINDOW")
	assert_eq(Trials.run(w,{"scout":true,"window_s":1}).code,"TIME_WINDOW")
	req.window_s = 0
	assert_eq(Access.run(w,req).code,"TIME_WINDOW")
