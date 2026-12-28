extends GutTest

const Price = preload("res://solver/offer_pricing.gd")


func test_all_fourteen_types_at_k17_use_their_own_rates_and_round_once() -> void:
	var expected := {
		"theft":[465,234,40],"pickpocket":[372,211,36],"valuables":[372,234,40],
		"recovery":[465,257,48],"documents":[512,257,48],"swap":[558,281,48],
		"plant":[419,234,40],"recon":[326,211,32],"information":[419,257,44],
		"event":[512,281,48],"treasure":[465,304,48],"transport":[558,257,40],
		"diplomacy":[512,304,56],"grand_heist":[744,351,60]}
	for kind: String in expected:
		var price := Price.quote(kind,17,17,4)
		assert_eq(price.get("reward",[]),expected[kind],kind)


func test_two_bags_before_bonuses_and_skull_boundaries() -> void:
	for row in [[1,65,42,8,1],[5,165,90,16,1],[6,190,102,18,2],[10,290,150,26,2],
			[11,315,162,28,3],[15,415,210,36,3],[16,440,222,38,4],[20,540,270,46,4],
			[22,590,294,50,4],[23,615,306,52,5],[30,790,390,66,5]]:
		var price := Price.quote("theft",row[0],row[0],5)
		assert_eq(price.get("reward",[]),row.slice(1,4))
		assert_eq(price.get("skulls",0),row[4])


func test_lagging_rank_retains_xp_and_adds_reputation_only_at_the_cap() -> void:
	assert_eq(Price.quote("theft",5,10,1).get("reward",[]),[99,90,20])
	assert_eq(Price.quote("theft",5,10,2).get("reward",[]),[99,45,8])
	assert_eq(Price.quote("theft",5,8,2).get("reward",[]),[165,90,16])
	assert_eq(Price.quote("theft",5,9,2).get("reward",[]),[99,45,8])
	assert_eq(Price.quote("theft",5,6,0).get("reward",[]),[165,90,20])
	assert_eq(Price.quote("theft",5,5,0).get("reward",[]),[165,90,16])
	assert_eq(Price.quote("recovery",5,10,1).get("reward",[]),[99,99,24])
	assert_eq(Price.quote("theft",4,10,1).get("reward",[]),[84,39,7])


func test_modifiers_apply_to_gold_only_without_intermediate_rounding() -> void:
	assert_eq(Price.quote("theft",6,6,3,"urgent").get("reward",[]),[219,102,18])
	assert_eq(Price.quote("theft",6,6,3,"rush").get("reward",[]),[228,102,18])
	assert_eq(Price.quote("theft",5,10,1,"storm").get("reward",[]),[89,90,20])
	assert_eq(Price.quote("theft",1,2,0,"storm").get("reward",[]),[59,42,8])
	assert_eq(Price.quote("recon",1,5,2).get("reward",[]),[27,19,3])
	assert_eq(Price.quote("documents",17,21,4,"urgent").get("reward",[]),[353,129,24])


func test_invalid_or_unavailable_offers_have_no_quote() -> void:
	for args in [["bad",1,1,0],["theft",0,1,0],["theft",31,30,5],["theft",6,6,1],
			["theft",1,0,1],["theft",1,31,1],["theft",1,1,-1],["theft",1,1,6],
			["pickpocket",1,1,0],["documents",5,5,1],["grand_heist",15,15,4]]:
		assert_true(Price.quote(args[0],args[1],args[2],args[3]).is_empty(),str(args))
	for mod in ["urgent+rush","other","urgent","rush"]:
		assert_true(Price.quote("theft",5,5,1,mod).is_empty())
	assert_true(Price.quote("theft",6,6,2,"urgent").is_empty())
	assert_true(Price.quote("theft",6,6,2,"storm").is_empty())


func test_storm_is_limited_to_help_and_urgent_excludes_grand_heist() -> void:
	assert_true(Price.quote("theft",7,11,3,"storm").is_empty())
	assert_true(Price.quote("documents",7,10,3,"storm").is_empty())
	assert_true(Price.quote("grand_heist",16,16,4,"urgent").is_empty())
	assert_eq(Price.quote("theft",7,10,3,"storm").reward,[194,114,20])


func test_event_cannot_be_urgent_even_at_eligible_rank_and_level() -> void:
	assert_true(Price.quote("event",6,6,3,"urgent").is_empty())
	assert_eq(Price.quote("event",6,6,3).reward,[209,122,22])
	assert_eq(Price.quote("theft",6,6,3,"urgent").reward,[219,102,18])
