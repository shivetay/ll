extends GutTest

const Effects = preload("res://solver/technical_settlement.gd")


func _state(protected: bool) -> Dictionary:
	var s := {"identity":"technical","profile":Effects.Profiles.Player.Profile.initial(),
		"ranks":[0,0,0,0,0,0,0,0,0],"fatigue":0,"minute":960}
	Effects.Profiles.Player.create(s,"Runa",2,0)
	Effects.Profiles.Player.reward(s,0,100)
	s.profile.heat = 30
	s.hero.kit.lure = 1
	s.goods = Effects.Profiles.Economy.stock(s)
	s.goods.selected = "1"
	s.goods.tools["1"].hp = 10
	s.billing = {"entries":{},"minutes":720,"losses":2}
	s.board = {"active":{"id":"a","start":960,"protected":protected,"offer":{"k":5,"storm":0,
		"price":{"skulls":1,"reward":[165,90,16]}}}}
	return s


func _report() -> Dictionary:
	return {"method":"distract","training":false,"tool":"1","hp":10,"lures":1,"start":1680,
		"finish":3120,"fatigue":6,"run":{"code":"NPC_UNAVAILABLE","spent":true,
		"steps":[["ENTER",0,0],["STOP",0,120]]}}


func test_escape_penalty_and_lure_once_even_without_loot() -> void:
	for protected in [true,false]:
		var s := _state(protected)
		var r := _report()
		assert_true(Effects.apply(s,r))
		assert_eq(s.profile.gold,90)
		assert_eq(s.profile.xp,0)
		assert_eq(s.profile.reputation,98 if protected else 96)
		assert_eq(s.profile.heat,27 if protected else 29)
		assert_eq(s.hero.kit.lure,0)
		assert_eq(s.billing.entries.a.reason,"escape")
		assert_eq(s.billing.entries.a.loot,"lost")
		assert_eq(s.billing.entries.a.fine,0)
		assert_eq(s.billing.entries.a.roll,-1)
		assert_eq(s.billing.losses,3)
		assert_eq(s.billing.minutes,0)
		assert_eq(s.goods.tools["1"].hp,10)
		assert_false(Effects.apply(s,r))


func test_training_pick_does_not_consume_own_tool() -> void:
	for training in [true,false]:
		var s := _state(false)
		var r := _report()
		r.method = "force"
		r.training = training
		r.run.code = "SUCCESS"
		if training:
			s.board.active.offer.storm = 4
			r.hp = 100
		assert_true(Effects.apply(s,r))
		assert_eq(s.goods.tools["1"].hp,10 if training else 5)
		assert_eq(s.goods.selected,"1" if training else "")
		assert_eq(s.hero.kit.lure,1)
		assert_eq(s.billing.losses,0)


func test_real_escape_advances_library_once_but_preview_does_not() -> void:
	for owner in ["","player"]:
		var s := _state(true)
		s.trained = true
		s.study = Effects.Profiles.Player.Study.stock(s)
		s.study.level = 3
		s.study.remaining = 2
		assert_true(Effects.apply(s,_report(),owner))
		assert_false(Effects.apply(s,_report(),owner))
		assert_eq(s.study.remaining,2 if owner == "" else 1)
