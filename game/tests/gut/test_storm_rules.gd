extends GutTest

const B = preload("res://meta/settlement.gd")
const Senses = preload("res://sim/ai/guard_senses.gd")


func test_storm_discount_rounds_only_at_the_end() -> void:
	assert_eq(B.prize(B.K1,false,2,true,false,false,true),[64,48,9])
	assert_eq(B.prize(B.K1,true,2,true,false,false,true),[39,24,4])
	assert_eq(B.prize(B.K1,false,2,true,false,false),[72,48,9])


func test_level_for_future_generator_is_capped_but_m1_stays_k1() -> void:
	assert_eq(B.help_level(2,0),1)
	assert_eq(B.help_level(10,0),5)
	assert_eq(B.help_level(10,2),7)
	assert_eq(B.help_level(30,5),27)


func test_storm_sight_and_background_thresholds() -> void:
	var rows := [".........",".........","........."]
	var start := Vector2i.ZERO
	assert_eq(Senses.sight(rows,start,Vector2i.RIGHT,Vector2i(5,0)),"main")
	assert_eq(Senses.sight(rows,start,Vector2i.RIGHT,Vector2i(5,0),true),"")
	assert_eq(Senses.sight(rows,start,Vector2i.RIGHT,Vector2i(4,0),true),"main")
	assert_eq(Senses.sight(rows,start,Vector2i.RIGHT,Vector2i(1,2),true),"")
	assert_true(Senses.hears(rows,start,Vector2i.RIGHT,425))
	assert_false(Senses.hears(rows,start,Vector2i.RIGHT,425,0,true))
	assert_true(Senses.hears(rows,start,Vector2i.RIGHT,426,0,true))


func test_advice_only_uses_public_outcome() -> void:
	const Panel = preload("res://ui/plan/report_panel.gd")
	assert_eq(Panel.advice({"code":"CAUGHT","secret":"north"}),"STORM_QUIET")
	assert_eq(Panel.advice({"code":"CAUGHT","secret":"south"}),"STORM_QUIET")
	assert_eq(Panel.advice({"code":"LATE_ESCAPE"}),"STORM_TIME")
	assert_eq(Panel.advice({"code":"RETREAT","stage":"copy"}),"STORM_COPY")
