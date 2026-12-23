extends GutTest

const C = preload("res://solver/map_candidate.gd")
const REQUEST := {"profile_seed":41,"generation":0,"slot":0,"family":"tavern","k":1,
	"deadline_min":2400,"allow_scout":false}
const STATE := {"minute":960,"fatigue":0,"profile":{"level":2,"gold":0,"reputation":0},
	"hero":{"guild":0,"kit":{}}}


func test_only_eighth_world_has_valid_proof_and_wins_without_fallback() -> void:
	var last := C.Maps.new().build("tavern",1,19292152,7)
	var w := C.World.populate(last,1)
	var fact := C.World.gate_at(w,960)
	var result := C.select(REQUEST,STATE,fact)
	assert_eq(result.attempts.size(),8)
	for i in 7:
		assert_eq(result.attempts[i].code,"FACT_UNAVAILABLE")
	assert_eq(result.code,"SELECTED")
	assert_eq(result.attempts[7].code,"SELECTED")
	assert_eq_deep(result.candidate.world,w.merged({"facts":[fact]},true))
	assert_eq(result.candidate.comparison.player.finish_min,2400)
	assert_true(result.reserve.is_empty())
	assert_eq_deep(fact,C.World.gate_at(w,960))


func test_eight_distinct_rejections_keep_k_deadline_and_free_guarantee() -> void:
	var result := C.select(REQUEST,STATE)
	assert_eq(result.code,"RESERVE_REQUIRED")
	assert_true(result.candidate.is_empty())
	assert_eq(result.attempts.size(),8)
	var seen := {}
	for i in 8:
		var row: Dictionary = result.attempts[i]
		assert_eq(row.attempt,i)
		assert_eq(row.code,"FACT_UNAVAILABLE")
		assert_eq(row.reference,"THRESHOLD_MET")
		assert_eq(row.player_count,0)
		assert_false(seen.has(row.seed))
		seen[row.seed] = true
		assert_eq(row.signature,C.Maps.new().build("tavern",1,row.seed,i).signature)
	assert_eq(result.reserve.quest_seed,result.quest_seed)
	assert_true(result.reserve.no_purchase)
	assert_eq(result.reserve.data_id.length(),64)
	assert_eq(result.reserve.data_id,result.data_id)
	assert_eq(result.reserve.map_version,C.Maps.VERSION)
	assert_eq(result.reserve.trials_version,C.Profiles.Access.Trials.VERSION)
	for key in ["slot","family","k","deadline_min","allow_scout"]:
		assert_eq(result.reserve[key],REQUEST[key])
	assert_true(C.Maps.new().build("tavern",1,41,8).is_empty())


func test_rank_and_deadline_rejections_never_lower_k_or_extend_time() -> void:
	for patch: Dictionary in [{"family":"guild","k":6},{"deadline_min":2399}]:
		var result := C.select(REQUEST.merged(patch,true),STATE)
		assert_eq(result.code,"RESERVE_REQUIRED")
		assert_eq(result.attempts.size(),8)
		assert_eq(result.reserve.k,patch.get("k",1))
		for row: Dictionary in result.attempts:
			assert_eq(row.code,"RANK_LIMIT" if patch.has("k") else "TIME_WINDOW")


func test_second_candidate_stops_search_and_a_foreign_proof_cannot_follow_the_slot() -> void:
	var seed_value := C.map_seed(C.quest_seed(REQUEST),"tavern",1,1)
	var w := C.World.populate(C.Maps.new().build("tavern",1,seed_value,1),1)
	var proof := C.World.gate_at(w,960)
	var result := C.select(REQUEST,STATE,proof)
	assert_eq(result.attempts.size(),2)
	assert_eq(result.attempts[0].code,"FACT_UNAVAILABLE")
	assert_eq(result.attempts[1].code,"SELECTED")
	assert_eq(result.candidate.world.map.signature,w.map.signature)
	var other := C.select(REQUEST.merged({"slot":1},true),STATE,proof)
	assert_eq(other.code,"RESERVE_REQUIRED")
	assert_true(other.candidate.is_empty())


func test_job_freezes_inputs_and_stops_after_selection() -> void:
	var request := REQUEST.duplicate()
	var state := STATE.duplicate(true)
	var w := C.World.populate(C.Maps.new().build("tavern",1,19292152,7),1)
	var proof := C.World.gate_at(w,960)
	var job := C.new(request,state,proof)
	request.deadline_min = 0
	state.hero.guild = -1
	proof.clear()
	for i in 8:
		job.advance()
		assert_eq(job.result.attempts.size(),i+1)
	job.advance()
	assert_eq(job.result.attempts.size(),8)
	assert_eq(job.result.code,"SELECTED")
	assert_eq_deep(job.result.candidate.world.facts,[C.World.gate_at(w,960)])
