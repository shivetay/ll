extends GutTest

const Generator = preload("res://solver/trial_reports.gd")
const World = Generator.World
const Report = Generator.Report
const Board = preload("res://debug_board/panel.gd")


func test_all_routes_have_complete_public_steps_and_blocked_routes_have_none() -> void:
	var board := Board.new()
	var counts := {}
	var blocked := 0
	var families := {}
	for pack: Dictionary in board.packs:
		for card: Dictionary in pack.cards:
			for row: Dictionary in card.reports:
				for method: String in row:
					var item: Dictionary = row[method]
					if item.has("blocked"):
						assert_false(item.has("run"))
						blocked += 1
						continue
					var run: Dictionary = item.run
					assert_eq(run.id,item.id)
					assert_eq(run.code,"SUCCESS")
					assert_eq(run.spent,method in ["force","distract"])
					assert_eq(run.size(),4)
					assert_eq_deep(run.steps.map(func(s: Array): return s[0]),Report.Plan.sequence(method))
					assert_true(Report.Playback.valid(run,item.id,method,Report.REASONS))
					counts[method] = counts.get(method,0)+1
					families[card.family] = true
	assert_eq(counts,{"key":29,"force":29,"quiet":8,"distract":8})
	assert_eq(blocked,4)
	assert_eq(families.size(),12)


func test_independent_execution_repeats_and_records_partial_outcome() -> void:
	for family in ["tavern","market"]:
		var world := World.populate(World.Maps.new().build(family,1,41),2)
		var gate := World.gate_at(world,1680)
		var options := {"scout":true,"wait_min":0,"deadline_min":3840,"uses":1,"lures":1}
		var forecast := Generator.Access.run(world,options,gate,"debug")
		var method := "key" if family == "tavern" else "distract"
		var plans: Array = forecast.plans.filter(func(p: Dictionary): return p.method == method)
		assert_false(plans.is_empty())
		if plans.is_empty():
			continue
		var plan: Dictionary = plans.front()
		var before := plan.duplicate(true)
		var id := "test/"+method
		var run := Generator.execute(world,options,gate,plan,id)
		assert_eq(run.code,"SUCCESS")
		assert_eq_deep(run,Generator.execute(world,options,gate,plan,id))
		assert_eq_deep(plan,before)
		# Przerywamy w czasie zwrotu klucza lub po wydaniu wabika.
		var action: Array = run.steps[4 if method == "key" else 1]
		options.window_s = action[2]
		var failure := Generator.execute(world,options,gate,plan,id)
		assert_eq(failure.code,"TIME_WINDOW")
		assert_eq(failure.steps.back()[0],"STOP")
		assert_eq(failure.steps[-2][0],"TAKE" if method == "key" else "ENTER")
		assert_eq(failure.spent,method == "distract")
		assert_true(Report.Playback.valid(failure,id,method,Report.REASONS,options.window_s))
		plan.samples[0].seed = ("single-1/"+id+"/1680").sha256_text()
		assert_eq(Generator.execute(world,options,gate,plan,id),{})


func test_rechecksummed_swaps_and_impossible_steps_fail_closed() -> void:
	for change in ["swap","private","clock","label","exit","spent","missing","blocked","foreign"]:
		var board := Board.new()
		var pack: Dictionary = board.packs[0]
		var rows: Array = pack.cards[0].reports
		var run: Dictionary = rows[0].key.run
		match change:
			"swap": rows[0].key.run = rows[2].key.run
			"private": run.path = []
			"clock": run.steps[2][1] = 0
			"label": run.steps[1][0] = "TAKE"
			"exit": run.steps.pop_back()
			"spent": run.spent = true
			"missing": rows[0].key.erase("run")
			"blocked": rows[1].key.run = run
			"foreign": rows[0].key.run = board.packs[1].cards[0].reports[0].key.run
		pack.checksum = Board.checksum(0,pack)
		assert_false(board.available(),change)
