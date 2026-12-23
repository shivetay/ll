extends GutTest

const World = preload("res://sim/maps/world.gd")
const Check = preload("res://sim/maps/validation.gd")


func _key(id: String, source: Vector2i, lock: Vector2i) -> Dictionary:
	return {"id":id,"source":source,"lock":lock,"due_s":1800}


func test_key_is_returned_to_source_before_exit_at_exact_deadline() -> void:
	var w := World.populate(World.Maps.new().build("market",1,0),1)
	var key := _key("a",Vector2i.ZERO,w.map.target)
	var request := {"entry":w.client.entries[0],"keys":[key]}
	var result := Check.run(w,request)
	assert_eq("OK",result.code)
	var plan: Dictionary = result.plans[0]
	key.due_s = plan.returns.a
	assert_lt(key.due_s,plan.elapsed_s)
	assert_eq(Check.run(w,request).code,"OK")
	key.due_s -= 1
	assert_eq(Check.run(w,request).code,"KEY_LATE")
	assert_eq(Check.run(w).code,"OK")


func test_key_dependencies_are_resolved_without_array_order_or_cycles() -> void:
	var w := World.populate(World.Maps.new().build("market",1,0),1)
	var a := _key("a",Vector2i.ZERO,Vector2i.RIGHT)
	var b := _key("b",Vector2i.RIGHT,w.map.target)
	var result := Check.run(w,{"keys":[b,a]})
	assert_eq(result.code,"OK")
	assert_eq_deep(result,Check.run(w,{"keys":[a,b]}))
	assert_lt(result.plans[0].returns.b,result.plans[0].returns.a)
	a.source = w.map.target
	assert_eq(Check.run(w,{"keys":[a,b]}).code,"DEPENDENCY_CYCLE")
	a.source = a.lock
	assert_eq(Check.run(w,{"keys":[a]}).code,"DEPENDENCY_CYCLE")


func test_bad_keys_budget_and_blocked_passages_are_distinct() -> void:
	var w := World.populate(World.Maps.new().build("market",1,0),1)
	var key := _key("a",Vector2i.ZERO,w.map.target)
	assert_eq(Check.run(w,{"keys":[key,key]}).code,"BAD_KEY")
	assert_eq(Check.run(w,{"keys":[key,key,key,key]}).code,"SEARCH_LIMIT")
	key.lock = w.client.entries[0]
	assert_eq(Check.run(w,{"entry":key.lock,"keys":[key]}).code,"NO_PLAN")
	assert_eq(Check.run(w,{"keys":[key]}).code,"OK")


func test_locks_cannot_be_crossed_while_fetching_a_key() -> void:
	var w := World.populate(World.Maps.new().build("market",1,0),1)
	var gate := Vector2i(-1,0)
	var key := _key("a",Vector2i.RIGHT,Vector2i.ZERO)
	var request := {"keys":[key],"entry":gate,"scout":true}
	var copy := request.duplicate(true)
	assert_eq(Check.run(w,request).code,"NO_PLAN")
	assert_eq_deep(request,copy)
	request.entry = Vector2i(3,1)
	assert_eq(Check.run(w,request).code,"OK")
