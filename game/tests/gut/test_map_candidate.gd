extends GutTest

const C = preload("res://solver/map_candidate.gd")
const REQUEST := {"profile_seed":41,"generation":0,"slot":0,"family":"tavern","k":1,
	"deadline_min":3120,"allow_scout":true}
const STATE := {"minute":960,"fatigue":100,"profile":{"level":30,"gold":0,"reputation":3000},
	"hero":{"guild":5,"kit":{}}}


func test_every_family_uses_the_same_limit_and_both_profile_checks() -> void:
	for family: String in C.Maps.FAMILIES:
		var k: int = C.Maps.FAMILIES[family].get("min",1)
		var result := C.select(REQUEST.merged({"family":family,"k":k},true),STATE)
		print("LL041 slot ",family," K",k," ",result.code," count=",result.attempts.size())
		if family == "market":
			assert_eq(result.code,"RESERVE_REQUIRED")
			assert_eq(result.attempts.size(),8)
			assert_true(result.candidate.is_empty())
			for row: Dictionary in result.attempts:
				assert_eq(row.code,"NO_DOOR")
			continue
		assert_eq(result.code,"SELECTED",family)
		assert_eq(result.attempts.size(),1)
		assert_true(result.reserve.is_empty())
		var chosen: Dictionary = result.candidate
		assert_true(chosen.comparison.reference.threshold.met)
		assert_true(chosen.comparison.player.threshold.met)
		assert_eq(chosen.comparison.player.cost,0)
		assert_eq(chosen.world.map.family,family)
		assert_eq(chosen.world.map.k,k)
		assert_eq(result.attempts[0].signature,chosen.world.map.signature)


func test_versioned_order_is_reproducible_and_independent_of_profile_changes() -> void:
	var state := STATE.duplicate(true)
	var request := REQUEST.duplicate(true)
	var first := C.select(request,state)
	assert_eq(first.quest_seed,"1ad6d74fbb6a0caef1dc315bec6518d113b0a82fc3f40cce20e55c6eb1d94e73")
	assert_eq(first.attempts[0].seed,1522060763)
	assert_eq_deep(first,C.select(request,state))
	assert_eq_deep(state,STATE)
	assert_eq_deep(request,REQUEST)
	for field in ["slot","generation","profile_seed"]:
		var other := request.duplicate()
		other[field] += 1
		assert_ne(C.quest_seed(other),first.quest_seed)
	state.profile.gold = 50
	state.fatigue = 0
	assert_eq(C.select(request,state).attempts[0].signature,first.attempts[0].signature)


func test_bad_input_never_requests_a_reserve() -> void:
	for patch: Dictionary in [{"slot":6},{"slot":-1},{"allow_scout":1},{"profile_seed":"41"},
			{"generation":-1},{"attempt":7},{"deadline_min":-1},{"k":0},{"family":"missing"}]:
		var result := C.select(REQUEST.merged(patch,true),STATE)
		assert_has(["BAD_REQUEST","NO_TEMPLATE"],result.code)
		assert_true(result.attempts.is_empty())
		assert_true(result.reserve.is_empty())
		assert_true(result.candidate.is_empty())
	assert_eq(C.select(REQUEST,{}).code,"BAD_PROFILE")
