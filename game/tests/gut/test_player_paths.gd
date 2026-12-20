extends GutTest

const P = preload("res://meta/player.gd")


func fresh() -> Dictionary:
	return {"profile": preload("res://core/profile.gd").initial(), "identity": "technical",
		"ranks": [0,0,0,0,0,0,0,0,0]}


func test_origins_names_and_single_commit() -> void:
	for bad in ["a", "00", "  ", "---", "123456789012345678901", "Łukasz!"]:
		assert_false(P.create(fresh(), bad, 0, 0))
	for i in 9:
		var s := fresh()
		assert_true(P.create(s, "  Łucja O'Neil  ", i, 1))
		assert_eq(s.hero.name, "Łucja O'Neil")
		assert_false(P.create(s, "Inny", 2, 0))
		assert_eq(s.profile.gold, 90 if i == 2 else 55)
		assert_eq(s.hero.kit.picks, 6 if i == 1 else 3)
		assert_eq(s.hero.trust.values(), [5])
		assert_true(P.valid(s))


func test_all_masteries_reset_and_no_repeat() -> void:
	for i in 9:
		var s := fresh()
		P.create(s, "Jan", 0, 0)
		P.reward(s, 2332, 0)
		assert_false(P.trial(s, i, [0,1,2,3]))
		for grade in 5:
			assert_true(P.buy(s, i, grade + 1))
		assert_eq(s.profile.skill_points, 0)
		assert_false(P.buy(s, i, 6))
		assert_false(P.trial(s, i, [1,0,2,3]))
		assert_true(P.trial(s, i, [0,1,2,3]))
		assert_false(P.trial(s, i, [0,1,2,3]))
		P.reward(s, 30000, 3000)
		assert_true(P.buy(s, i, 6))
		assert_eq(s.profile.skill_points, 27)
		var gold: int = s.profile.gold
		assert_true(P.reset(s))
		assert_eq(s.profile.gold, gold)
		assert_eq(s.profile.skill_points, 40)
		assert_true(s.hero.mastered[i])
		assert_false(P.reset(s))
		P.buy(s, i, 1)
		assert_false(P.reset(s))
		s.profile.gold = 1500
		assert_true(P.reset(s))
		assert_eq(s.profile.gold, 0)
		assert_true(P.valid(s))


func test_limits_and_migration() -> void:
	var s := fresh()
	s.identity = "incomplete"
	s.profile.merge({"level": 10, "xp": 54, "gold": 127, "skill_points": 2}, true)
	s.ranks[1] = 3
	var old: Dictionary = s.profile.duplicate()
	assert_true(P.create(s, "Marek", 2, 0))
	assert_eq(s.profile, old)
	assert_eq(P.stats(s).slots, 2)
	P.reward(s, 600, 0)
	assert_eq(s.profile.level, 11)
	assert_eq(s.profile.skill_points, 3)
	assert_eq(P.stats(s, 61).noise, 55)
	assert_eq(P.stats(s, 61).excess, 6)
	assert_eq(P.chance(1), 5)
	assert_eq(P.chance(99), 95)
	s.profile.skill_points += 1
	assert_false(P.valid(s))


func test_stat_caps_and_hero_snapshot() -> void:
	var s := fresh()
	P.create(s, "Anna", 4, 0)
	var stats := P.stats(s, 100, {"bag": 8, "discount": 25, "capacity": 10, "potions": 4,
		"fatigue": 60, "fence": 99, "masters": 4, "mythic": 2})
	for key: String in P.CAPS:
		assert_eq(stats[key], P.CAPS[key], key)
	var copy := P.frozen(s, "a".repeat(32))
	assert_true(P.valid_frozen(copy))
	copy.ranks[1] = 9
	assert_false(P.valid_frozen(copy))
	assert_eq(s.ranks[1], 0)


func test_all_nine_masteries_persist_after_rebuilds() -> void:
	var s := fresh()
	P.create(s, "Anna", 0, 0)
	P.reward(s, 28204, 3000, 15000)
	for i in 9:
		for grade in 5:
			assert_true(P.buy(s, i, grade + 1))
		assert_true(P.trial(s, i, [0,1,2,3]))
		assert_true(P.reset(s))
		assert_eq(s.hero.mastered.count(true), i + 1)
		assert_eq(s.profile.skill_points, 40)
		assert_true(P.valid(s))
	assert_eq(s.profile.xp, 33354)
	assert_eq(s.profile.reputation, 3990)
	assert_eq(s.profile.gold, 11455)
	for grade in 5:
		assert_true(P.buy(s, 0, grade + 1))
	assert_false(P.trial(s, 0, [0,1,2,3]))
	assert_true(P.buy(s, 0, 6))


func test_corrupt_creation_state_is_rejected() -> void:
	var s := fresh()
	P.create(s, "Anna", 0, 0)
	for bad in [{"trust":{"Wiktor":"5"}}, {"kit":{"picks":-2}}, {"highest":6}, {"origin":9}]:
		var broken := s.duplicate(true)
		broken.hero.merge(bad, true)
		assert_false(P.valid(broken), str(bad))
