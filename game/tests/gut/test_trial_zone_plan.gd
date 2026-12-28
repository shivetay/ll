extends GutTest

const Plan = preload("res://debug_board/zone_plan.gd")
const Recon = preload("res://debug_board/recon.gd")
const Board = preload("res://debug_board/panel.gd")


func test_all_offers_require_scout_and_a_full_visit_but_accept_exact_deadline() -> void:
	var board := Board.new()
	for sample: Dictionary in board.packs:
		for card: Dictionary in sample.cards:
			var draft := Plan.new()
			var client := Recon.visible_at(card.recon,960)
			var known := Recon.visible_at(card.recon,1680)
			draft.choose_entry(client,card.recon.gate)
			assert_true(draft.entry.is_empty())
			draft.choose_entry(client,client.entries[0])
			draft.choose_method(card,client,960,Plan.methods(card)[0])
			assert_eq(draft.status(card,client,960),"NEED_SCOUT")
			assert_eq(draft.status(card,known,1680),"DRAFT")
			assert_eq(draft.status(card,known,2400),"DRAFT")
			assert_eq(draft.status(card,known,2401),"LATE")
			draft.choose_entry(known,known.gate)
			draft.sync(card,Recon.visible_at(card.recon,2880),2880,2)
			assert_eq(draft.entry,known.gate)
			draft.choose_entry(known,client.entries[0])
			draft.undo()
			assert_eq(draft.entry,known.gate)
			draft.sync(card,Recon.visible_at(card.recon,3120),3120,3)
			draft.undo()
			assert_true(draft.entry.is_empty())
			assert_true(draft.history.is_empty())


func test_method_changes_gear_undo_clear_and_bounded_history() -> void:
	var card: Dictionary = Board.new().packs[0].cards[0]
	var data := Recon.visible_at(card.recon,1680)
	var draft := Plan.new()
	draft.choose_method(card,data,1680,"quiet")
	draft.choose_method(card,data,1680,"force")
	assert_true(draft.history.is_empty())
	assert_eq(draft.blocked(card,data,1680,"force"),"NO_TOOL")
	draft.choose_method(card,data,1680,"key")
	assert_eq(draft.steps(),["ENTER","GET_KEY","OPEN","TAKE","GIVE_BACK","EXIT"])
	draft.toggle_gear()
	draft.choose_method(card,data,1680,"force")
	assert_eq(draft.steps(),["ENTER","FORCE","TAKE","EXIT"])
	draft.toggle_gear()
	assert_eq(draft.method,"")
	draft.undo()
	assert_true(draft.equipped)
	assert_eq(draft.method,"force")
	draft.undo()
	assert_eq(draft.method,"key")
	for i in 45:
		draft.choose_entry(data,data.entries[i%2])
	assert_eq(draft.history.size(),Plan.LIMIT)
	draft.clear()
	draft.undo()
	assert_true(draft.entry.is_empty())
	assert_false(draft.equipped)
	assert_eq(draft.method,"")


func test_distraction_requires_lure_and_confirmed_work_during_window() -> void:
	var card: Dictionary = Board.new().packs[0].cards[2]
	var data := Recon.visible_at(card.recon,1680)
	var draft := Plan.new()
	assert_eq(draft.blocked(card,data,1680,"distract"),"NO_LURE")
	draft.toggle_gear()
	for interval in [[1600,1680],[1710,1800]]:
		data.work = interval
		assert_eq(draft.blocked(card,data,1680,"distract"),"NO_WORK")
	data.work = [1680,1710]
	draft.choose_method(card,data,1680,"distract")
	assert_eq(draft.steps(),["ENTER","DISTRACT","TAKE","EXIT"])
	var dawn := Recon.visible_at(card.recon,2880)
	draft.sync(card,dawn,2880,2)
	draft.undo()
	assert_eq(draft.method,"")
	assert_eq(draft.blocked(card,dawn,2880,"distract"),"NO_WORK")
	assert_eq(draft.blocked(card,dawn,2880,"quiet"),"")


func test_duplicate_offer_identity_is_rejected_even_with_updated_checksum() -> void:
	var board := Board.new()
	board.packs[1].cards[0].source_id = board.packs[0].cards[0].source_id
	board.packs[1].checksum = Board.checksum(1,board.packs[1])
	assert_false(board.available())
