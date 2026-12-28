extends GutTest

const Scout = preload("res://solver/trial_scout.gd")
const Recon = preload("res://debug_board/recon.gd")
const Board = preload("res://debug_board/panel.gd")


func test_crossing_dawn_uses_visit_shift_even_with_only_gate_evidence() -> void:
	var gen := Scout.World.Maps.new()
	for family: String in gen.FAMILIES:
		var map := gen.build(family,gen.FAMILIES[family].get("min",1),41)
		var visit := Scout.World.populate(map,2)
		var shift: Dictionary = visit.staff.front().blocks[1]
		visit.facts = [Scout.World.gate_at(visit,1680)]
		var before := visit.duplicate(true)
		var r := Scout.project(visit,960,1680)
		assert_eq_deep(visit,before)
		assert_eq(r.role,visit.staff.front().id)
		assert_eq(r.work,[shift.start/60,shift.end/60])
		assert_eq(r.target,[map.target.x,map.target.y])
		assert_eq(r.gate,[map.hidden.x,map.hidden.y])
		assert_false(r.gate in r.entries)
		assert_eq(r.entries.size(),visit.client.entries.size())
		assert_eq(Scout.project(visit,0,720),{})
		assert_eq(Scout.project(visit,960,1679),{})


func test_every_sample_expires_at_exact_minute_and_hides_unknown_facts() -> void:
	var board := Board.new()
	for sample: Dictionary in board.packs:
		for card: Dictionary in sample.cards:
			var r: Dictionary = card.recon
			assert_true(Recon.valid(r,card.k))
			assert_eq(Recon.times(r),[960,1680,2880,3120])
			var baseline := {"entries":r.entries,"target":r.target}
			var altered := r.duplicate(true)
			altered.gate = [6,2]
			altered.role = "N01"
			altered.work = [1440,1460]
			for minute in [960,1679,1680,2879,2880,3119,3120]:
				var known := Recon.visible_at(r,minute)
				assert_eq(known.has("gate"),minute >= 1680 and minute < 3120)
				assert_eq(known.has("role"),minute >= 1680 and minute < 2880)
				assert_eq(known.has("work"),known.has("role"))
				if not known.has("gate"):
					assert_eq_deep(known,baseline)
					assert_eq_deep(known,Recon.visible_at(altered,minute))
				elif not known.has("role"):
					assert_eq_deep(known,baseline.merged({"gate":r.gate}))


func test_reject_invalid_or_private_sketch_before_opening_board() -> void:
	var board := Board.new()
	var card: Dictionary = board.packs.back().cards.back()
	var original: Dictionary = card.recon
	for patch in [{"gate":original.target},{"gate":[7,1]},{"entries":[null]},{"role":"N99"},{"role":"NOTICE"},
			{"work":[1700,1600]},{"work":[1440,1555.5]},{"seed":1},{"rooms":[]},{"start":0}]:
		card.recon = original.merged(patch,true)
		# Poprawna suma nie może przesłonić błędu struktury.
		board.packs.back().checksum = Board.checksum(3,board.packs.back())
		assert_false(board.available(),str(patch))
	card.recon = original
	board.packs.back().checksum = Board.checksum(3,board.packs.back())
	assert_true(board.available())
