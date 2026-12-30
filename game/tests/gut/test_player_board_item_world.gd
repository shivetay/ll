extends GutTest

const Api = preload("res://core/offline/player_contract.gd")
const Item = Api.Visit.Item
const Access = Api.Visit.Access
const World = Api.Visit.World


func test_all_families_require_the_exact_instance_in_trials_and_at_exit() -> void:
	var seen := {}
	for family: String in World.Maps.FAMILIES:
		var k: int = World.Maps.FAMILIES[family].get("min",1)
		var row: Array = Api.Board.Catalog.ROWS[k][family][0]
		var card := {"family":family,"signature":row[2],"quest_seed":row[0],"role":"standard","generation":"0"}
		var item := Item.for_card(card,41)
		assert_false(seen.has(item.kind))
		seen[item.kind] = true
		var seed_value := World.Maps.seed_for_version(row[0],World.Maps.VERSION,row[5],family,k,row[1])
		var w := World.populate(World.Maps.new().build(family,k,seed_value,row[1]),2)
		w.prize = Item.place(w,item)
		assert_eq(w.prize.id,item.id)
		assert_eq(w.objects[w.prize.ref].room,w.map.target)
		var gate := World.gate_at(w,1680)
		var options := {"scout":true,"wait_min":0,"deadline_min":3840,"uses":0,"lures":0}
		var result := Access.run(w,options,gate,"test")
		assert_eq(result.code,"PLAN_OK",family)
		if result.code != "PLAN_OK":
			continue
		var plan: Dictionary = result.plans.filter(func(p: Dictionary) -> bool:
			return Access.Trials.summary([p],k,true).threshold.met)[0]
		var proof := {}
		var run := Api.Visit.Single.execute(w,options,gate,plan,"visit",proof)
		assert_eq(run.code,"SUCCESS",family)
		assert_eq(Access.Trials.Stages.report({"method":plan.method,"run":run}),100,family)
		assert_eq(proof.extracted,item.id)
		assert_eq(proof.taken,item.id)
		var missing := plan.duplicate(true)
		for sample: Dictionary in missing.samples:
			sample.erase("extracted_id")
		assert_false(Access.Trials.summary([missing],k,true).threshold.met)
		var other := Item.for_card(card.merged({"generation":"1"},true),41)
		assert_eq(other.kind,item.kind)
		assert_ne(other.id,item.id)
		var swapped := plan.duplicate(true)
		for event: Dictionary in swapped.events:
			if event.kind == "take":
				event.data.prize.id = other.id
		assert_eq(Api.Visit.Single.execute(w,options,gate,swapped,"visit",proof),{})
		assert_true(proof.is_empty())
		assert_false(Access.Trials.summary([swapped],k,true).threshold.met)
		var absent := w.duplicate(true)
		absent.objects.erase(w.prize.ref)
		assert_eq(Api.Visit.Single.execute(absent,options,gate,plan,"visit",proof),{})
		var malformed := plan.duplicate(true)
		for event: Dictionary in malformed.events:
			if event.kind == "take":
				event.data.prize.erase("id")
		assert_false(Access.Trials.summary([malformed],k,true).threshold.met)
	assert_eq(seen.size(),12)


func test_interruption_after_pickup_is_not_delivery() -> void:
	var w := World.populate(World.Maps.new().build("market",1,41),1)
	w.prize = Item.place(w,{"kind":"cup","id":"a".repeat(64)})
	var gate := World.gate_at(w,720)
	var options := {"scout":true,"wait_min":0,"deadline_min":2880}
	var plan: Dictionary = Access.run(w,options,gate,"test").plans[0]
	var proof := {}
	var run := Api.Visit.Single.execute(w,options,gate,plan,"visit",proof)
	assert_eq(run.code,"SUCCESS")
	options.window_s = run.steps.back()[2]-1
	run = Api.Visit.Single.execute(w,options,gate,plan,"visit",proof)
	assert_eq(run.code,"TIME_WINDOW")
	assert_eq(proof.taken,w.prize.id)
	assert_eq(proof.extracted,"")
	assert_eq(run.steps.back()[0],"STOP")


func test_different_cups_cannot_jointly_meet_the_map_threshold() -> void:
	var w := World.populate(World.Maps.new().build("market",1,41),1)
	var plans := []
	for letter: String in ["a","b"]:
		w.prize = Item.place(w,{"kind":"cup","id":letter.repeat(64)})
		var result := Access.run_reference(w)
		assert_true(result.threshold.met)
		var subset: Array = result.plans.slice(0,2) if letter == "a" else result.plans.slice(2)
		assert_false(Access.Trials.summary(subset,1).threshold.met)
		plans.append_array(subset)
	assert_false(Access.Trials.summary(plans,1).threshold.met)


func test_bad_prize_rejected_before_pathfinding() -> void:
	var w := World.populate(World.Maps.new().build("market",1,41),1)
	for value: Variant in [42,null,{},{"id":42}]:
		w.prize = value
		assert_eq(Access.run_reference(w).get("code"),"MISSING_TARGET")


func test_trial_requires_complete_stages_for_every_success() -> void:
	var w := World.populate(World.Maps.new().build("market",1,41),1)
	w.prize = Item.place(w,{"kind":"cup","id":"a".repeat(64)})
	var plan: Dictionary = Access.run_reference(w).plans[0]
	assert_true(plan.hits > 0)
	for sample: Dictionary in plan.samples:
		if sample.code == "SUCCESS":
			assert_eq(sample.get("progress"),100)
			sample.progress = 60
			break
	assert_eq(Access.Trials.summary([plan],1).threshold.eligible,0)


func test_key_stage_needs_the_contract_key_on_time_and_the_same_item() -> void:
	var prize := {"id":"x","kind":"cup"}
	var sample := {"code":"SUCCESS","tick":1300,"taken":true,"taken_tick":100,
		"taken_id":"x","extracted_id":"x","returns":{"a08":1200}}
	assert_eq(Access.Trials.progress("key",prize,sample),100)
	sample.returns = {"a08":1201}
	assert_eq(Access.Trials.progress("key",prize,sample),60)
	sample.returns = {"other":200}
	assert_eq(Access.Trials.progress("key",prize,sample),60)
	sample.returns = {"a08":200}
	sample.extracted_id = "y"
	assert_eq(Access.Trials.progress("key",prize,sample),70)
	sample.taken_id = "y"
	assert_eq(Access.Trials.progress("key",prize,sample),0)
