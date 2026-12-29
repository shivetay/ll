extends GutTest

const Access = preload("res://sim/maps/approaches.gd")
const World = Access.Check.World


func test_market_detour_walks_to_known_gate_and_retraces_it() -> void:
	var w := World.populate(World.Maps.new().build("market",1,41),1)
	var entry: Vector2i = w.client.entries[0]
	var via: Vector2i = w.client.entries[1]
	var request := {"scout":true,"entry":entry,"deadline_min":2880}
	var gate := World.gate_at(w,720)
	var direct := Access.run(w,request,gate,"test")
	var chosen := Access.run(w,request,gate,"test",World.Maps.VERSION,via)
	assert_false(chosen.plans.is_empty())
	if chosen.plans.is_empty():
		return
	var route: Dictionary = chosen.plans[0]
	assert_eq(route.entry,entry)
	assert_eq(route.method,"quiet")
	assert_eq(route.samples.size(),32)
	assert_gt(route.elapsed_s,direct.plans[0].elapsed_s)
	var market := Access.Market.new(w,request)
	assert_true(market.valid_route(route))
	var passages := 0
	for p: Vector2i in route.path:
		if market.gates.get(p) == via:
			passages += 1
	assert_gte(passages,2)
	assert_eq(route,Access.run(w,request,gate,"test",World.Maps.VERSION,via).plans[0])
	for bad: Vector2i in [entry,w.map.target,Vector2i(-2,-2)]:
		assert_eq(Access.run(w,request,gate,"test",World.Maps.VERSION,bad).code,"BAD_REQUEST")


func test_detour_rejects_direct_samples_and_changed_path() -> void:
	var w := World.populate(World.Maps.new().build("market",1,41),1)
	var request := {"scout":true,"entry":w.client.entries[0],"deadline_min":2880}
	var gate := World.gate_at(w,720)
	var direct: Dictionary = Access.run(w,request,gate,"test").plans[0]
	var detour: Dictionary = Access.run(w,request,gate,"test",World.Maps.VERSION,w.client.entries[1]).plans[0]
	assert_ne(direct.context_id,detour.context_id)
	assert_true(Access.Trials.summary([detour],1,true).threshold.met)
	var edited := detour.duplicate(true)
	edited.path = direct.path
	assert_false(Access.Trials.summary([edited],1,true).threshold.met)
	edited = detour.duplicate(true)
	edited.samples = direct.samples
	edited.hits = direct.hits
	edited.margin_s = direct.margin_s
	assert_false(Access.Trials.summary([edited],1,true).threshold.met)


func test_door_methods_cannot_exchange_evidence() -> void:
	var w := World.populate(World.Maps.new().build("tavern",1,41),1)
	var plans: Array = Access.run(w,{"scout":true,"uses":1}).plans
	assert_ne(plans[0].method,plans[1].method)
	var edited: Dictionary = plans[0].duplicate(true)
	edited.samples = plans[1].samples
	edited.hits = plans[1].hits
	edited.margin_s = plans[1].margin_s
	assert_eq(Access.Trials.summary([edited],1).threshold.eligible,0)
