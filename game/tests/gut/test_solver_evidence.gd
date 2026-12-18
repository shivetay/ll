extends GutTest

const Search = preload("res://solver/search.gd")
const Evidence = Search.Evidence
const Level = Search.Level


func test_castle_and_courtyard_certificates_replay_with_real_packed_gear() -> void:
	for yard in [false, true]:
		var data := Level.template()
		if yard:
			data.location.courtyard = 1
		var report := Search.solve(data)
		assert_eq(report.code, "SOLVED", str(yard))
		var seen := {}
		for item: Dictionary in report.plans:
			assert_false(seen.has(item.method))
			seen[item.method] = true
			assert_eq(item.samples.size(), 32)
			var seeds := {}
			var hits := 0
			for sample: Dictionary in item.samples:
				seeds[sample.seed] = true
				hits += int(sample.code == "SUCCESS")
				assert_eq(sample.digest.length(), 64)
			assert_eq(seeds.size(), 32)
			assert_gte(hits, 23)
			assert_eq(item.hits, hits)
			var world := data.duplicate(true)
			var book := Level.Recon.initial(world.world.minute, world.contract.deadline_min)
			if not item.route.is_empty():
				world.profile.gold -= item.gold
				Level.Recon.scout(world, book, Level.config(world), item.route)
			world.plan.merge(item.plan, true)
			world.seed = item.samples[0].seed
			var replay := Evidence.Heist.execute(world, -1, book.notes)
			assert_eq(replay.digest, item.samples[0].digest)
		var digest := JSON.stringify(report.plans).sha256_text()
		var expected := "306307df745bd07dbcd825b03124111692cbcd942d1aaee781ee0fe49bb4e2c8" if yard \
			else "122d7509b86c36112f3b125a42ed52da0a4b90886c00e06fe9a4a21002493f49"
		assert_eq(digest, expected)
		print("LL29 ", Engine.get_architecture_name(), " ", "yard" if yard else "castle", " ", seen.keys(), " ", digest)


func test_method_excludes_wait_and_clock_and_k_counts_each_separately() -> void:
	var plan: Dictionary = Level.template().plan
	var method := Evidence.method(plan)
	plan.start_min += 90
	plan.steps.push_front(["wait",10])
	assert_eq(Evidence.method(plan), method)
	var k := Evidence.threshold([], 10)
	assert_eq([k.minimum, k.target, k.maximum], [63,70,77])
	var plans := [{"hits": 12, "margin_s": 600}, {"hits": 11, "margin_s": 600}]
	assert_false(Evidence.threshold(plans, 30).met)
	plans[0].hits = 23
	assert_true(Evidence.threshold(plans, 30).met)
	assert_eq(Evidence.threshold(plans, 1).methods, 4)
	plans[0].margin_s = 239
	assert_eq(Evidence.threshold(plans, 10).eligible, 0)
	plans[0].margin_s = 240
	assert_eq(Evidence.threshold(plans, 10).eligible, 1)


func test_rope_attempt_has_one_packed_bypass_after_failure() -> void:
	var data := Level.template()
	var context: Dictionary = Search.Prep.options(data)[0]
	var node := {"entry": "south", "steps": data.plan.steps.duplicate(true)}
	node.steps[0] = ["A09", "rope"]
	var item := Evidence.pack(context, node)
	assert_eq(item.plan.bag.rope, 1)
	assert_eq(item.plan.get("backup", {}).get("rules", []), [
		{"id": 1, "step": 0, "when": "CARD_FAILED", "action": ["A12", "bypass"]}])


func test_golden_acceptance_boundary_for_one_method() -> void:
	assert_eq(Evidence.COUNT, 32)
	for hits: int in [22, 23]:
		var threshold := Evidence.threshold([{"hits": hits, "margin_s": 600}], 30)
		assert_eq(threshold.met, hits == 23)
