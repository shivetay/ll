extends GutTest

const Access = preload("res://sim/maps/approaches.gd")
const World = Access.Check.World
const Trials = Access.Trials


func _world() -> Dictionary:
	return World.populate(World.Maps.new().build("market",1,41),1)


func test_shift_end_limits_margin_even_with_enough_time_to_leave() -> void:
	var w := _world()
	var lead: Dictionary = w.staff.front()
	var pause := int(World.DATA.data.shifts[lead.shift])+165
	# Wejście pięć minut przed nominalną przerwą. Obsada może skończyć wcześniej.
	var report := Access.run(w,{"scout":true,"wait_min":720+pause-5,
		"deadline_min":3600,"lures":1})
	var plan: Dictionary = report.plans[1]
	assert_gte(plan.hits,23)
	assert_lt(plan.margin_s,300)
	assert_eq(report.code,"BELOW_THRESHOLD")
	assert_eq(report.rejected[0].reason,"MARGIN")
	assert_eq(report.threshold.eligible,3)


func test_quiet_route_cannot_cross_target_before_take_or_change_return_route() -> void:
	var report := Access.run_reference(_world())
	var visit := Trials.Visit.new(report.visit_world,{"scout":true},report.start_min)
	visit.market = Access.Market.new(report.visit_world,{})
	var original: Dictionary = report.plans[0]
	var plan := original.duplicate(true)
	var at: int = plan.events[0].at
	var target: Vector2i = plan.path[at]
	var rear: Vector2i = plan.path[at-1]
	plan.path.insert(at,rear)
	plan.path.insert(at,target)
	plan.events[0].at += 2
	assert_eq(visit.sample(plan,"cross").code,"NO_PLAN")
	plan = original.duplicate(true)
	plan.path.insert(at+1,visit.market.side)
	plan.path.insert(at+2,target)
	assert_eq(visit.sample(plan,"return").code,"NO_PLAN")
	assert_eq(visit.sample(original,"ok").code,"SUCCESS")


func test_summary_requires_actual_method_gate_k_and_independent_samples() -> void:
	var plans: Array = Access.run_reference(_world(),false).plans
	for patch: Dictionary in [{"method":"distract"},{"entry":Vector2i(99,99)}]:
		var other: Dictionary = plans[0].merged(patch,true)
		assert_false(Trials.summary(plans+[other],1).threshold.met)
	assert_false(Trials.summary(plans,15).threshold.met)
	var repeated: Dictionary = plans[0].duplicate(true)
	repeated.samples.fill(repeated.samples[0])
	assert_eq(Trials.summary([repeated],1).threshold.eligible,0)


func test_rejections_before_search_keep_the_market_variant() -> void:
	var w := _world()
	for options: Dictionary in [{},{"scout":true,"deadline_min":1200},{"lures":-1}]:
		var report := Access.run(w,options)
		assert_eq(report.get("version",""),Access.Market.VERSION)
		assert_true(report.plans.is_empty())


func test_cannot_reuse_samples_from_other_simulation_context() -> void:
	var w := _world()
	var plan: Dictionary = Access.run_reference(w).plans[0]
	var second := World.populate(World.Maps.new().build("market",1,42),1)
	for world: Dictionary in [World.populate(w.map,2),second]:
		var other: Dictionary = Access.run_reference(world).plans.filter(
			func(item: Dictionary) -> bool: return item.entry == plan.entry and item.method == plan.method
		).front()
		assert_ne(other.context_id,plan.context_id)
		plan.samples = other.samples
		plan.hits = other.hits
		plan.margin_s = other.margin_s
		assert_eq(Trials.summary([plan],1).threshold.eligible,0)
