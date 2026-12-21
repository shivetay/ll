extends GutTest

const Study = preload("res://meta/study.gd")
var s: Dictionary


func before_each() -> void:
	s = {"trained":true,"hero":{},"profile":{"level":25,"reputation":1500,"gold":30000},"minute":0}


func act(op: String, id: int, sign := -1) -> bool:
	return Study.apply(s,op,id,sign)


func build(level: int) -> void:
	for i in range(1,level+1):
		assert_true(act("build",i))
		for j in Study.Data.STEPS[i]:
			Study.advance(s,"DONE")
		assert_eq(s.study.level,i)


func test_complete_tree_prices_and_dependencies() -> void:
	build(5)
	assert_eq(s.profile.gold,19300)
	for i in 8:
		assert_true(act("buy",i))
		assert_false(act("research",i))
		assert_true(act("read",i))
		assert_false(act("read",i))
	assert_eq(s.profile.gold,15350)
	assert_false(act("research",7))
	for i in 8:
		assert_true(act("research",i))
		assert_false(act("research",i))
	assert_eq(s.profile.gold,5900)
	assert_eq(s.minute,0)
	assert_true(Study.valid(s))
	s.study.research.erase(0)
	assert_false(Study.valid(s))


func test_wrong_sign_translation_and_archive_gate() -> void:
	build(1)
	var before := s.duplicate(true)
	assert_false(act("solve",0,1))
	assert_false(act("translate",3))
	assert_false(act("solve",3,1))
	assert_eq_deep(s,before)
	assert_true(act("translate",0))
	assert_false(act("solve",0,2))
	assert_true(act("solve",1,0))
	assert_false(act("translate",1))
	assert_eq(s.profile.gold,29650)


func test_recipes_require_both_sources_in_either_order() -> void:
	build(4)
	assert_true(act("solve",0,2))
	assert_false(act("copy",0))
	for i in [1,5]:
		assert_true(act("buy",i))
		assert_true(act("read",i))
		assert_true(act("research",i))
	assert_true(act("copy",0))
	assert_false(act("copy",0))
	assert_false(act("copy",1))
	assert_true(act("translate",1))
	assert_true(act("copy",1))
	assert_eq(s.study.recipes,["archive.glaze","archive.ink"])
	assert_true(Study.valid(s))


func test_queue_only_moves_on_closure_and_previous_level_stays_active() -> void:
	build(2)
	assert_true(act("build",3))
	for status in ["ACTIVE","ABANDONED"]:
		Study.advance(s,status)
	assert_eq(s.study.level,2)
	assert_false(act("build",3))
	assert_false(act("build",4))
	assert_eq(Study.discount(s,true),5)
	Study.advance(s,"FAILED")
	assert_eq(s.study.level,3)
	assert_true(act("build",4))
	Study.advance(s,"DONE")
	assert_eq(s.study.remaining,1)
	assert_eq(Study.discount(s,false),5)
	Study.advance(s,"DONE")
	assert_eq(Study.discount(s,false),10)


func test_hideout_gates_and_lost_reputation_keep_old_features() -> void:
	s.profile.reputation = 99
	assert_false(act("build",1))
	assert_true(act("buy",0))
	s.profile.reputation = 100
	s.profile.level = 4
	assert_false(act("build",1))
	s.profile.level = 5
	build(2)
	assert_false(act("build",3))
	s.profile.reputation = 0
	assert_true(act("read",0))
	assert_true(act("research",0))
	assert_eq(Study.discount(s,true),5)
	assert_true(Study.valid(s))
