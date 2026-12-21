extends GutTest

const Study = preload("res://meta/study.gd")
const Economy = preload("res://meta/economy.gd")
const Recon = preload("res://sim/recon/recon.gd")
const Facts = preload("res://sim/recon/fact_book.gd")
var s: Dictionary


func before_each() -> void:
	s = {"trained":true,"hero":{"kit":{"picks":2}},"profile":{"level":25,"reputation":1500,"gold":30000},
		"minute":0,"ranks":[0,0,0,0,0,0,0,0,0]}
	for i in range(1,6):
		assert_true(Study.apply(s,"build",i))
		for j in Study.Data.STEPS[i]:
			Study.advance(s,"FAILED")


func research(i: int) -> void:
	for op in ["buy","read","research"]:
		assert_true(Study.apply(s,op,i))


func test_k10_price_heat_and_discount_cap() -> void:
	assert_eq(Recon.price(10,4,0,0,true,Study.discount(s,true)),90)
	research(3)
	assert_eq(Recon.price(10,4,0,0,true,Study.discount(s,true)),80)
	assert_eq(Recon.price(10,4,50,0,true,Study.discount(s,true)),96)
	assert_eq(Recon.price(10,4,50,6,true,Study.discount(s,true)),96)
	assert_eq(Study.discount(s,false),10)


func test_training_xp_frozen_at_start_and_no_free_credit() -> void:
	research(2)
	s.profile.level = 16
	assert_eq(Study.training(s,false),0)
	s.goods = Economy.stock(s)
	s.goods.credit = true
	s.goods.settled["visit"] = true
	assert_true(Economy.apply(s,["train","A08"],"","one"))
	research(6)
	assert_eq(s.goods.session.xp,80)
	assert_true(Economy.valid(s))
	s.goods.session = {}
	s.goods.credit = true
	assert_true(Economy.apply(s,["train","A08"],"","two"))
	assert_eq(s.goods.session.xp,88)
	assert_true(Economy.valid(s))
	s.goods.session.xp += 8
	assert_false(Economy.valid(s))


func test_one_rounding_for_hideout_only() -> void:
	s.goods = Economy.stock(s)
	s.goods.tools["1"].hp = 58
	assert_eq(Economy.quote(s,["repair","1"]).delta,-2)
	research(2)
	assert_eq(Economy.quote(s,["repair","1"]).delta,-1)
	assert_eq(Economy.quote(s,["repair","1"],"",true).delta,-2)


func test_limits_and_non_stacking_for_trade_and_dialogue() -> void:
	research(0)
	assert_eq(Study.loot(s,450,700),321)
	assert_eq(Study.loot(s,450,800),360)
	research(4)
	assert_eq(Study.persuade(s,94),95)
	assert_eq(Study.persuade(s,60),62)


func test_extension_rights_have_no_retroactive_reward() -> void:
	assert_eq(Study.harvest_bonus(s,3),0)
	assert_eq(Study.archive_types(s),[])
	research(1)
	for i in [0,1,2,4,5]:
		assert_eq(Study.harvest_bonus(s,i),0)
	assert_eq(Study.harvest_bonus(s,3),1)
	assert_eq(Study.harvest_bonus(s,15),1)
	research(3)
	research(7)
	assert_eq(Study.archive_types(s),["archive.deposit"])


func test_library_grants_once_per_fact_with_hard_expiry() -> void:
	for level in [3,4,5]:
		var f := Facts.new()
		f.add("new","a","rumour",500,0,100)
		f.add("old","b","rumour",500,0,10)
		f.add("hard","c","rumour",500,0,100,150)
		f.extend_library(20,3000,level)
		f.extend_library(30,3000,5)
		assert_eq(f.snapshot().new.expires_min,2980 if level == 5 else 1540)
		assert_eq(f.snapshot().old.expires_min,10)
		assert_eq(f.snapshot().hard.expires_min,150)
