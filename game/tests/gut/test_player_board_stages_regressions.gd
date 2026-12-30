extends GutTest

const Api = preload("res://core/offline/player_contract.gd")
const World = Api.Visit.World
const Access = Api.Visit.Access
const Trials = Access.Trials
const Stages = Trials.Stages


func _world() -> Dictionary:
	var row: Array = Api.Board.Catalog.ROWS[1]["tavern"][0]
	var seed_value := World.Maps.seed_for_version(row[0],World.Maps.VERSION,row[5],"tavern",1,row[1])
	var w := World.populate(World.Maps.new().build("tavern",1,seed_value,row[1]),2)
	w.prize = Api.Visit.Item.place(w,{"kind":"silver_cup","id":"a".repeat(64)})
	return w


func _plan() -> Dictionary:
	var w := _world()
	var result := Access.run(w,{"scout":true,"deadline_min":3840},World.gate_at(w,1680),"test")
	var p: Dictionary = result.plans.front()
	assert_eq(p.method,"key")
	assert_true(Trials.summary([p],1,true).threshold.met)
	return p


func test_walk_with_prize_keeps_all_samples_without_contract_method() -> void:
	var w := _world()
	var report := Trials.run(w,{"scout":true})
	assert_false(report.plans.is_empty())
	for plan: Dictionary in report.plans:
		assert_eq(plan.samples.size(),32)
		for sample: Dictionary in plan.samples:
			assert_false(sample.has("progress"))
	assert_eq(report,Trials.run(w,{"scout":true}))
	assert_eq(Trials.summary(report.plans,1,false,w.prize).threshold.eligible,0)


func test_key_return_must_follow_pickup_and_precede_exit() -> void:
	var plan := _plan()
	for change in ["early","late","exit","pickup","absent"]:
		var edited := plan.duplicate(true)
		var sample: Dictionary = edited.samples.front()
		match change:
			"early": sample.returns.a08 = 1
			"late": sample.returns.a08 = sample.tick+1
			"exit": sample.returns.a08 = sample.tick
			"pickup": sample.taken_tick = sample.returns.a08
			"absent": sample.erase("taken_tick")
		assert_false(Trials.summary([edited],1,true).threshold.met,change)


func test_rehashed_route_cannot_drop_or_replace_contract_target() -> void:
	var plan := _plan()
	for change in ["strip","swap","flag"]:
		var edited := plan.duplicate(true)
		for event: Dictionary in edited.events:
			if event.kind == "take":
				if change == "strip":
					event.data.erase("prize")
				elif change == "swap":
					event.data.prize.id = "b".repeat(64)
		var route := Trials._route_id(edited,1)
		for sample: Dictionary in edited.samples:
			sample.route_id = route
			match change:
				"strip":
					for key in ["returns","progress","taken_id","taken_tick","extracted_id"]:
						sample.erase(key)
				"swap":
					sample.taken_id = "b".repeat(64)
					sample.extracted_id = sample.taken_id
				"flag": sample.taken = false
		assert_false(Trials.summary([edited],1,true).threshold.met,change)


func test_any_compares_sets_of_all_prerequisites() -> void:
	var graph := [Stages.node("P",10),Stages.node("Q",10),Stages.node("A",30,["P","Q"]),
		Stages.node("B",30,["Q","P"]),Stages.node("C",50,["A","B"],"ANY")]
	assert_true(Stages.valid(graph))
	assert_eq(Stages.score(graph,["Q","P","B","A","C"]),100)
	assert_eq(graph[3].after,["Q","P"])
	for bad in [["P","P"],["P"],["P","A"]]:
		graph[3].after = bad
		assert_false(Stages.valid(graph))


func test_valid_trials_for_another_cup_cannot_certify_the_signed_one() -> void:
	var w := _world()
	var expected: Dictionary = w.prize.duplicate()
	w.prize.id = "b".repeat(64)
	var result := Access.run(w,{"scout":true,"deadline_min":3840},World.gate_at(w,1680),"test")
	assert_true(Trials.summary(result.plans,1,true,w.prize).threshold.met)
	assert_false(Trials.summary(result.plans,1,true,expected).threshold.met)
