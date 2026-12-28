extends GutTest

const Session = preload("res://solver/board_session.gd")


func test_only_first_manual_refresh_at_full_trust_is_free() -> void:
	assert_eq(Session.cost(10,79,0),200)
	assert_eq(Session.cost(10,99,0),200)
	assert_eq(Session.cost(10,100,0),0)
	assert_eq(Session.cost(10,100,1),200)
	assert_eq(Session.cost(30,0,2),600)


const INPUT := {"profile_seed":41,"generation":0,"office_ii":false,"deadline_min":4319}
const STATE := {"minute":1439,"fatigue":0,"profile":{"level":2,"gold":80,"heat":75,"reputation":0},
	"hero":{"guild":0,"kit":{}},"billing":{"losses":5}}


func _finish(session: Session) -> void:
	for i in 49:
		session.advance()
		if session.result.code != "SEARCHING":
			break
	assert_eq(session.result.code,"BOARD_READY")


func test_three_uses_dawn_and_close_retry() -> void:
	var session := Session.new(INPUT,STATE)
	_finish(session)
	for i in 3:
		assert_eq(session.manual(i,1439,100),"SEARCHING")
		assert_eq(session.manual(i,1439,100),"STALE_BOARD")
		_finish(session)
		assert_eq(session.snapshot().wallet,[80,40,0][i])
		assert_eq(session.snapshot().used,i+1)
		assert_eq(session.manual(i,1439,100),"STALE_BOARD")
	assert_eq(session.manual(3,1439,100),"REFRESH_LIMIT")
	assert_eq(session.closed(3,1439,"c1"),"SEARCHING")
	_finish(session)
	assert_eq(session.closed(4,1439,"c1"),"ALREADY_CLOSED")
	assert_eq(session.snapshot().used,3)
	assert_eq(session.manual(4,1440,99),"NO_FUNDS")
	assert_eq(session.manual(4,1440,100),"SEARCHING")
	_finish(session)
	assert_eq(session.snapshot().used,1)
	assert_eq(session.snapshot().history.size(),6)
	assert_eq(session.manual(5,1439,100),"BAD_REQUEST")


func test_storm_and_chosen_card_survive_without_rerolling_or_reusing_old_wallet() -> void:
	var session := Session.new(INPUT,STATE)
	_finish(session)
	var before := session.snapshot()
	session.result.cards[2].request.family = "invalid"
	assert_eq(session.manual(0,1439,79,2),"INVALID_KEEP")
	assert_eq(session.manual(0,1439,80,2),"SEARCHING")
	session.advance()
	session.cancel()
	assert_eq(session.result.code,"BOARD_READY")
	assert_eq(session.result.cards[2].request.family,"market")
	assert_eq_deep(session.snapshot(),before)
	assert_eq(session.manual(0,1439,80,2),"SEARCHING")
	_finish(session)
	var report := session.snapshot()
	assert_eq(report.wallet,40)
	assert_eq(report.history[1].paid,40)
	for i in [0,2]:
		assert_eq(report.history[1].layouts[i],before.history[0].layouts[i])
	assert_ne(report.history[1].layouts[1],before.history[0].layouts[1])
	for card: Dictionary in session.result.cards:
		assert_eq(card.price.wallet,40)
		assert_eq(card.price.caught.fine,3)
	assert_eq(STATE.profile.gold,80)


func test_late_failure_preserves_funds_history_and_retry_of_same_closure() -> void:
	var state := STATE.duplicate(true)
	state.profile.merge({"level":10,"reputation":100,"gold":200},true)
	state.hero.guild = 1
	var session := Session.new(INPUT,state)
	_finish(session)
	var before := session.snapshot()
	var last := 9998*1440
	assert_eq(session.manual(0,last,80,2),"SEARCHING")
	for i in 49:
		session.advance()
		if session.result.code != "SEARCHING":
			break
	assert_eq(session.result.code,"INVALID_KEEP")
	assert_eq_deep(session.snapshot(),before)
	assert_eq(session.closed(0,last,"c2"),"SEARCHING")
	for i in 49:
		session.advance()
		if session.result.code != "SEARCHING":
			break
	assert_eq(session.result.code,"RESERVE_REQUIRED")
	assert_eq(session.current().generation,0)
	assert_eq(session.result.failed.attempts.size(),8)
	assert_eq_deep(session.snapshot(),before)
	assert_eq(session.closed(0,1440,"c2"),"SEARCHING")
	_finish(session)
	assert_eq(session.snapshot().wallet,200)
	assert_eq(session.snapshot().used,0)
	assert_eq(session.closed(1,1440,"c2"),"ALREADY_CLOSED")
