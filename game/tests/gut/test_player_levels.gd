extends GutTest

const P = preload("res://meta/player.gd")
const XP := [0,100,262,460,694,964,1372,1828,2332,2884,3484,4132,4828,5572,6364,
	7204,8314,9484,10714,12004,13354,14764,16234,17764,19354,21004,22714,24484,26314,28204]


func fresh() -> Dictionary:
	var s := {"profile": preload("res://core/profile.gd").initial(), "identity": "technical",
		"ranks": [0,0,0,0,0,0,0,0,0]}
	assert_true(P.create(s, "Runa", 0, 0))
	return s


func test_every_threshold_and_carry() -> void:
	for i in range(1, 30):
		var s := fresh()
		P.reward(s, XP[i] - 1, 0)
		assert_eq(s.profile.level, i)
		P.reward(s, 1, 0)
		assert_eq(s.profile.level, i + 1)
		assert_eq(s.profile.skill_points, i + int((i + 1) / 5))
	var hero := fresh()
	P.reward(hero, 250, 0)
	P.reward(hero, 220, 0)
	assert_eq(P.progress(hero), [10, 234])
	assert_eq(hero.profile.level, 4)
	P.reward(hero, 28214 - 470, 0)
	assert_eq(P.progress(hero), [10, 0])
	assert_eq(hero.profile.skill_points, 35)


func test_hysteresis_and_repeated_promotions() -> void:
	var s := fresh()
	P.reward(s, 28204, 3000)
	assert_eq(s.profile.skill_points, 40)
	for i in range(5, 0, -1):
		var floor_r: int = [0,85,255,595,1275,2550][i]
		P.reward(s, 0, floor_r - s.profile.reputation)
		assert_eq(s.hero.guild, i)
		P.reward(s, 0, -1)
		assert_eq(s.hero.guild, i - 1)
		P.reward(s, 0, P.GUILD[i] - floor_r + 1)
		assert_eq(s.hero.guild, i)
		assert_eq(s.profile.skill_points, 40)
	assert_eq(s.hero.highest, 5)
	assert_true(P.valid(s))
