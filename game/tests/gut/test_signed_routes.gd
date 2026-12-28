extends GutTest

const Signed = preload("res://solver/signed_visit.gd")
const Board = Signed.Board
const Profiles = Board.Profiles


func _state(level: int, guild: int, heat: int, losses: int, accepted: int) -> Dictionary:
	return {"minute":960,"fatigue":0,"profile":{"level":level,"gold":250,"heat":heat,
		"reputation":Profiles.Player.GUILD[guild]},"hero":{"guild":guild,"kit":{}},
		"billing":{"losses":losses,"accepted_random":accepted}}


func _contract(state: Dictionary, item: Dictionary) -> Dictionary:
	var selected: Dictionary = item.selection
	var world: Dictionary = selected.candidate.world
	var offer := {"method":item.method,"family":item.family,"k":item.k,"signature":world.map.signature,
		"attempt":world.map.attempt,"quest_seed":selected.quest_seed,"storm":item.storm,"variant":selected.variant}
	state.board = {"active":{"id":"fixture/3","entry":selected.candidate.comparison.player.start_min,
		"offer":offer,"start":state.minute,"deadline":3840,"digest":Marshalls.variant_to_base64(world,false).sha256_text()}}
	return world


func test_signed_methods_use_frozen_knowledge_across_dawn_and_real_gear() -> void:
	var families := {}
	var methods := {}
	for row in [[41,2,0,0,0,0],[52,10,1,0,3,3],[53,12,3,0,0,3],[52,30,5,75,0,3]]:
		var s := _state(row[1],row[2],row[3],row[4],row[5])
		var b := Board.select({"profile_seed":row[0],"generation":0,"office_ii":false,"deadline_min":3840},s)
		assert_eq(b.code,"BOARD_READY")
		for item: Dictionary in b.cards:
			var world := _contract(s,item)
			var original := world.duplicate(true)
			var report := Signed.resolve(s,world)
			assert_false(report.is_empty(),item.family)
			if report.is_empty():
				continue
			assert_true(Signed.valid_report(s.board.active,report,world))
			assert_eq(report.method,item.method)
			assert_eq(report.signature,world.map.signature)
			assert_eq(report.run.code,"SUCCESS")
			assert_eq_deep(world,original)
			assert_false(report.run.spent)
			families[item.family] = true
			methods[report.method] = true
			if item.family not in ["market","warehouse"] or row[0] != 41:
				continue
			var method := "distract" if item.family == "market" else "force"
			s.board.active.offer.method = method
			assert_eq(Signed.resolve(s,world),{})
			var equipped := s.duplicate(true)
			equipped.hero.kit = {"picks":1,"lure":2}
			equipped.goods = Profiles.Economy.stock(equipped)
			equipped.goods.selected = "1"
			equipped.goods.tools["1"].hp = 25
			equipped.fatigue = 70
			var snapshot := equipped.duplicate(true)
			var run := Signed.resolve(equipped,world)
			assert_true(Signed.valid_report(equipped.board.active,run,world))
			assert_eq(run.method,method)
			assert_eq(run.hp,25)
			assert_eq(run.lures,2)
			assert_eq(run.fatigue,76)
			assert_true(run.run.spent)
			assert_eq_deep(equipped,snapshot)
			assert_eq_deep(Signed.resolve(equipped,world),run)
			methods[method] = true
			if method == "force":
				s.board.active.offer.storm = 4
				var training := Signed.resolve(s,world)
				assert_true(training.training)
				assert_true(training.run.spent)
				assert_false(s.has("goods"))
			for field in ["from","until"]:
				var stale := world.duplicate(true)
				stale.facts[0][field] -= 1
				assert_eq(Signed.resolve(equipped,stale),{})
			equipped.board.active.deadline = 3119
			assert_eq(Signed.resolve(equipped,world),{})
	assert_eq(families.size(),12)
	assert_eq(methods.size(),4)


func test_first_execution_uses_signed_generator_version_and_seed() -> void:
	var s := _state(2,0,0,0,0)
	var b := Board.select({"profile_seed":41,"generation":0,"office_ii":false,"deadline_min":3840},s)
	var w := _contract(s,b.cards[0]).duplicate(true)
	var a: Dictionary = s.board.active
	var offer: Dictionary = a.offer
	# Ten sam format układu, wcześniejsza wersja algorytmu losowania.
	var old := "rooms-1"
	s.board.version = "board-1/slot-a08-1/"+old+"/trials-1"
	w.map.version = old
	var parts := [offer.quest_seed,old,offer.variant,offer.family,offer.k,offer.attempt]
	w.map.seed = JSON.stringify(parts).sha256_text().left(8).hex_to_int() & 0x7fffffff
	w.map.signature = Board.Maps._signature(w.map)
	offer.signature = w.map.signature
	w.staff = Profiles.World._staff(w.map,w.day,w.objects)
	w.facts = [Profiles.World.gate_at(w,a.entry)]
	a.digest = Marshalls.variant_to_base64(w,false).sha256_text()
	assert_eq(Board.Maps.new().check(w.map),"BAD_VERSION")
	var before := w.duplicate(true)
	var result := Signed.resolve(s,w)
	assert_eq(result.get("signature"),offer.signature)
	assert_eq_deep(w,before)
	s.board.version = "board-1/slot-a08-1/rooms-2/trials-1"
	assert_eq(Signed.resolve(s,w),{})
	s.board.version = "board-1/slot-a08-1/"+old+"/trials-1"
	offer.quest_seed = "other"
	assert_eq(Signed.resolve(s,w),{})
