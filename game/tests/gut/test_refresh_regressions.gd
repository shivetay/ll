extends GutTest

const Session = preload("res://solver/board_session.gd")
const Board = Session.Board
const INPUT := {"profile_seed":41,"generation":0,"office_ii":false,"deadline_min":4320}
const STATE := {"minute":1440,"fatigue":0,"profile":{"level":2,"gold":80,"heat":75,"reputation":100},
	"hero":{"guild":1,"kit":{}},"billing":{"losses":5}}


func _finish(session: Session) -> void:
	for i in 49:
		session.advance()
		if session.result.code != "SEARCHING":
			break
	assert_eq(session.result.code,"BOARD_READY")


func test_retained_card_must_still_match_the_role_level() -> void:
	var first := Board.select(INPUT,STATE)
	var next := INPUT.merged({"generation":1},true)
	for slot in [0,1]:
		var card: Dictionary = first.cards[slot]
		var map: Dictionary = card.selection.candidate.world.map
		var pin := {"role":card.role,"request":card.request,"attempt":map.attempt,"signature":map.signature}
		var changed := STATE.duplicate(true)
		changed.profile.level = 10 if slot == 0 else 5
		var board := Board.new(next,changed,{slot:pin})
		while board.result.code == "SEARCHING":
			board.advance()
		assert_eq(board.result.code,"INVALID_KEEP")
		assert_true(board.result.cards.is_empty())


func test_changing_progress_cannot_publish_empty_board_or_charge_early() -> void:
	var session := Session.new(INPUT,STATE)
	session.advance()
	session.result.code = "BOARD_READY"
	session.advance()
	assert_true(session.snapshot().history.is_empty())
	assert_true(session.current().is_empty())
	_finish(session)
	assert_eq(session.result.cards.size(),3)
	assert_eq(session.snapshot().history.size(),1)
	assert_eq(session.manual(0,1440,80),"SEARCHING")
	session.result.clear()
	session.advance()
	assert_eq(session.result.get("code"),"SEARCHING")
	assert_eq(session.snapshot().wallet,80)
	_finish(session)
	assert_eq(session.snapshot().wallet,40)


func test_invalid_terms_and_manual_request_agree_without_a_quote() -> void:
	var session := Session.new(INPUT,STATE)
	_finish(session)
	for row in [[101,1440],[-1,1440],[100,1439],[100,9999*1440],[100,-1]]:
		var terms := session.terms(row[0],row[1])
		assert_eq(terms.get("code",""),"BAD_REQUEST")
		assert_false(terms.has("cost"))
		assert_eq(session.manual(0,row[1],row[0]),"BAD_REQUEST")
	assert_eq(session.snapshot().used,0)


func test_closure_id_is_canonical_in_both_directions() -> void:
	var session := Session.new(INPUT,STATE)
	_finish(session)
	assert_eq(session.closed(0,1440,"  "),"BAD_REQUEST")
	assert_eq(session.closed(0,1440," c1 "),"SEARCHING")
	_finish(session)
	assert_eq(session.closed(1,1440,"c1"),"ALREADY_CLOSED")
	assert_eq(session.closed(1,1440,"\tc1\n"),"ALREADY_CLOSED")
	assert_eq(session.snapshot().generation,1)


func test_incomplete_internal_result_cannot_commit_a_refresh() -> void:
	var session := Session.new(INPUT,STATE)
	_finish(session)
	var before := session.snapshot()
	assert_eq(session.manual(0,1440,100),"SEARCHING")
	session._job.result.code = "BOARD_READY"
	session.advance()
	assert_eq(session.result.code,"BAD_REQUEST")
	assert_eq_deep(session.snapshot(),before)
	assert_eq(session.current().cards.size(),3)


func test_retained_challenge_uses_original_generation_for_random_offset() -> void:
	var state := STATE.duplicate(true)
	state.profile.heat = 0
	var first := Board.select(INPUT,state)
	var challenge: Dictionary = first.cards[3]
	var map: Dictionary = challenge.selection.candidate.world.map
	var pin := {"role":challenge.role,"request":challenge.request,"attempt":map.attempt,"signature":map.signature}
	for generation in range(1,17):
		var next := INPUT.merged({"generation":generation},true)
		if Board.new(next,state).slots[3].k == challenge.k:
			continue
		var board := Board.new(next,state,{3:pin})
		while board.result.code == "SEARCHING":
			board.advance()
		assert_eq(board.result.code,"BOARD_READY")
		assert_eq(board.result.cards[3].k,challenge.k)
		assert_eq(board.result.cards[3].price.reward.size(),3)
		return
	fail_test("Expected at least one different challenge level")
