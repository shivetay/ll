extends GutTest

const C = preload("res://meta/contract.gd")
var s: Dictionary


func before_each() -> void:
	s = {"trained":true,"hero":{"guild":1},"profile":{"level":4,"gold":300},"minute":960,"fatigue":0}
	assert_true(C.apply(s,"accept","K4.1","slot-1"))


func test_weights_on_every_branch_and_cycles() -> void:
	var graph := {"a":[50,[],[],["b"]],"b":[50,[],[],["a"]],
		"copy":[50,[],["a","b"],[]],"return":[0,["copy"],[],[]]}
	assert_true(C.Graph.valid(graph))
	assert_false(C.Graph.ready(graph,"b",["a"]))
	graph.b[0] = 45
	assert_false(C.Graph.valid(graph))
	graph.b[0] = 50
	graph.a[1] = ["copy"]
	assert_false(C.Graph.valid(graph))
	graph.a[1] = []
	graph.erase("return")
	assert_false(C.Graph.valid(graph))


func test_exact_return_and_replay() -> void:
	assert_true(C.apply(s,"scout","slot-1",""))
	assert_false(C.apply(s,"scout","slot-1",""))
	assert_eq(C.slack(s),0)
	assert_false(C.record(s,"slot-1","first","copy",1920,60,s.contract.key))
	assert_true(C.record(s,"slot-1","first","signature",1920,60,""))
	assert_eq(C.weight(s.contract),50)
	assert_true(C.valid(s))
	assert_false(C.record(s,"slot-1","first","copy",3360,60,s.contract.key))
	assert_false(C.record(s,"slot-1","second","copy",3360,60,"other"))
	assert_true(C.record(s,"slot-1","second","copy",3360,60,s.contract.key))
	assert_eq(s.minute,4560)
	assert_eq(s.contract.status,"done")
	assert_eq(C.weight(s.contract),100)
	assert_true(C.valid(s))
	assert_false(C.record(s,"slot-1","second","copy",3360,60,s.contract.key))
	assert_eq(s.profile.gold,300)


func test_strict_window_and_expiry() -> void:
	assert_false(C.record(s,"slot-1","first","signature",1979,60,""))
	assert_false(C.record(s,"slot-1","first","signature",2039,60,""))
	s.minute += 721
	assert_false(C.apply(s,"scout","slot-1",""))
	s.minute = s.contract.deadline
	C.expire(s)
	assert_eq(s.contract.status,"expired")
	assert_eq(s.contract.receipt,s.contract.key)
	assert_true(C.valid(s))
	s.contract.deadline += 1
	assert_false(C.valid(s))


func test_first_stage_reserves_a_full_day_for_the_copy() -> void:
	var late := s.duplicate(true)
	late.minute += 721
	var before := late.duplicate(true)
	assert_false(C.record(late,"slot-1","first","signature",1920,60,""))
	assert_eq(late,before)
	s.minute += 720
	assert_true(C.record(s,"slot-1","first","signature",1920,60,""))
	assert_true(C.record(s,"slot-1","second","copy",3360,60,s.contract.key))
	assert_eq(s.minute,s.contract.deadline)
	assert_true(C.valid(s))
