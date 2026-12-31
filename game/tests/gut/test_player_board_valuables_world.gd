extends GutTest

const Api = preload("res://core/offline/player_contract.gd")
const World = Api.Visit.World
const Item = Api.Visit.Item
const Lots = Item.Lots
const Access = Api.Visit.Access


func test_fourth_slot_covers_twelve_families_and_yields_to_heat() -> void:
	var seen := {}
	for level in [1,3,7,12,17,23,30]:
		var s := {"profile":{"level":level,"gold":0,"reputation":3000,"heat":0},
			"hero":{"guild":5,"kit":{"picks":1}},"billing":{"losses":0}}
		for seed_value in 60:
			var cards := Api.Board.Offers.compose(s,seed_value,"0",false,-1)
			assert_eq(cards.size(),5)
			if cards.size() != 5:
				return
			assert_eq(cards[3].price.kind,"valuables")
			assert_eq(cards[3].item.lot.value,50*cards[3].k)
			seen[cards[3].family] = true
		s.profile.heat = 75
		assert_eq(Api.Board.Offers.compose(s,41,"0",false,-1).size(),3)
	assert_eq(seen.size(),12,str(seen))


func test_minimum_mass_and_capacity_boundaries() -> void:
	for k in range(1,31):
		assert_eq(Lots.automatic(k,5),{})
		var best := Lots.automatic(k,6)
		assert_eq(best.value,k*50)
		assert_eq(best.mass,6)
		assert_false(Lots.fits(Lots.total(k,6),10))
		assert_eq(Lots.total(k,16),{})
		assert_true(Lots.fits(Lots.total(k,12),Lots.room(10,"key")))
		assert_false(Lots.fits(Lots.total(k,12),Lots.room(10,"force")))
		assert_true(Lots.fits(Lots.total(k,12),Lots.room(12,"force")))


func test_full_trials_and_interrupted_extraction_for_every_family() -> void:
	for family: String in World.Maps.FAMILIES:
		var k: int = World.Maps.FAMILIES[family].get("min",1)
		var row: Array = Api.Board.Catalog.ROWS[k][family][0]
		var card := {"family":family,"signature":row[2],"quest_seed":row[0],"role":"challenge",
			"generation":"0","price":{"kind":"valuables"},"k":k,"method":row[3]}
		var item := Item.for_card(card,41,5)
		var seed_value := World.Maps.seed_for_version(row[0],World.Maps.VERSION,row[5],family,k,row[1])
		var w := World.populate(World.Maps.new().build(family,k,seed_value,row[1]),2)
		w.prize = Item.place(w,item)
		var gate := World.gate_at(w,1680)
		var options := {"scout":true,"wait_min":0,"deadline_min":3840,"uses":0,"lures":0}
		var result := Access.run(w,options,gate,"test")
		assert_eq(result.code,"PLAN_OK",family)
		if result.code != "PLAN_OK":
			continue
		var plan: Dictionary = result.plans.filter(func(p: Dictionary) -> bool:
			return Access.Trials.summary([p],k,true,w.prize).threshold.met)[0]
		assert_eq(plan.samples.size(),32)
		var proof := {}
		var run := Api.Visit.Single.execute(w,options,gate,plan,"visit",proof)
		assert_eq(run.code,"SUCCESS",family)
		assert_eq(proof.taken_value,k*55)
		assert_eq(proof.extracted,item.id)
		var changed := plan.duplicate(true)
		for sample: Dictionary in changed.samples:
			if sample.code == "SUCCESS":
				sample.taken_value += 1
				break
		assert_false(Access.Trials.summary([changed],k,true,w.prize).threshold.met)
		options.window_s = run.steps.back()[2]-1
		run = Api.Visit.Single.execute(w,options,gate,plan,"visit",proof)
		assert_eq(run.code,"TIME_WINDOW")
		assert_eq(proof.extracted,"")
		assert_eq(proof.taken,item.id)
		var report := {"method":plan.method,"item":proof,"run":run}
		assert_eq(Api.Settlement.Stages.report(report),70 if plan.method == "key" else 60)


func test_simulation_reserves_key_mass_and_checks_capacity_again_on_execution() -> void:
	var row: Array = Api.Board.Catalog.ROWS[1].tavern[0]
	var seed_value := World.Maps.seed_for_version(row[0],World.Maps.VERSION,row[5],"tavern",1,row[1])
	var w := World.populate(World.Maps.new().build("tavern",1,seed_value,row[1]),2)
	var gate := World.gate_at(w,1680)
	var options := {"scout":true,"wait_min":0,"deadline_min":3840,"uses":1}
	var card := {"family":"tavern","signature":row[2],"quest_seed":row[0],"role":"challenge",
		"generation":"0","price":{"kind":"valuables"},"k":1,"method":"key"}
	w.prize = Item.place(w,Item.for_card(card,41,13))
	var heavy := Access.run(w,options,gate,"test")
	assert_eq(heavy.code,"NO_ELIGIBLE")
	assert_true(heavy.rejected.any(func(row: Dictionary) -> bool: return row.reason == "OVER_CAPACITY"))
	for p: Dictionary in heavy.plans:
		assert_eq(p.hits,0)
		assert_eq(Api.Visit.Single.execute(w,options,gate,p,"visit"),{})
	w.prize = Item.place(w,Item.for_card(card,41,12))
	var normal := Access.run(w,options,gate,"test")
	assert_eq(normal.code,"PLAN_OK")
	for p: Dictionary in normal.plans:
		if p.method == "force":
			assert_eq(p.hits,0)
	w.prize = Item.place(w,Item.for_card(card,41,7))
	assert_eq(Access.run(w,options,gate,"test").code,"NO_ELIGIBLE")
	var raised := options.merged({"capacity":12})
	var light := Access.run(w,raised,gate,"test")
	assert_eq(light.code,"PLAN_OK")
	if light.code != "PLAN_OK":
		return
	var plan: Dictionary = light.plans.front()
	var proof := {}
	assert_eq(Api.Visit.Single.execute(w,raised,gate,plan,"visit",proof).code,"SUCCESS")
	assert_eq(Api.Visit.Single.execute(w,options,gate,plan,"visit",proof),{})
	assert_eq(proof,{})
	for bad in [-1,13,"12",true]:
		assert_eq(Access.run(w,options.merged({"capacity":bad}),gate,"test").code,"BAD_REQUEST")
