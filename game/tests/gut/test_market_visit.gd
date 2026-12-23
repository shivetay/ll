extends GutTest

const Access = preload("res://sim/maps/approaches.gd")
const World = Access.Check.World
const Visit = Access.Trials.Visit


func _visit(w: Dictionary, minute: int, lures := 1) -> Visit:
	var visit := Visit.new(w,{"scout":true},minute)
	visit.market = Access.Market.new(w,{"lures":lures})
	return visit


func test_lure_requires_actual_reaction_and_is_consumed_even_when_absent() -> void:
	var w := World.populate(World.Maps.new().build("market",1,41),1)
	var report := Access.run(w,{"scout":true,"lures":1})
	var plan: Dictionary = report.plans[1]
	assert_eq(plan.hits,0)
	assert_eq(plan.failures.NPC_UNAVAILABLE,32)
	assert_eq(report.code,"BELOW_THRESHOLD")
	for sample: Dictionary in plan.samples:
		assert_eq(sample.lures,0)
		assert_eq(sample.noise,600)
		assert_eq(sample.distracted,"")
		assert_false(sample.taken)
	assert_eq(_visit(w,720,0).sample(plan,"absent").code,"NO_LURE")


func test_distract_is_bound_to_stall_and_shift_including_breaks() -> void:
	var w := World.populate(World.Maps.new().build("market",1,41),2)
	w.facts = [World.gate_at(w,1680)]
	var map := World.populate(w.map,1)
	var plan: Dictionary = Access.run_reference(map).plans[1]
	var visit := _visit(w,1680)
	var sample := visit.sample(plan,"hit")
	assert_eq(sample.code,"SUCCESS")
	assert_eq(sample.distracted,w.staff[0].id)
	assert_eq(sample.lures,0)
	assert_eq(sample.noise,600)
	assert_eq(sample.tick,plan.elapsed_s)
	assert_eq(visit.market.seconds,6)
	var shift: int = w.staff[0].blocks[1].start/60
	assert_eq(_visit(w,shift+170).sample(plan,"pause").code,"NPC_UNAVAILABLE")
	assert_eq(_visit(w,shift+210).sample(plan,"back").code,"SUCCESS")
	var missing := plan.duplicate(true)
	missing.events.pop_front()
	assert_eq(visit.sample(missing,"hit").code,"NO_PLAN")
	plan.method = "quiet"
	assert_eq(visit.sample(plan,"hit").code,"NO_PLAN")
	plan.events.pop_front()
	assert_eq(visit.sample(plan,"hit").code,"NO_PLAN")


func test_expired_gate_blocks_even_public_entry_and_elapsed_time_matters() -> void:
	var w := World.populate(World.Maps.new().build("market",1,41),1)
	var report := Access.run_reference(w)
	var visit := _visit(World.populate(w.map,2),report.start_min)
	visit.gate_from = 0
	visit.gate_until = 1
	for plan: Dictionary in report.plans:
		assert_eq(visit.sample(plan,"late").code,"FACT_UNAVAILABLE")
	visit.gate_until = 86400
	visit.window = report.plans[1].elapsed_s
	assert_eq(visit.sample(report.plans[1],"short").code,"TIME_WINDOW")


func test_cannot_relabel_gate_or_cross_stalls_to_forge_a_second_method() -> void:
	var w := World.populate(World.Maps.new().build("market",1,41),1)
	var plan: Dictionary = Access.run_reference(w).plans[0]
	var world := World.populate(w.map,2)
	world.facts = [World.gate_at(w,1680)]
	var visit := _visit(world,1680)
	assert_eq(visit.sample(plan,"hit").code,"SUCCESS")
	plan.entry = w.map.hidden
	assert_eq(visit.sample(plan,"hit").code,"NO_PLAN")
	plan.entry = w.client.entries[0]
	plan.path = plan.path.slice(2,-2)
	for event: Dictionary in plan.events:
		event.at -= 2
	assert_eq(visit.sample(plan,"hit").code,"NO_PLAN")
