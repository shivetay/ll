extends GutTest

const Reports = preload("res://solver/trial_reports.gd")

const Board = preload("res://debug_board/panel.gd")
const Recon = preload("res://debug_board/recon.gd")
const Scout = preload("res://solver/trial_scout.gd")
const EDITOR_PL = preload("res://data/localization/editor/pl.po")
const EDITOR_EN = preload("res://data/localization/editor/en.po")


func test_all_actor_labels_match_the_catalog_in_both_languages() -> void:
	var actors: Dictionary = Scout.World.DATA.data.actors
	assert_eq(actors.size(),36)
	for role: String in actors:
		for pair in [[Board.PL,EDITOR_PL],[Board.EN,EDITOR_EN]]:
			var label: String = pair[0].get_message("DEMO_"+role)
			assert_false(label.is_empty(),role)
			assert_eq(label,str(pair[1].get_message("ED_MAP_"+role)),role)


func test_other_offer_and_changed_shift_cannot_replace_the_sketch() -> void:
	var board := Board.new()
	var cards: Array = board.packs[0].cards
	var saved: Dictionary = cards[0].recon
	cards[0].recon = cards[1].recon.duplicate(true)
	assert_false(board.available(),"Warehouse with inn sketch")
	cards[0].recon = saved.duplicate(true)
	cards[0].recon.work[0] += 1
	assert_false(board.available(),"Shift changed by one minute")
	cards[0].recon = saved
	assert_true(board.available())
	cards.reverse()
	assert_false(board.available(),"Cards moved to different slots")


func test_views_do_not_share_nested_arrays_with_source_or_each_other() -> void:
	var board := Board.new()
	var r: Dictionary = board.packs[0].cards[0].recon
	var original := r.duplicate(true)
	var first := Recon.visible_at(r,1680)
	var other := Recon.visible_at(r,1680)
	first.target[0] += 1
	first.entries[0][0] += 1
	first.entries.append([6,2])
	first.gate[1] -= 1
	first.work[0] += 1
	assert_eq_deep(r,original)
	assert_eq_deep(other,Recon.visible_at(original,1680))
	assert_eq_deep(Recon.visible_at(r,3120),Recon.visible_at(original,960))


func test_generator_rejects_client_data_inconsistent_with_layout() -> void:
	var map := Scout.World.Maps.new().build("market",1,41)
	var visit := Scout.World.populate(map,2)
	assert_false(Scout.project(visit,960,1680).is_empty())
	visit.client.target = map.hidden
	assert_eq(Scout.project(visit,960,1680),{})


func test_alternate_cast_from_review_keeps_valid_boards_available() -> void:
	var board := Board.new()
	var gen := Scout.World.Maps.new()
	var old := TranslationServer.get_locale()
	for row in [[0,0,3,"N02"],[1,0,1,"N08"],[2,0,1,"N16"],[3,0,0,"N15"],[3,2,0,"N19"]]:
		var sample: Dictionary = board.packs[row[0]]
		var card: Dictionary = sample.cards[row[1]]
		var map := gen.build(card.family,int(card.k),row[2])
		var visit := Scout.World.populate(map,2)
		card.recon = Scout.project(visit,960,1680)
		assert_eq(card.recon.role,row[3])
		card.source_id = JSON.stringify(["test",map.signature]).sha256_text()
		card.reports = Reports.generate(visit,{"start_min":1680,"fatigue":0},card.recon,3840,card.source_id)
		var loaded: Dictionary = JSON.parse_string(JSON.stringify(sample))
		loaded.checksum = Board.checksum(row[0],loaded)
		board.packs[row[0]] = loaded
		for locale in ["pl","en"]:
			TranslationServer.set_locale(locale)
			assert_true(board.available(),str(row))
			assert_false(board.text(row[3]).is_empty())
	TranslationServer.set_locale(old)


func test_layout_identity_and_pack_position_are_checked() -> void:
	var board := Board.new()
	var first: Dictionary = board.packs[0].cards[0]
	var saved: String = first.source_id
	first.source_id = board.packs[0].cards[1].source_id
	assert_false(board.available())
	first.source_id = saved
	assert_true(board.available())
	board.packs.reverse()
	assert_false(board.available())
