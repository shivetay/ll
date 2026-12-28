extends GutTest

const Plan = preload("res://debug_board/zone_plan.gd")
const Recon = preload("res://debug_board/recon.gd")
const Board = preload("res://debug_board/panel.gd")


func test_all_offers_require_scout_and_a_full_visit_but_accept_exact_deadline() -> void:
	var board := Board.new()
	for sample: Dictionary in board.packs:
		for card: Dictionary in sample.cards:
			var draft := Plan.new(card)
			var client := Recon.visible_at(card.recon,960)
			var known := Recon.visible_at(card.recon,1680)
			draft.choose_entry(card.recon.gate)
			assert_true(draft.entry.is_empty())
			draft.choose_entry(client.entries[0])
			draft.choose_method(Plan.methods(card)[0])
			assert_eq(draft.status(card,960),"NEED_SCOUT")
			draft.sync(1)
			assert_eq(draft.status(card,1680),"DRAFT")
			assert_eq(draft.status(card,2400),"DRAFT")
			assert_eq(draft.status(card,2401),"LATE")
			draft.choose_entry(known.gate)
			draft.sync(2)
			assert_eq(draft.entry,known.gate)
			draft.choose_entry(client.entries[0])
			draft.undo()
			assert_eq(draft.entry,known.gate)
			draft.sync(3)
			draft.undo()
			assert_true(draft.entry.is_empty())
			assert_true(draft.history.is_empty())


func test_method_changes_gear_undo_clear_and_bounded_history() -> void:
	var card: Dictionary = Board.new().packs[0].cards[0]
	var data := Recon.visible_at(card.recon,1680)
	var draft := Plan.new(card)
	draft.sync(1)
	draft.choose_method("quiet")
	draft.choose_method("force")
	assert_true(draft.history.is_empty())
	assert_eq(draft.blocked("force"),"NO_TOOL")
	draft.choose_method("key")
	assert_eq(draft.steps(),["ENTER","GET_KEY","OPEN","TAKE","GIVE_BACK","EXIT"])
	draft.toggle_gear()
	draft.choose_method("force")
	assert_eq(draft.steps(),["ENTER","FORCE","TAKE","EXIT"])
	draft.toggle_gear()
	assert_eq(draft.method,"")
	draft.undo()
	assert_true(draft.equipped)
	assert_eq(draft.method,"force")
	draft.undo()
	assert_eq(draft.method,"key")
	for i in 45:
		draft.choose_entry(data.entries[i%2])
	assert_eq(draft.history.size(),Plan.LIMIT)
	draft.clear()
	draft.undo()
	assert_true(draft.entry.is_empty())
	assert_false(draft.equipped)
	assert_eq(draft.method,"")


func test_distraction_requires_lure_and_confirmed_work_during_window() -> void:
	var card: Dictionary = Board.new().packs[0].cards[2]
	for interval in [[1600,1680],[1710,1800]]:
		card.recon.work = interval
		var outside := Plan.new(card)
		outside.sync(1)
		outside.toggle_gear()
		assert_eq(outside.blocked("distract"),"NO_WORK")
	card.recon.work = [1680,1710]
	var draft := Plan.new(card)
	assert_eq(draft.blocked("distract"),"NO_LURE")
	draft.toggle_gear()
	assert_eq(draft.blocked("distract"),"NO_WORK")
	draft.sync(1)
	draft.choose_method("distract")
	assert_eq(draft.steps(),["ENTER","DISTRACT","TAKE","EXIT"])
	draft.sync(2)
	draft.undo()
	assert_eq(draft.method,"")
	assert_eq(draft.blocked("distract"),"NO_WORK")
	assert_eq(draft.blocked("quiet"),"")


func test_duplicate_offer_identity_is_rejected_even_with_updated_checksum() -> void:
	var board := Board.new()
	board.packs[1].cards[0].source_id = board.packs[0].cards[0].source_id
	board.packs[1].checksum = Board.checksum(1,board.packs[1])
	assert_false(board.available())


func test_draft_rejects_another_offer_and_future_scout_evidence() -> void:
	var cards: Array = Board.new().packs[0].cards
	var card: Dictionary = cards[0]
	var draft := Plan.new(card)
	var known := Recon.visible_at(card.recon,1680)
	draft.sync(1)
	draft.choose_entry(known.gate)
	draft.choose_method("key")
	assert_eq(draft.status(card,1680),"DRAFT")
	assert_eq(draft.status(card,960),"NEED_SCOUT")
	assert_eq(draft.status(cards[1],1680),"WRONG_OFFER")
	card.recon.gate = [6,2]
	assert_eq(draft.status(card,1680),"WRONG_OFFER")
	assert_eq(draft.visible().gate,known.gate)


func test_preview_minute_cannot_grant_future_or_expired_knowledge() -> void:
	var card: Dictionary = Board.new().packs[0].cards[0]
	var draft := Plan.new(card)
	draft.choose_entry(card.recon.entries[0])
	draft.choose_method("key")
	assert_eq(draft.status(card,1680),"NEED_SCOUT")
	draft.sync(1)
	assert_eq(draft.status(card,1680),"DRAFT")
	draft.sync(3)
	assert_ne(draft.status(card,1680),"DRAFT")
