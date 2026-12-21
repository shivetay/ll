extends GutTest

const City = preload("res://meta/city.gd")
const Player = preload("res://meta/player.gd")
var s: Dictionary


func before_each() -> void:
	s = {"identity":"technical", "minute":960, "fatigue":65, "trained":true,
		"profile":Player.Profile.initial(), "ranks":[0,0,0,0,0,0,0,0,0]}
	assert_true(Player.create(s, "Runa", 6, 0))


func test_training_and_fame_gates_ignore_origin_bonus() -> void:
	assert_eq(s.hero.trust.Tymon, 5)
	assert_true(City.offer(s,"potion").is_empty())
	s.profile.reputation = 100
	assert_eq(City.offer(s,"potion").delta, -15)
	s.trained = false
	assert_false(City.apply(s,"pick"))
	assert_true(City.offer(s,"meal").is_empty())


func test_heat_and_trust_only_on_personal_shift() -> void:
	s.hero.trust.Gunnar = 100
	s.minute = 180
	assert_eq(City.offer(s,"pick").delta, -11)
	s.minute = 720
	for tier in 4:
		s.profile.heat = tier * 25
		assert_eq(City.offer(s,"pick").delta, [-12,-14,-15,-16][tier])
	assert_true(City.apply(s,"pick"))
	assert_eq(s.hero.kit.picks, 4)
	assert_true(City.apply(s,"sell:4"))
	assert_eq(s.profile.gold, 42)
	assert_false(City.apply(s,"sell:4"))
	assert_true(Player.valid(s))


func test_meal_room_and_authority() -> void:
	assert_true(City.apply(s,"meal"))
	assert_false(City.apply(s,"meal"))
	assert_eq(City.offer(s,"room").until, 1440)
	assert_true(City.apply(s,"room"))
	assert_eq(s.fatigue, 0)
	assert_eq(s.profile.gold, 20)
	s.profile.heat = 25
	s.profile.gold = 30
	assert_false(City.apply(s,"bribe"))
	assert_true(City.apply(s,"wait:480"))
	assert_true(City.apply(s,"bribe"))
	assert_eq(s.profile.heat, 5)
	assert_eq(s.profile.gold, 0)


func test_market_only_after_fifth_closure_at_next_dawn() -> void:
	for i in 5:
		City.return_home(s, {"contract":"ACTIVE","active":10})
		assert_false(City.market(s))
		City.return_home(s, {"contract":"FAILED","active":10})
	assert_false(City.market(s))
	assert_true(City.apply(s,"wait:300"))
	assert_true(City.market(s))
	assert_true(City.apply(s,"wait:480"))
	assert_true(City.apply(s,"wait:300"))
	assert_false(City.market(s))


func test_all_origins_keep_one_contact_through_city_actions() -> void:
	for origin in 9:
		var hero := {"identity":"technical","trained":true,"minute":960,"fatigue":0,
			"profile":Player.Profile.initial(),"ranks":[0,0,0,0,0,0,0,0,0]}
		assert_true(Player.create(hero,"Runa",origin,0))
		assert_true(City.apply(hero,"wait:300"))
		assert_eq(hero.hero.trust,{Player.CONTACT[origin]:5})
		assert_true(City.offer(hero,"potion").is_empty())


func test_market_stock_purchase_repair_dye_and_daily_trust_cap() -> void:
	s.profile.gold = 200
	s.profile.heat = 75
	assert_true(City.apply(s,"wait:480"))
	for i in 3:
		assert_true(City.apply(s,"market_copper"))
	assert_eq(s.goods.materials.copper,[11,11,11])
	assert_eq(s.hero.trust.Greta,2)
	assert_true(City.apply(s,"dye"))
	assert_eq(s.hero.look,1)
	s.goods.tools["1"].hp = 50
	assert_true(City.apply(s,"repair:1"))
	assert_eq(s.goods.tools["1"].hp,100)
	assert_false(City.apply(s,"repair:1"))
	assert_true(Player.valid(s))
	s.city.trade.Greta[1] = 3
	assert_false(Player.valid(s))


func test_midnight_and_specialist_shift_boundaries() -> void:
	for minute in [960,1139,1259]:
		s.minute = minute
		assert_false(City.offer(s,"fine").is_empty())
	for minute in [1260,1440,2399]:
		s.minute = minute
		assert_true(City.offer(s,"fine").is_empty())
		assert_false(City.offer(s,"copper").is_empty())
	s.minute = 1440
	assert_eq(City.offer(s,"room").until,2880)
