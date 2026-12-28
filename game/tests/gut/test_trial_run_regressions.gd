extends GutTest

const Generator = preload("res://solver/trial_reports.gd")
const World = Generator.World
const Board = preload("res://debug_board/panel.gd")


func test_consumption_is_a_change_in_stock_not_an_empty_bag() -> void:
	for family in ["market","tavern"]:
		var world := World.populate(World.Maps.new().build(family,1,41),2)
		var gate := World.gate_at(world,1680)
		for count in [0,1,2]:
			var options := {"scout":true,"wait_min":0,"deadline_min":3840,"uses":count,"lures":count}
			var forecast := Generator.Access.run(world,options,gate,"debug")
			var seen := {}
			for plan: Dictionary in forecast.plans:
				if seen.has(plan.method):
					continue
				seen[plan.method] = true
				var run := Generator.execute(world,options,gate,plan,"test/"+plan.method)
				assert_eq(run.code,"SUCCESS")
				assert_eq(run.spent,plan.method in ["force","distract"],"%s/%d" % [plan.method,count])
			assert_eq(seen.size(),1 if count == 0 else 2)


func _accepted(method: String, edit: Callable) -> bool:
	var board := Board.new()
	var pack: Dictionary = board.packs[0]
	var row: Dictionary = pack.cards[2 if method in ["quiet","distract"] else 0].reports[0]
	edit.call(row[method].run)
	pack.checksum = Board.checksum(0,pack)
	return board.available()


func test_key_deadline_and_action_durations() -> void:
	for end in [1200,1201]:
		assert_eq(_accepted("key",func(run: Dictionary):
			run.steps[4] = ["GIVE_BACK",end-1,end]
			run.steps[5] = ["EXIT",end,end+100]),end == 1200)
	for method in ["key","force","distract"]:
		assert_false(_accepted(method,func(run: Dictionary):
			var action: Array = run.steps[2 if method == "key" else 1]
			action[2] = action[1]+1),method)
	for index in [1,3,4]:
		assert_false(_accepted("key",func(run: Dictionary):
			run.steps[index][1] -= 1),str(index))


func test_interruption_matches_method_stage_clock_and_consumption() -> void:
	for pair in [["force","KEY_LATE"],["key","KEY_LATE"],["force","TIME_WINDOW"],
			["quiet","NPC_UNAVAILABLE"],["distract","LOCKED"],["key","MISSING_TARGET"]]:
		assert_false(_accepted(pair[0],func(run: Dictionary):
			run.steps = [["ENTER",0,0],["STOP",0,0]]
			run.code = pair[1]),str(pair))
	assert_false(_accepted("force",func(run: Dictionary):
		run.steps = [["ENTER",0,0],["STOP",0,1800]]
		run.code = "TIME_WINDOW"))
	assert_false(_accepted("key",func(run: Dictionary):
		run.steps.resize(4)
		run.steps.append(["STOP",run.steps.back()[2],1200])
		run.code = "KEY_LATE"))


func test_interruptions_during_each_action_match_real_execution() -> void:
	for family in ["market","tavern"]:
		var world := World.populate(World.Maps.new().build(family,1,41),2)
		var gate := World.gate_at(world,1680)
		var options := {"scout":true,"wait_min":0,"deadline_min":3840,"uses":2,"lures":2}
		var forecast := Generator.Access.run(world,options,gate,"debug")
		var seen := {}
		for plan: Dictionary in forecast.plans:
			if seen.has(plan.method):
				continue
			seen[plan.method] = true
			var id := "test/"+str(plan.method)
			var run := Generator.execute(world,options,gate,plan,id)
			for step: Array in run.steps:
				if step[0] == "ENTER":
					continue
				var limit: int = step[2]
				var limited := options.merged({"window_s":limit})
				var failed := Generator.execute(world,limited,gate,plan,id)
				assert_eq(failed.code,"TIME_WINDOW")
				assert_true(Board.Report.Playback.valid(failed,id,plan.method,Board.Report.REASONS,limit),
					"%s / %s" % [plan.method,step[0]])
				failed.spent = not failed.spent
				assert_false(Board.Report.Playback.valid(failed,id,plan.method,Board.Report.REASONS,limit))
		assert_eq(seen.size(),2)
