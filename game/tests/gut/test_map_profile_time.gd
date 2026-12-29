extends GutTest

const Profiles = preload("res://sim/maps/map_profiles.gd")
const World = preload("res://sim/maps/world.gd")


func _state() -> Dictionary:
	return {"profile":{"level":2,"gold":0,"reputation":0},"hero":{"guild":0,"kit":{}},"minute":960,"fatigue":0}


func test_deadline_is_inclusive_and_existing_fact_saves_scout_time() -> void:
	var w := World.populate(World.Maps.new().build("tavern",1,41),1)
	var s := _state()
	assert_eq(Profiles.compare(w,s,3119).player.code,"TIME_WINDOW")
	assert_true(Profiles.compare(w,s,3120).available)
	var fact: Dictionary = World.scout(w)[0]
	var result := Profiles.compare(w,s,2400,fact,false)
	assert_true(result.available)
	assert_eq(result.player.scout_min,0)
	assert_eq(result.player.start_min,960)
	assert_eq(Profiles.compare(w,s,2399,fact,false).player.code,"TIME_WINDOW")
	assert_eq(Profiles.compare(w,s,3120,{},false).player.code,"FACT_UNAVAILABLE")


func test_foreign_future_and_corrupt_evidence_never_grants_free_entry() -> void:
	var w := World.populate(World.Maps.new().build("tavern",1,41),1)
	var s := _state()
	var fact := World.gate_at(w,960)
	for patch: Dictionary in [{"owner":"foreign"},{"until":2401},{"value":Vector2i(99,99)},
			{"source":"rumour"},{"invalidated_by":"schedule"},{"from":961,"until":2401}]:
		var broken := fact.merged(patch,true)
		assert_false(Profiles.compare(w,s,2400,broken,false).available)
		assert_eq(Profiles.compare(w,s,3120,broken).player.scout_min,720)


func test_old_fact_must_cover_margin_and_can_be_replaced_after_dawn() -> void:
	var w := World.populate(World.Maps.new().build("tavern",1,41),2)
	var s := _state()
	s.minute = 2157
	var old := World.gate_at(w,720)
	var result := Profiles.compare(w,s,4317,old,false)
	assert_false(result.available)
	assert_eq(result.player.eligible,0)
	assert_eq(result.player.rejected[0].reason,"MARGIN")
	assert_eq(Profiles.compare(w,s,4317,old).player.scout_min,720)
	s.minute = 2160
	assert_eq(Profiles.compare(w,s,4320,old,false).player.code,"FACT_UNAVAILABLE")
	assert_true(Profiles.compare(w,s,4320,old).available)
	s.minute = 1440
	assert_true(Profiles.compare(w,s,2880,old,false).available)
	s.minute = 1439
	assert_eq(Profiles.compare(w,s,4320,old).player.code,"BAD_PROFILE")
