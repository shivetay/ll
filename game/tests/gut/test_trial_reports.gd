extends GutTest

const Board = preload("res://debug_board/panel.gd")
const Report = Board.Report
const Plan = Report.Plan
const Generator = preload("res://solver/trial_reports.gd")


func test_all_pairs_including_sixth_and_no_route_are_bound_to_scout_and_card() -> void:
	var board := Board.new()
	var pairs := 0
	var runs := 0
	var blocked := 0
	for pack: Dictionary in board.packs:
		for card: Dictionary in pack.cards:
			var plan := Plan.new(card)
			plan.choose_entry(card.recon.entries[0])
			plan.choose_method(Plan.methods(card)[0])
			assert_eq(Report.lookup(plan,card,1),{})
			plan.sync(1)
			for i in card.reports.size():
				plan.choose_entry(Plan.entrances(plan.visible())[i])
				for method in Plan.methods(card):
					if plan.equipped != (method in ["force","distract"]):
						plan.toggle_gear()
					plan.choose_method(method)
					assert_eq(plan.method,method)
					var r := Report.lookup(plan,card,1)
					assert_eq_deep(r,card.reports[i][method])
					assert_eq(Report.lookup(plan,card,2),{})
					var other: Dictionary = pack.cards[1] if card == pack.cards[0] else pack.cards[0]
					assert_eq(Report.lookup(plan,other,1),{})
					pairs += 1
					if r.has("blocked"):
						assert_eq(r.blocked,"NO_PLAN")
						assert_eq(r.size(),2)
						blocked += 1
					else:
						assert_eq(r.size(),9)
						var raw := {"hits":r.hits,"margin_s":r.margin}
						assert_eq(r.passed,Generator.Evidence.threshold([raw],card.k).eligible == 1)
						runs += Generator.Evidence.COUNT
					r.clear()
					assert_false(Report.lookup(plan,card,1).is_empty())
				plan.toggle_gear()
				assert_eq(Report.lookup(plan,card,1),{})
			plan.sync(2)
			assert_eq(Report.lookup(plan,card,2),{})
	assert_eq([pairs,blocked,runs],[78,4,2368])


func test_summary_uses_success_times_and_both_thresholds() -> void:
	for hits in [0,22,23,32]:
		for margin in [299,300]:
			var p := {"hits":hits,"margin_s":margin if hits else -1,"samples":[],
				"failures":{"KEY_LATE":32-hits} if hits < 32 else {}}
			for i in 32:
				p.samples.append({"code":"SUCCESS" if i < hits else "KEY_LATE","tick":100+i,
					"seed":str(i),"margin_s":margin})
			var r := Generator.summarize(p,5)
			assert_true(Report._valid_result(r.merged({"id":"test","run":{}}),5))
			assert_eq(r.passed,hits >= 23 and margin >= 300)
			assert_eq(r.fast,100 if hits else 0)
			assert_eq(r.slow,99+hits if hits else 0)
			p.samples.pop_back()
			assert_eq(Generator.summarize(p,5),{})


func test_missing_corrupt_or_private_data_disables_board_even_after_rechecksum() -> void:
	for key in ["path","hits","failures","passed","required","fast","missing"]:
		var board := Board.new()
		var pack: Dictionary = board.packs[0]
		var row: Dictionary = pack.cards[0].reports[0]
		if key == "missing":
			row.erase("key")
		else:
			row.key[key] = {"path":[],"hits":33,"failures":{"UNKNOWN":1},"passed":false,
				"required":1,"fast":-1}[key]
		pack.checksum = Board.checksum(0,pack)
		assert_false(board.available(),key)


func test_swapped_reports_rejected_even_with_new_pack_checksum() -> void:
	for change in ["entry","method","source","blocked","coordinates"]:
		var board := Board.new()
		var pack: Dictionary = board.packs[0]
		var card: Dictionary = pack.cards[0]
		var rows: Array = card.reports
		match change:
			"entry": rows.insert(1,rows.pop_front())
			"method":
				var key: Dictionary = rows[0].key
				rows[0].key = rows[0].force
				rows[0].force = key
			"source": rows[0] = board.packs[1].cards[0].reports[0]
			"blocked": rows[1] = pack.cards[1].reports[1]
			"coordinates": card.recon.entries.reverse()
		pack.checksum = Board.checksum(0,pack)
		assert_false(board.available(),change)
		var plan := Plan.new(card)
		plan.sync(1)
		plan.choose_entry(card.recon.entries[0])
		plan.choose_method("key")
		assert_eq(Report.lookup(plan,card,1),{},change)


func test_summary_ignores_stale_totals_and_rejects_repeated_or_missing_seeds() -> void:
	var plan := {"hits":32,"margin_s":800,"failures":{},"samples":[]}
	for i in 32:
		plan.samples.append({"code":"SUCCESS" if i == 0 else "KEY_LATE",
			"seed":str(i),"tick":100+i,"margin_s":20-i})
	var r := Generator.summarize(plan,1)
	assert_eq_deep(r,{"hits":1,"margin":20,"fast":100,"slow":100,"failures":{"KEY_LATE":31},
		"required":300,"passed":false})
	plan.samples[1].seed = plan.samples[0].seed
	assert_eq(Generator.summarize(plan,1),{})
	plan.samples[1].seed = ""
	assert_eq(Generator.summarize(plan,1),{})
	plan.samples[1].erase("seed")
	assert_eq(Generator.summarize(plan,1),{})
