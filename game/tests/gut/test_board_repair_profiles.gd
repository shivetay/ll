extends GutTest

const Session = preload("res://solver/board_session.gd")
const INPUT := {"profile_seed":41,"generation":1,"office_ii":true,"deadline_min":3840}


func _profile(level: int, guild: int, heat := 0) -> Dictionary:
	return {"minute":960,"fatigue":0,"profile":{"level":level,"gold":200,"heat":heat,
		"reputation":Session.Board.Profiles.Player.GUILD[guild]},"hero":{"guild":guild,"kit":{}}}


func _board(profile: Dictionary, old: Dictionary = {}) -> Dictionary:
	var session := Session.new(INPUT,profile)
	if not old.is_empty():
		session.restore(old)
	for tick in 56:
		session.advance()
		if session.result.code != "SEARCHING":
			break
	assert_eq(session.result.code,"BOARD_READY")
	return session.checkpoint("test")


func test_office_follows_rank_without_redrawing_and_survives_reload() -> void:
	var old := _board(_profile(2,3))
	old.erase("office_origin")
	var promoted := _board(_profile(2,4),old)
	if is_failing():
		return
	assert_eq(promoted.cards.size(),6)
	assert_eq(promoted.cards[5].quest_seed,old.cards[4].quest_seed)
	assert_ne(promoted.cards[4].quest_seed,promoted.cards[5].quest_seed)
	assert_eq(promoted.cards[5].signature,old.cards[4].signature)
	assert_eq_deep(_board(_profile(2,4),promoted),promoted)
	var demoted := _board(_profile(2,3),promoted)
	assert_eq_deep(demoted.cards,old.cards)


func test_level_and_rank_cap_change_only_incompatible_slots() -> void:
	var old := _board(_profile(2,0,75))
	var up := _board(_profile(3,0,75),old)
	if is_failing():
		return
	assert_eq(up.replacements,[0,1,1,0,0,0])
	assert_eq(up.cards[0].signature,old.cards[0].signature)
	assert_eq(up.cards[1].k,3)
	assert_eq_deep(_board(_profile(3,0,75),up),up)
	var capped := _board(_profile(10,1,75),up)
	assert_eq(capped.cards[1].role,"rank_cap")
	assert_eq(capped.cards[1].price.reward,[99,90,20])
	var unlocked := _board(_profile(10,2,75),capped)
	assert_eq(unlocked.cards[1].role,"standard")
	assert_eq(unlocked.cards[1].k,10)
	assert_eq_deep(_board(_profile(10,2,75),unlocked),unlocked)


func test_new_equipment_is_checked_against_the_same_layouts() -> void:
	var profile := _profile(2,0,75)
	var old := _board(profile)
	profile.hero.kit.picks = 1
	profile.goods = Session.Board.Profiles.Economy.stock(profile)
	profile.goods.selected = "1"
	assert_gt(Session.Board.Profiles.snapshot(profile).hp,0)
	var session := Session.new(INPUT,profile)
	session.restore(old)
	while session.result.code == "SEARCHING":
		session.advance()
	assert_eq(session.result.code,"BOARD_READY")
	for item: Dictionary in session.result.cards:
		assert_eq(item.selection.quest_seed,old.cards[item.slot].quest_seed)
		assert_true(item.selection.candidate.comparison.available)
		assert_eq(item.selection.attempts.size(),1)


func test_level_change_while_hidden_replaces_once_and_restores_bonus_roles() -> void:
	var old := _board(_profile(2,4))
	var hot := _board(_profile(2,4,75),old)
	var cold := _board(_profile(5,4),hot)
	assert_eq(cold.cards.size(),6)
	if is_failing():
		return
	for i in [3,4,5]:
		assert_ne(cold.cards[i].quest_seed,old.cards[i].quest_seed)
		assert_eq(cold.replacements[i],1)
	assert_eq_deep(_board(_profile(5,4),cold),cold)
