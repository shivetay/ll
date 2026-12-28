extends GutTest

const Board = preload("res://solver/map_board.gd")
const REQUEST := {"profile_seed":41,"generation":0,"office_ii":false,"deadline_min":3840}


func _state(level := 2, guild := 0, heat := 0, losses := 0) -> Dictionary:
	return {"minute":960,"fatigue":100,"profile":{"level":level,"gold":0,"heat":heat,
		"reputation":Board.Profiles.Player.GUILD[guild]},"hero":{"guild":guild,"kit":{}},
		"billing":{"losses":losses}}


func test_level_and_family_draws_are_stable_compatible_and_distinct() -> void:
	var seen := {}
	for generation in 16:
		var request := REQUEST.merged({"generation":generation},true)
		var slots := Board.new(request,_state()).slots
		assert_eq_deep(slots,Board.new(request,_state()).slots)
		assert_eq(slots.size(),4)
		if slots.size() != 4:
			return
		assert_eq(slots[0].k,1)
		assert_eq(slots[1].k,2)
		assert_eq(slots[2].k,2)
		assert_has([4,5],slots[3].k)
		seen[slots[3].k] = true
		var families := {}
		for item: Dictionary in slots:
			assert_false(families.has(item.family))
			families[item.family] = true
	assert_eq(seen.size(),2)


func test_heat_caps_both_bonuses_and_preserves_first_three_slots() -> void:
	var office := REQUEST.merged({"office_ii":true},true)
	var full := Board.new(office,_state(20,4,74)).slots
	assert_eq(full.size(),6)
	assert_eq(full[4].role,"guild_bonus")
	assert_eq(full[5].role,"office_bonus")
	for i in [4,5]:
		assert_between(full[i].k,20,22)
	assert_eq_deep(Board.new(office,_state(20,4,75)).slots,full.slice(0,3))
	assert_eq_deep(Board.new(REQUEST,_state(20,4)).slots,full.slice(0,5))
	assert_eq(Board.new(office,_state(2)).slots[4].role,"office_bonus")


func test_all_levels_and_retained_ranks_fit_catalog_and_guarantees() -> void:
	var request := REQUEST.merged({"office_ii":true},true)
	for guild in 6:
		for level in range(1,31):
			var state := _state(level,guild)
			state.profile.reputation = Board.Profiles.Player.GUILD[guild]*85/100
			var cap: int = Board.Profiles.Player.OFFER[guild]
			var slots := Board.new(request,state).slots
			assert_eq(slots.size(),6 if guild >= 4 else 5)
			assert_eq(slots[1].k,mini(level,cap))
			assert_eq(slots[1].guaranteed,level > cap)
			var families := {}
			for item: Dictionary in slots:
				var spec: Dictionary = Board.Maps.FAMILIES[item.family]
				assert_between(item.k,spec.get("min",1),mini(spec.limit,cap))
				assert_false(families.has(item.family))
				families[item.family] = true


func test_help_is_capped_and_only_replaces_first_role() -> void:
	for losses in [0,2,3,4,5,11]:
		var slots := Board.new(REQUEST,_state(9,2,0,losses)).slots
		assert_eq(slots[0].k,6 if losses >= 3 else 7)
		assert_eq(slots[0].storm,mini(5,losses) if losses >= 3 else 0)
		assert_eq(slots[0].training_kit,losses >= 4)
		assert_eq(slots[0].borys,losses >= 5)
		for i in range(1,4):
			assert_eq(slots[i].storm,0)
			assert_false(slots[i].training_kit)
			assert_false(slots[i].borys)


func test_invalid_input_never_starts_search() -> void:
	for patch: Dictionary in [{"office_ii":1},{"profile_seed":-1},{"generation":-1},{"slot":1},{"deadline_min":"1"}]:
		assert_eq(Board.new(REQUEST.merged(patch,true),_state()).result.code,"BAD_REQUEST")
	for state: Dictionary in [_state(2,0,101),_state(2,0,0,-1),{},_state().merged({"billing":null},true)]:
		assert_eq(Board.new(REQUEST,state).result.code,"BAD_PROFILE")


func test_inspecting_slots_cannot_change_pending_verification() -> void:
	var job := Board.new(REQUEST,_state())
	var shown := job.slots
	shown[0].request.k = 30
	shown.clear()
	assert_eq(job.slots.size(),4)
	if not job.slots.is_empty():
		assert_eq(job.slots[0].request.k,1)
