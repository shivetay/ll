extends GutTest

const F = preload("interaction_fixture.gd")


func test_plant_commits_once_and_survives_next_visit() -> void:
	var v := F.visit()
	var before := v.state.duplicate(true)
	v.begin("A22","tray","letter")
	v.advance_to(29)
	assert_eq(v.state,before)
	var r := v.finish()
	assert_eq(r.code,"OK")
	assert_eq(v.state.items.letter.owner,"tray")
	assert_eq(v.state.bag.mass,3)
	assert_eq(v.state.bag.free,2)
	assert_true(v.state.proofs.has("job/plant"))
	var next := F.Keys.Visit.new(v.state,v.hero,F.Keys.SEED)
	assert_ne(next.play("A22","tray","letter").code,"OK")
	assert_eq(next.state,v.state)


func test_plant_rechecks_recipient_and_stage_without_partial_commit() -> void:
	for change in ["recipient","stage","interrupt","refusal"]:
		var v := F.visit()
		v.begin("A22","tray","letter")
		match change:
			"recipient": v.state.sites.tray.recipient = "other"
			"stage": v.state.stages.tray.kind = "delivery"
			"refusal": v.state.sites.tray.accepts = false
		var before := v.state.duplicate(true)
		var r := v.interrupt(29) if change == "interrupt" else v.finish()
		assert_ne(r.code,"OK")
		assert_eq(v.state,before)


func test_swap_works_in_full_bag_and_checks_personal_replica() -> void:
	for rank in [4,5]:
		var v := F.visit()
		v.hero.cunning = rank
		v.state.stages.stand.item = "contract_copy"
		v.state.items.copy.personal = true
		v.state.bag.free = 0
		var r := v.play("A23","stand","copy")
		assert_eq(r.code == "OK",rank == 5)
		assert_eq(v.state.items.copy.owner,"stand" if rank == 5 else "bag")
		assert_eq(v.state.items.owl.owner,"bag" if rank == 5 else "stand")
		assert_eq(v.state.bag.mass,5 if rank == 5 else 4)
		assert_eq(v.state.bag.free,0)
		assert_eq(v.state.proofs.has("job/swap"),rank == 5)


func test_swap_preserves_both_ids_when_interrupted_stale_or_overweight() -> void:
	for change in ["mass","original","copy","stage","interrupt","ok"]:
		var v := F.visit()
		var start := v.begin("A23","stand","copy")
		assert_eq(start.get("end_s",-1),60)
		match change:
			"mass": v.state.bag.mass = 10
			"original": v.state.items.owl.owner = "other"
			"copy": v.state.items.copy.replica_of = "other"
			"stage": v.state.stages.stand.id = "new/swap"
		var before := v.state.duplicate(true)
		var r := v.interrupt(59) if change == "interrupt" else v.finish()
		if change == "ok":
			assert_eq(r.code,"OK")
			assert_eq(v.state.proofs["job/swap"].original,"owl")
		else:
			assert_ne(r.code,"OK")
			assert_eq(v.state,before)


func test_release_draft_rejects_all_five_cards() -> void:
	for id in ["A22","A23","A24","A25","A26"]:
		var schema := preload("res://sim/input/scenario_schema.gd").new()
		schema.cards = true
		schema.check_draft("west",0,[[id,"tray"]])
		assert_false(schema.errors.is_empty(),id)


func test_contract_item_cannot_be_substituted_and_own_copy_needs_provenance() -> void:
	var v := F.visit()
	assert_eq(v.play("A22","tray","copy").code,"TARGET")
	assert_eq(v.state.items.copy.owner,"bag")
	v = F.visit()
	v.hero.cunning = 6
	v.state.stages.stand.item = "another"
	assert_ne(v.play("A23","stand","copy").code,"OK")
	assert_eq(v.state.items.owl.owner,"stand")
	assert_eq(v.state.items.copy.owner,"bag")
	assert_true(v.state.proofs.is_empty())


func test_same_tick_bear_end_allows_swap_and_preserves_overload() -> void:
	var v := F.visit()
	v.state.supplies = {"bear":1}
	v.state.bag.merge({"mass":11,"free":0},true)
	v.state.bag.capacity = 11
	v.play("A20","bear","")
	v.state.items.owl.mass = 4
	v.wait_until(846)
	assert_eq(v.play("A23","stand","copy").code,"OK")
	assert_eq(v.state.bag.mass,12)
	assert_eq(v.effects.capacity(),11)
	assert_eq(v.state.items.owl.owner,"bag")
