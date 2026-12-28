extends GutTest

const Board = preload("res://solver/map_board.gd")
const REQUEST := {"profile_seed":41,"generation":0,"office_ii":true,"deadline_min":3120}
const STATE := {"minute":960,"fatigue":100,"profile":{"level":10,"gold":0,"heat":100,"reputation":100},
	"hero":{"guild":1,"kit":{}},"billing":{"losses":5}}


func test_five_losses_and_empty_wallet_keep_two_guaranteed_k5_contracts() -> void:
	var result := Board.select(REQUEST,STATE)
	assert_eq(result.code,"BOARD_READY")
	assert_eq(result.cards.size(),3)
	assert_true(result.reserve.is_empty())
	var first: Dictionary = result.cards[0]
	var second: Dictionary = result.cards[1]
	assert_eq(first.role,"storm")
	assert_eq(first.storm,5)
	assert_true(first.training_kit)
	assert_true(first.borys)
	assert_false(first.hint.is_empty())
	assert_eq(second.role,"rank_cap")
	assert_ne(first.family,second.family)
	for card: Dictionary in result.cards:
		assert_eq(card.k,5)
		assert_false(card.urgent)
		var proof: Dictionary = card.selection.candidate.comparison
		assert_true(proof.available)
		assert_true(proof.reference.threshold.met)
		assert_gte(proof.player.eligible,1)
		assert_eq(proof.player.cost,0)
		assert_eq(proof.player.finish_min,3120)
		assert_true(card.selection.attempts.size() <= 8)
		if card.slot > 0:
			assert_true(card.hint.is_empty())
			for plan: Dictionary in proof.player.plans:
				assert_eq(plan.hp_after,0)
	assert_eq_deep(result,Board.select(REQUEST,STATE))


func test_failed_position_cannot_publish_a_partial_board_or_take_ninth_attempt() -> void:
	var job := Board.new(REQUEST.merged({"deadline_min":3119},true),STATE)
	for i in 8:
		assert_eq(job.result.code,"SEARCHING")
		job.advance()
		assert_eq(job.attempts,i+1)
		assert_true(job.result.cards.is_empty())
	assert_eq(job.result.code,"RESERVE_REQUIRED")
	assert_eq(job.result.reserve.slot,0)
	assert_eq(job.result.reserve.k,5)
	assert_eq(job.result.reserve.storm,5)
	assert_true(job.result.reserve.no_purchase)
	job.advance()
	assert_eq(job.attempts,8)


func test_job_uses_a_frozen_profile_and_only_publishes_all_six_together() -> void:
	var state := STATE.duplicate(true)
	state.profile.merge({"level":30,"reputation":3000,"heat":74},true)
	state.hero.guild = 5
	state.billing.losses = 0
	var request := REQUEST.duplicate()
	var job := Board.new(request,state)
	request.generation += 1
	state.profile.heat = 100
	state.hero.guild = 0
	for i in 6:
		assert_true(job.result.cards.is_empty())
		job.advance()
	assert_eq(job.result.code,"BOARD_READY")
	assert_eq(job.result.cards.size(),6)
	assert_eq(job.result.cards[0].k,28)
	for card: Dictionary in job.result.cards:
		assert_eq(card.selection.generation,0)
		assert_eq(card.selection.candidate.world.map.family,card.family)
		assert_eq(card.selection.candidate.world.map.k,card.k)


func test_training_kit_is_loaned_for_first_visit_only_without_modifying_owned_tool() -> void:
	var state := STATE.duplicate(true)
	state.billing.losses = 4
	state.hero.kit.picks = 1
	state.goods = Board.Profiles.Economy.stock(state)
	state.goods.selected = "1"
	state.goods.tools["1"].hp = 15
	var before := state.duplicate(true)
	var result := Board.select(REQUEST,state)
	assert_eq_deep(state,before)
	assert_eq(result.code,"BOARD_READY")
	for card: Dictionary in result.cards:
		var plan: Dictionary = card.selection.candidate.comparison.player.plans[0]
		assert_eq(plan.hp_after,100 if card.slot == 0 else 15)
		assert_eq(card.training_kit,card.slot == 0)
		assert_true(card.hint.is_empty())


func test_last_day_market_failure_discards_already_verified_cards() -> void:
	var state := STATE.duplicate(true)
	state.minute = 9998*1440
	var request := REQUEST.merged({"deadline_min":state.minute+2880},true)
	var job := Board.new(request,state)
	assert_ne(job.slots[0].family,"market")
	while job.result.code == "SEARCHING":
		job.advance()
	assert_eq(job.result.code,"RESERVE_REQUIRED")
	assert_eq(job.result.reserve.family,"market")
	assert_gt(job.result.reserve.slot,0)
	assert_eq(job.result.failed.attempts.size(),8)
	assert_true(job.result.cards.is_empty())
