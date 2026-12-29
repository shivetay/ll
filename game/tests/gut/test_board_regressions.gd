extends GutTest

const Board = preload("res://solver/map_board.gd")
const Study = preload("res://meta/study.gd")
const Economy = Board.Profiles.Economy
const REQUEST := {"profile_seed":41,"generation":0,"office_ii":true,"deadline_min":3840}
const STATE := {"minute":960,"fatigue":0,"profile":{"level":20,"gold":0,"heat":0,"reputation":1500},
	"hero":{"guild":4,"kit":{}}}


func test_active_master_training_keeps_its_research_for_all_pending_slots() -> void:
	var state := STATE.duplicate(true)
	state.study = Study.stock(state)
	state.study.merge({"level":4,"books":{"2":0,"6":0},"notes":[2,6],"research":[2,6]},true)
	state.goods = Economy.stock(state)
	state.goods.sessions = 1
	state.goods.session = {"id":"lesson","card":"A08","ms":900000,"start_level":20,
		"reserved":false,"masters":true,"xp":0}
	assert_true(Study.valid(state))
	assert_true(Economy.valid(state))
	var job := Board.new(REQUEST,state)
	assert_eq(Board.Candidate.select(job.slots[0].request,state).code,"SELECTED")
	state.study.research.clear()
	assert_eq(Board.new(REQUEST,state).result.code,"BAD_PROFILE")
	while job.result.code == "SEARCHING":
		job.advance()
	assert_eq(job.result.code,"BOARD_READY")
	assert_eq(job.result.cards.size(),6)


func test_early_candidate_rejection_reports_the_actual_position() -> void:
	var job := Board.new(REQUEST,STATE)
	job.advance()
	assert_eq(job.position(),2)
	job._current = Board.Candidate.new(job.slots[1].request,{})
	job.advance()
	assert_eq(job.result.code,"BAD_PROFILE")
	assert_eq(job.result.failed.get("slot",-1),1)
	assert_eq(job.attempts,1)
	assert_true(job.result.cards.is_empty())


func test_high_rank_alternative_depends_on_actual_player_methods() -> void:
	var state := STATE.duplicate(true)
	for equipped in [false,true]:
		if equipped:
			state.hero.kit.picks = 1
			state.goods = Economy.stock(state)
			state.goods.selected = "1"
		var cards: Array = Board.select(REQUEST,state).cards
		assert_eq(cards[1].get("method",""),"key")
		assert_ne(cards[1].family,cards[2].family)
		assert_eq(cards[2].get("alternative",""),"method" if equipped else "location")
		assert_eq(cards[2].get("method",""),"force" if equipped else "key")
		for card: Dictionary in cards:
			var verified := false
			for plan: Dictionary in card.selection.candidate.comparison.player.plans:
				if plan.method == card.get("method") and Board.Profiles.Access.Trials.summary([plan],card.k,true).threshold.met:
					verified = true
			assert_true(verified,card.family)


## Przypadki graniczne mają pełny zestaw wyników dla konkretnej metody.
func _score(plan: Dictionary, hits: int, margin: int) -> void:
	plan.hits = hits
	plan.margin_s = margin
	for i in plan.samples.size():
		plan.samples[i].code = "SUCCESS" if i < hits else "TIME_WINDOW"
		plan.samples[i].margin_s = margin if i < hits else 0


func test_failed_or_late_method_cannot_be_promoted_as_an_alternative() -> void:
	const Access = Board.Profiles.Access
	const World = Board.Profiles.World
	var w := World.populate(World.Maps.new().build("tavern",1,41),1)
	var plans: Array = Access.run(w,{"scout":true,"uses":1},World.gate_at(w,720),"p").plans
	var key: Dictionary = plans[0]
	var force: Dictionary = plans[1]
	_score(key,23,300)
	_score(force,22,300)
	assert_eq(Board._method([key,force],1,"key"),"key")
	assert_eq(Board._method([force],1,"key"),"")
	_score(force,23,299)
	assert_eq(Board._method([force,key],1,"key"),"key")
	_score(force,23,300)
	assert_eq(Board._method([key,force],1,"key"),"force")
	var missing := force.duplicate()
	missing.erase("samples")
	assert_eq(Board._method([missing],1,"key"),"")
