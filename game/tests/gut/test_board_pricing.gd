extends GutTest

const Board = preload("res://solver/map_board.gd")
const REQUEST := {"profile_seed":41,"generation":0,"office_ii":false,"deadline_min":3840}


func _state() -> Dictionary:
	return {"minute":960,"fatigue":100,"profile":{"level":10,"gold":375,"heat":100,
		"reputation":100},"hero":{"guild":1,"kit":{}},"billing":{"losses":5,"accepted_random":2}}


func test_every_card_quotes_the_next_acceptance_from_one_frozen_snapshot() -> void:
	var state := _state()
	var job := Board.new(REQUEST,state)
	state.profile.gold = 0
	state.billing.accepted_random = 3
	while job.result.code == "SEARCHING":
		job.advance()
	assert_eq(job.result.code,"BOARD_READY")
	assert_eq(job.result.cards.size(),3)
	for card: Dictionary in job.result.cards:
		assert_has(card,"price")
		if not card.has("price"):
			continue
		var price: Dictionary = card.price
		assert_eq(price.kind,"theft")
		assert_eq(price.reward,[89 if card.slot == 0 else 99,90,20])
		assert_true(price.protected)
		assert_eq_deep(price.caught,{"fine":28,"loss":4,"heat":10,"risk":15})
		assert_eq(price.abandoned.loss,0 if card.slot == 0 else 3)
		assert_eq(price.minutes,2880)
	var other := _state()
	other.billing.accepted_random = 3
	var before := other.duplicate(true)
	var result := Board.select(REQUEST,other)
	assert_eq_deep(before,other)
	for card: Dictionary in result.cards:
		assert_eq(card.selection.variant,job.result.cards[card.slot].selection.variant)
		if card.has("price"):
			assert_false(card.price.protected)
			assert_eq_deep(card.price.caught,{"fine":56,"loss":8,"heat":20,"risk":30})


func test_older_profile_and_invalid_pricing_inputs() -> void:
	var state := _state()
	state.billing.erase("accepted_random")
	state.profile.gold = 0
	var result := Board.select(REQUEST,state)
	assert_true(result.cards[0].get("price",{}).get("protected",false))
	assert_eq(result.cards[1].price.reward,[99,90,20])
	assert_eq(result.cards[1].price.caught.fine,0)
	for invalid in [-1,true,"0",null]:
		state.billing.accepted_random = invalid
		assert_eq(Board.new(REQUEST,state).result.code,"BAD_PROFILE")
	state.billing.accepted_random = 0
	state.profile.gold = 9223372036854775807
	assert_eq(Board.new(REQUEST,state).result.code,"BAD_PROFILE")


func test_penalty_preview_caps_loss_and_heat_without_changing_nominal_penalties() -> void:
	var state := _state()
	state.hero.guild = 0
	state.billing = {"losses":0,"accepted_random":3}
	state.profile.level = 2
	for row in [[0,100,0,0,0],[2,97,2,3,2],[5,75,4,20,3]]:
		state.profile.reputation = row[0]
		state.profile.heat = row[1]
		var price: Dictionary = Board.select(REQUEST,state).cards[0].price
		assert_eq(price.caught.loss,4)
		assert_eq(price.caught.heat,20)
		assert_eq(price.abandoned.loss,3)
		assert_eq_deep(price.get("limited",{}),{"loss":row[2],"heat":row[3],"abandon":row[4]})
