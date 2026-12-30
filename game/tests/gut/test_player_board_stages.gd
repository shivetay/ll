extends GutTest

const Stages = preload("res://sim/contract_stages.gd")


func test_weights_order_retries_and_return() -> void:
	var graph := Stages.theft("key")
	assert_true(Stages.valid(graph))
	assert_eq(Stages.score(graph,["GIVE_BACK","TAKE","TAKE","EXIT"]),60)
	assert_eq(Stages.score(graph,["TAKE","GIVE_BACK","STOP","EXIT"]),70)
	assert_eq(Stages.score(graph,["TAKE","GIVE_BACK","EXIT","EXIT"]),100)
	for method in ["force","quiet","distract"]:
		graph = Stages.theft(method)
		assert_eq(Stages.score(graph,["EXIT","TAKE","GIVE_BACK"]),60)
		assert_eq(Stages.score(graph,["TAKE","EXIT"]),100)
	assert_false(Stages.valid(Stages.theft("unknown")))


func test_any_locks_alternatives_and_all_waits_for_both() -> void:
	var graph := [
		Stages.node("EXIT",30,["TAKE","GIVE_BACK"]),
		Stages.node("TAKE",40,["A","B"],"ANY"),
		Stages.node("A",20),Stages.node("B",20),Stages.node("GIVE_BACK",10)]
	assert_true(Stages.valid(graph))
	assert_eq(Stages.score(graph,["A","B","TAKE","EXIT"]),60)
	assert_eq(Stages.score(graph,["B","TAKE","GIVE_BACK","EXIT"]),100)
	assert_eq(Stages.score(graph,["A","GIVE_BACK","TAKE","EXIT"]),100)
	graph[2].weight = 21
	assert_false(Stages.valid(graph))


func test_reject_invalid_graphs_before_counting() -> void:
	for bad in [[],[42],[Stages.node("A",100,["B"])],
			[Stages.node("A",50),Stages.node("A",50)],
			[Stages.node("A",60,["B"]),Stages.node("B",40,["A"])],
			[Stages.node("A",99)],[Stages.node("A",101),Stages.node("B",-1)],
			[Stages.node("A",60),Stages.node("B",40,["A","A"])],
			[Stages.node("A",60),Stages.node("B",40,["A"],"X")]]:
		assert_false(Stages.valid(bad))
		assert_eq(Stages.score(bad,["A","B"]),-1)


func test_report_breakdown_only_credits_completed_steps() -> void:
	var r := {"method":"key","run":{"steps":[["TAKE"],["STOP"]]}}
	var earned := {}
	assert_eq(Stages.report(r,earned),60)
	assert_eq(earned,{"TAKE":60})
	r.run.steps = [["STOP"]]
	assert_eq(Stages.report(r,earned),0)
	assert_eq(earned,{})
