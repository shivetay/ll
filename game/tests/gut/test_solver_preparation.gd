extends GutTest

const Search = preload("res://solver/search.gd")
const Level = Search.Level


func test_disconnected_hall_and_return_deadline_are_provable() -> void:
	var doc := preload("res://addons/ll_levels/document.gd").new()
	doc.paint([4,1], "wall")
	assert_eq(Search.solve(doc.data).code, "NO_PLAN")
	var data := Level.template()
	data.contract.deadline_min = data.world.minute + 1439
	assert_eq(Search.solve(data).code, "NO_PLAN")


func test_delay_source_price_and_free_rest_use_separate_clocks() -> void:
	var data := Level.template()
	data.profile.fatigue = 100
	data.design.sites[2].cost = 7
	data.design.event.start = 1200
	data.design.event.end = 1245
	var contexts := Search.Prep.options(data)
	var delayed := false
	var rested := false
	for option: Dictionary in contexts:
		if option.rest == "rest" and option.route.is_empty():
			rested = true
			assert_eq(option.data.profile.fatigue, 0)
			assert_eq(option.gold, 0)
			assert_eq(option.minutes, 720)
		if option.rest == "" and option.gold == 7 and Level.Recon.status({"notes": option.reports}, "wire", option.start) == "PROOF":
			delayed = true
			assert_eq(option.route[0].start, 195)
			assert_eq(option.data.profile.gold, 113)
			assert_eq(option.minutes, 720)
	assert_true(delayed)
	assert_true(rested)
	data.profile.gold = 6
	assert_false(Search.Prep.options(data).any(func(c: Dictionary) -> bool: return c.gold > 0))


func test_wire_proof_and_ledger_must_cover_the_whole_card() -> void:
	var data := Level.template()
	data.knowledge.facts[0].expires_min = data.world.minute + 1
	var view := Level.Castle.project(data)
	var at: int = data.world.minute * 60
	assert_eq(Search.Prep.proof_id(view, "ledger", at, at + 60), "f1")
	assert_eq(Search.Prep.proof_id(view, "ledger", at, at + 61), "")
	assert_eq(Search.Prep.proof_id(view, "wire", at, at + 1), "")


func test_unaffordable_optional_scout_does_not_block_free_western_plan() -> void:
	var data := Level.template()
	data.profile.gold = 0
	data.design.sites[2].cost = 9
	assert_false(Level.validate(data).is_empty())
	var result := Search.solve(data, 480, 1, 1)
	assert_eq(result.code, "SOLVED")
	if result.plans.size() == 1:
		assert_eq(result.plans[0].gold, 0)
		assert_eq(result.plans[0].plan.entry, "west")


func test_all_hidden_entries_are_missing_knowledge_but_one_blocked_entry_can_be_skipped() -> void:
	var data := Level.template()
	data.knowledge.visible_rows[1] = "?......"
	data.knowledge.visible_rows[2] = "#?##?##"
	assert_eq(Search.solve(data).code, "INSUFFICIENT_KNOWLEDGE")
	data = Level.template()
	data.location.blocked.append("south")
	assert_eq(Search.solve(data, 480, 1, 1).code, "SOLVED")


func test_late_ledger_pickup_cannot_use_expired_proof() -> void:
	var data := Level.template()
	data.knowledge.facts[0].expires_min = data.world.minute + 1
	var context: Dictionary = Search.Prep.options(data)[0]
	var timeline := [{"action": "A13", "start_s": 30, "end_s": 60}]
	assert_true(Search.Evidence.covered(context, timeline))
	timeline[0].end_s = 61
	assert_false(Search.Evidence.covered(context, timeline))
