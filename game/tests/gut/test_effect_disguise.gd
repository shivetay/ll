extends GutTest

const F = preload("effect_fixture.gd")


func test_change_at_end_and_interrupt_keeps_previous_role() -> void:
	var v := F.visit()
	v.hero.fatigue = 90
	var q := v.begin("A19","silk","")
	assert_eq(q.get("end_s",-1),60)
	if not q.has("end_s"):
		return
	assert_true(v.advance_to(59).is_empty())
	assert_eq(v.effects.outfit,"")
	assert_eq(v.finish().code,"OK")
	v.begin("A19","coat","")
	v.interrupt(119)
	assert_eq(v.effects.outfit,"silk")
	assert_eq(v.play("A19","coat","").code,"OK")
	assert_eq(v.begin("A15","leon","purse").get("code"),"FULL")


func test_rank_slot_and_expiry_at_completion() -> void:
	for rank in [2,3,5,6]:
		var v := F.visit()
		v.hero.cunning = rank
		assert_eq(v.play("A19","coat","").code == "OK",rank == 6)
	var v := F.visit()
	v.hero.cunning = 3
	v.state.outfits.silk.expires = 602
	assert_eq(v.play("A19","silk","").code,"OK")
	v.wait_until(120)
	assert_eq(v.effects.outfit,"")
	v = F.visit()
	v.state.outfits.silk.expires = 601
	assert_eq(v.play("A19","silk","").code,"EXPIRED")
	assert_eq(v.effects.outfit,"")


func test_local_ban_uses_worn_instance_and_exact_world_minute() -> void:
	for alert in [74,75]:
		var v := F.visit()
		v.state.vigilance = alert
		v.play("A19","silk","")
		assert_eq(v.violate_no_trace(),alert == 75)
		if alert == 74:
			continue
		assert_true(v.state.outfits.has("silk"))
		assert_eq(v.state.bans.hall.silk,4921)
		assert_false(v.state.bans.hall.has("coat"))
		for location in ["hall","yard"]:
			for minute in [4920,4921]:
				v.state.location = location
				v.state.minute = minute
				var next := F.Keys.Visit.new(v.state,v.hero,F.Keys.SEED)
				assert_eq(next.play("A19","silk","").code == "OK",location == "yard" or minute == 4921)
	var optional := F.visit()
	optional.state.no_trace = false
	optional.state.vigilance = 90
	optional.play("A19","silk","")
	assert_false(optional.violate_no_trace())


func test_heat_is_applied_once_and_memory_is_per_actor() -> void:
	for heat in [49,50]:
		var v := F.visit()
		v.hero.heat = heat
		v.state.holders.other = v.state.holders.leon.duplicate(true)
		v.play("A19","silk","")
		var scene := {"id":"ball","role":"noble","original":true,"version":1}
		var first: Dictionary = v.assess_role("leon",scene)
		assert_eq(first.chance,8000 if heat == 49 else 7250)
		var count: int = v.trace.size()
		assert_eq(v.assess_role("leon",scene),first)
		assert_eq(v.trace.size(),count)
		v.assess_role("other",scene)
		assert_eq(v.trace.size(),count+1)
		v.play("A19","coat","")
		v.play("A19","silk","")
		assert_eq(v.assess_role("leon",scene),first)


func test_refusal_is_distinct_from_confirmed_recognition_after_change() -> void:
	var v := F.visit()
	v.play("A19","silk","")
	var scene := {"id":"ball","version":1,"requires_original":true,"prop":true}
	var denied: Dictionary = v.assess_role("leon",scene)
	assert_eq(denied.code,"REFUSED")
	assert_false(denied.has("roll"))
	assert_true(v.effects.memories.is_empty())
	scene.identified = true
	assert_eq(v.assess_role("leon",scene).code,"RECOGNIZED")
	v.play("A19","coat","")
	assert_eq(v.assess_role("leon",{"id":"gate","version":1}).code,"RECOGNIZED")
	assert_eq(v.effects.memories.leon.state,"Alert")
	assert_true(v.state.holders.leon.suspicious)


func test_disguise_is_used_by_pickpocket_and_checked_again_on_change() -> void:
	var v := F.visit()
	v.state.bag.free = 1
	v.state.holders.leon.crowd = true
	v.hero.sneaking = false
	v.play("A19","coat","")
	v.begin("A19","silk","")
	v.state.bans.hall = {"silk":1000}
	assert_eq(v.finish().code,"BANNED")
	assert_eq(v.effects.outfit,"coat")
	v = F.visit()
	v.state.bag.free = 1
	v.state.holders.leon.crowd = true
	v.hero.sneaking = false
	v.play("A19","coat","")
	assert_eq(v.play("A15","leon","purse").chance,7000)


func test_expiry_removes_zone_access_and_exposes_action_at_first_invalid_tick() -> void:
	var v := F.visit()
	v.state.outfits.coat.expires = 602
	v.state.outfits.coat.zones = ["kitchen"]
	v.hero.sneaking = false
	v.state.holders.leon.crowd = true
	v.state.bag.free = 1
	v.play("A19","coat","")
	assert_true(v.effects.admits("kitchen"))
	assert_false(v.effects.admits("vault"))
	v.wait_until(110)
	var result := v.play("A15","leon","purse")
	assert_eq(result.code,"EXPOSED")
	assert_eq(v.tick,120)
	assert_false(v.effects.admits("kitchen"))
	assert_false(result.has("roll"))
