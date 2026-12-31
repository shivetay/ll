extends GutTest

const Api = preload("res://core/offline/player_contract.gd")
const Item = Api.Visit.Item
const World = Api.Visit.World
const Access = Api.Visit.Access
const Stages = Access.Trials.Stages


func test_all_families_require_an_intact_original_and_the_right_recipient() -> void:
	var owners := {}
	for family: String in World.Maps.FAMILIES:
		var k: int = World.Maps.FAMILIES[family].get("min",1)
		var row: Array = Api.Board.Catalog.ROWS[k][family][0]
		var card := {"family":family,"signature":row[2],"quest_seed":row[0],"role":"alternative","generation":"0"}
		var theft := Item.for_card(card,41)
		card.price = {"kind":"recovery"}
		var item := Item.for_card(card,41)
		assert_ne(item.id,theft.id)
		owners[item.owner] = true
		var seed_value := World.Maps.seed_for_version(row[0],World.Maps.VERSION,row[5],family,k,row[1])
		var w := World.populate(World.Maps.new().build(family,k,seed_value,row[1]),2)
		for bad: Dictionary in [{"condition":"damaged"},{"owner":"other"}]:
			assert_eq(Item.place(w,item.merged(bad,true)),{})
		w.prize = Item.place(w,item)
		var gate := World.gate_at(w,1680)
		var options := {"scout":true,"wait_min":0,"deadline_min":3840,"uses":0,"lures":0}
		var result := Access.run(w,options,gate,"test")
		assert_eq(result.code,"PLAN_OK",family)
		if result.code != "PLAN_OK":
			continue
		var plan: Dictionary = result.plans.filter(func(p: Dictionary) -> bool:
			return Access.Trials.summary([p],k,true,w.prize).threshold.met)[0]
		var proof := {}
		var run := Api.Visit.Single.execute(w,options,gate,plan,"visit",proof)
		assert_eq(run.code,"SUCCESS",family)
		assert_eq(proof.handover,{"owner":item.owner,"id":item.id,"condition":"intact"})
		var report := {"method":plan.method,"item":proof,"run":run}
		assert_eq(Stages.report(report),100)
		proof.erase("handover")
		assert_eq(Stages.report(report),80)
		for field in ["owner","id","condition"]:
			var changed := plan.duplicate(true)
			for sample: Dictionary in changed.samples:
				if sample.code == "SUCCESS":
					sample.handover[field] = "wrong"
					break
			assert_false(Access.Trials.summary([changed],k,true,w.prize).threshold.met)
		options.window_s = run.steps.back()[2]-1
		run = Api.Visit.Single.execute(w,options,gate,plan,"visit",proof)
		assert_eq(run.code,"TIME_WINDOW")
		assert_false(proof.has("handover"))
	assert_eq(owners.size(),12)


func test_recovery_weights_and_no_early_or_duplicate_return() -> void:
	for method in ["key","force","quiet","distract"]:
		var graph := Stages.for_item(method,{"owner":"Ida"})
		var path := ["TAKE","GIVE_BACK"] if method == "key" else ["TAKE"]
		assert_eq(Stages.score(graph,["TAKE"]),40)
		assert_eq(Stages.score(graph,path),50 if method == "key" else 40)
		assert_eq(Stages.score(graph,path+["HANDOVER","EXIT"]),80)
		assert_eq(Stages.score(graph,path+["EXIT","HANDOVER","HANDOVER"]),100)


func test_all_families_can_appear_on_card_three_without_displacing_easy_or_storm() -> void:
	var seen := {}
	for level in [1,6,11,16,23]:
		var s := {"profile":{"level":level,"gold":0,"reputation":3000,"heat":80},
			"hero":{"guild":5,"kit":{"picks":1}},"billing":{"losses":0}}
		for seed_value in 100:
			s.billing.losses = seed_value%5
			var cards := Api.Board.Offers.compose(s,seed_value,"0",false,-1)
			assert_eq(cards.size(),3)
			assert_eq(cards[0].price.kind,"theft")
			assert_eq(cards[0].role,"storm" if s.billing.losses >= 3 else "easy")
			assert_eq(cards[2].price.kind,"recovery")
			seen[cards[2].family] = true
	assert_eq(seen.size(),12,str(seen))


func test_progress_requires_the_full_target_and_the_handover() -> void:
	var prize := {"id":"x","kind":"cup","owner":"Ida","condition":"intact"}
	var sample := {"taken":true,"taken_id":"x","taken_condition":"intact",
		"taken_tick":15,"extracted_id":"x","code":"SUCCESS","tick":30,"returns":{}}
	assert_eq(Access.Trials.progress("quiet",{"id":"x","kind":"cup"},sample),0)
	assert_eq(Access.Trials.progress("quiet",prize,sample),80)
	assert_false(Access.Trials.valid_progress("quiet",prize,sample))
	sample.handover = Item.handover(prize,"x","intact")
	assert_eq(Access.Trials.progress("quiet",prize,sample),100)
	assert_true(Access.Trials.valid_progress("quiet",prize,sample))
