extends GutTest

const B = preload("res://meta/settlement.gd")
var s: Dictionary


func before_each() -> void:
	s = {"profile":preload("res://core/profile.gd").initial(),"identity":"technical","ranks":[0,0,0,0,0,0,0,0,0]}
	assert_true(B.Player.create(s,"Runa",0,0))
	B.Player.reward(s,0,100)


func report(id: String, code: String, status: String) -> Dictionary:
	return {"visit_id":id,"code":code,"contract":status,"number":1,"outcome":"SUCCESS",
		"player":{"billing":{"level":1,"scouted":false},"gear":{"pick":"1"}},"effects":{}}


func test_limit_rounding_and_rank_cap_have_no_extra_bonus() -> void:
	assert_eq(B.prize([165,90,16],true,2,false,false,false),[99,45,8])
	assert_eq(B.prize([290,150,26],false,2,false,true,false),[290,165,26])
	assert_eq(B.prize([100,100,100],false,3,true,true,true),[140,150,140])
	for level in [4,5]:
		var r := report(str(level),"SUCCESS","DONE")
		r.player.billing.level = level
		assert_true(B.visit(s,r))
		assert_eq(s.profile.xp,48 if level == 4 else 72)


func test_protection_is_only_for_first_three_random_offers() -> void:
	for i in 5:
		assert_false(B.protected_offer(false,i))
		assert_eq(B.protected_offer(true,i),i<3)
	assert_eq(B.penalty("caught",1,120,true),{"fine":9,"heat":10,"risk":15,"loss":2})
	assert_eq(B.penalty("caught",1,1000,false).fine,32)
	assert_eq(B.penalty("retry",1,0,true).heat,3)
	assert_eq(B.penalty("caught",1,0,false).fine,0)
	assert_eq(B.penalty("breach",2,0,false).loss,4)


func test_captures_preserve_purse_and_charge_each_visit_once() -> void:
	var r := report("one","CAUGHT","ACTIVE")
	r.kit = {"gold":120,"refund":12}
	r.effects.ledger = true
	assert_true(B.visit(s,r))
	assert_eq(r.kit.gold,120)
	assert_eq(s.profile.gold,47)
	assert_eq(s.profile.heat,17)
	assert_eq(s.profile.reputation,96)
	assert_eq(s.billing.entries.one.loot,"lost")
	assert_eq(s.billing.losses,0)
	var snapshot := s.duplicate(true)
	assert_false(B.visit(s,r))
	assert_eq_deep(s,snapshot)
	assert_true(B.visit(s,report("two","CAUGHT","FAILED")))
	assert_eq(s.profile.gold,40)
	assert_eq(s.billing.losses,1)
	assert_eq(s.profile.xp,0)
	assert_true(B.valid(s))
	s.billing.entries.one.before[3] = 101
	assert_false(B.valid(s))


func test_confiscation_never_takes_last_or_loaned_pick() -> void:
	s.goods = B.Player.Economy.stock(s)
	s.goods.selected = "1"
	var r := report("one","CAUGHT","ACTIVE")
	assert_eq(B._confiscate(s,{},0,30),"")
	assert_eq(B._confiscate(s,r,30,30),"")
	assert_eq(B._confiscate(s,r,29,30),"1")
	assert_eq(s.goods.selected,"")
	r.player.gear.pick = "2"
	assert_eq(B._confiscate(s,r,0,30),"2")
	r.player.gear.pick = "3"
	assert_eq(B._confiscate(s,r,0,30),"")
	assert_true(B.Player.valid(s))


func test_abandon_escape_and_recovery() -> void:
	assert_true(B.visit(s,report("try","RETREAT","ACTIVE")))
	assert_eq(s.profile.reputation,100)
	assert_true(B.abandon(s,"try"))
	assert_false(B.abandon(s,"try"))
	assert_eq(s.profile.reputation,97)
	assert_eq(s.billing.losses,0)
	assert_true(B.visit(s,report("exit","RETREAT","FAILED")))
	assert_eq(s.profile.reputation,95)
	assert_eq(s.billing.losses,1)
	var r := report("win","SUCCESS","DONE")
	r.number = 2
	assert_true(B.visit(s,r))
	assert_eq(s.profile.xp,42)
	assert_eq(s.billing.losses,0)
	assert_eq(s.profile.heat,0)


func test_k4_proof_survives_capture_partial_xp_only_on_expiry() -> void:
	s.contract = B.Player.Contract.offer("order",960,1,1)
	s.contract.proofs.append({"stage":"signature"})
	var r := report("proof","CAUGHT","ACTIVE")
	r.stage = "signature"
	r.effects.signature = true
	s.k4 = {"history":[r]}
	assert_true(B.visit(s,r))
	assert_eq(s.billing.entries.proof.loot,"proof")
	assert_eq(s.profile.xp,0)
	s.contract.status = "expired"
	B.close(s)
	B.close(s)
	assert_eq(s.profile.xp,10)
	assert_eq(s.billing.losses,1)
	assert_eq(s.profile.heat,22)


func test_k4_final_capture_overrides_deadline_and_awards_only_earned_half() -> void:
	s.contract = B.Player.Contract.offer("order",960,1,1)
	var r := report("copy","CAUGHT","FAILED")
	r.stage = "copy"
	r.weight = 50
	r.effects.ledger = true
	s.k4 = {"history":[{"code":"SUCCESS"},r]}
	s.contract.status = "failed"
	assert_true(B.visit(s,r))
	B.close(s)
	assert_eq(s.profile.xp,10)
	assert_eq(s.profile.reputation,93)
	assert_eq(s.billing.entries.copy.reason,"caught")
	assert_eq(s.billing.entries.copy.loot,"lost")
	assert_eq(s.billing.losses,1)


func test_minutes_carry_and_partial_success_removes_no_extra_heat() -> void:
	assert_eq(B.activity(s,720),0)
	assert_eq(B.activity(s,720),3)
	s.profile.heat = 100
	var r := report("partial","SUCCESS","DONE")
	r.outcome = "PARTIAL"
	assert_true(B.visit(s,r))
	assert_eq(s.profile.heat,97)
	assert_eq(s.billing.entries.partial.bags,1)
	assert_eq(s.profile.gold,114)


func test_confiscation_requires_another_usable_pick() -> void:
	s.goods = B.Player.Economy.stock(s)
	s.goods.selected = "1"
	s.goods.tools["2"].hp = 9
	s.goods.tools["3"].hp = 0
	var r := report("one","CAUGHT","ACTIVE")
	assert_eq(B._confiscate(s,r,0,30),"")
	assert_eq(s.goods.selected,"1")
	s.goods.tools["2"].hp = 10
	assert_eq(B._confiscate(s,r,0,30),"1")
	assert_true(B.Player.valid(s))


func test_old_scout_flag_and_new_duration_validation() -> void:
	var r := report("old","SUCCESS","DONE")
	r.player = B.Player.frozen(s,"0123456789abcdef0123456789abcdef")
	r.player.gear = B.Player.Economy.freeze(s)
	r.player.billing = {"version":1,"level":1,"scouted":true}
	assert_true(B.Player.valid_frozen(r.player))
	assert_true(B.visit(s,r))
	assert_eq(s.billing.minutes,720)
	assert_eq(s.profile.xp,53)
	r.player.billing.version = 2
	assert_false(B.Player.valid_frozen(r.player))
	for minutes in [0,719,1441]:
		r.player.billing.scout_minutes = minutes
		assert_false(B.Player.valid_frozen(r.player))
	r.player.billing.scout_minutes = 1440
	assert_true(B.Player.valid_frozen(r.player))
