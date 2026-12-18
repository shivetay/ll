extends GutTest

const Cues = preload("res://ui/audio/replay_sounds.gd")
const Cursor = preload("res://ui/plan/replay_cursor.gd")
const ROWS := [{"start_s": 0, "action": "move"}, {"start_s": 1, "action": "A03"},
	{"incident": {"tick": 2, "kind": "BARK"}}, {"incident": {"tick": 2, "kind": "ALARM"}},
	{"decision": {"tick": 2}}, {"start_s": 5, "action": "A08"}]
var cursor: Cursor


func before_each() -> void:
	cursor = Cursor.new()
	cursor.setup(ROWS, 6)


func _advance(delta: float) -> Array:
	cursor.advance(delta)
	return cursor.take_sounds(ROWS, delta)


func test_cards_match_catalog_and_have_bilingual_captions() -> void:
	var ids := ["S20", "S12", "S09", "S01", "S25", "S07", "S31", "S15", "S16", "S17", "S04", "S06", "S12", "S09"]
	var original := TranslationServer.get_locale()
	for lang in ["pl", "en"]:
		TranslationServer.set_locale(lang)
		for i in ids.size():
			var cue := Cues.cue({"action": "A%02d" % (i + 1)})
			assert_eq(cue[0], ids[i])
			assert_ne(tr(cue[1]), cue[1])
			assert_true(ResourceLoader.exists("res://assets/audio/%s.wav" % cue[0]))
	TranslationServer.set_locale(original)
	assert_eq(Cues.cue({"action": "A11"})[1], "PLAN_A11")
	assert_eq(Cues.cue({"action": "A03", "surface": "wood"})[0], "S10")
	assert_eq(Cues.cue({"action": "A03", "surface": "mud"})[0], "S11")
	assert_true(Cues.cue({"action": "A10", "skip": true}).is_empty())


func test_start_pause_and_speed_change_do_not_repeat_cues() -> void:
	cursor.toggle()
	assert_eq(_advance(0.1), ["S09"])
	cursor.toggle()
	cursor.faster()
	cursor.toggle()
	assert_true(_advance(0.2).is_empty())
	assert_eq(_advance(0.8), ["S09", "S29_bark", "S29_alarm", "S29_plan"])
	assert_true(_advance(0.01).is_empty())
	assert_eq(_advance(3), ["S15"])
	cursor.toggle()
	assert_eq(_advance(0.01), ["S09"])


func test_seek_and_jump_suppress_all_sounds_at_destination() -> void:
	cursor.seek(2)
	cursor.toggle()
	assert_true(_advance(0.1).is_empty())
	assert_eq(_advance(3), ["S15"])
	cursor.select_event(2)
	assert_eq(cursor.sounds.caption(), "")
	cursor.toggle()
	assert_true(_advance(0.1).is_empty())
	cursor.seek(1)
	cursor.toggle()
	assert_eq(_advance(1), ["S29_bark", "S29_alarm", "S29_plan"])


func test_fast_repeats_group_per_sound_without_losing_warnings() -> void:
	for speed in [4, 8]:
		cursor.setup(ROWS, 6)
		cursor.speed = speed
		cursor.toggle()
		assert_eq(_advance(0.01), ["S09"])
		assert_true(_advance(1.0 / speed).is_empty())
		assert_eq(_advance(1.0 / speed), ["S29_bark", "S29_alarm", "S29_plan"])
		assert_string_contains(cursor.sounds.caption(), tr("PLAN_BARK"))
		assert_string_contains(cursor.sounds.caption(), tr("PLAN_ALARM"))
		var traps := [{"incident": {"kind": "WIRE"}}, {"incident": {"kind": "TILE"}}]
		assert_eq(cursor.sounds.collect(traps, 0, 1, speed, 0.1), ["S29_trap"])
		assert_string_contains(cursor.sounds.caption(), tr("PLAN_TILE"))
		assert_eq(cursor.sounds.collect(traps, 0, 0, speed, 0.31), ["S29_trap"])


func test_same_tick_groups_only_matching_sounds_and_keeps_each_caption() -> void:
	var events := [{"incident": {"tick": 25, "kind": "DETECTED"}},
		{"decision": {"tick": 25}}, {"incident": {"tick": 25, "kind": "CHASE"}},
		{"incident": {"tick": 26, "kind": "CHASE"}}]
	for speed in [1, 2, 4, 8]:
		cursor.setup(events, 30)
		cursor.speed = speed
		cursor.toggle()
		var expected := ["S29", "S29_plan"]
		if speed <= 2:
			expected.append("S29")
		cursor.advance(26.1 / speed)
		assert_eq(cursor.take_sounds(events, 26.1 / speed), expected)
		assert_string_contains(cursor.sounds.caption(), tr("PLAN_DETECTED"))
		assert_string_contains(cursor.sounds.caption(), tr("PLAN_CHASE"))


func test_trial_interruption_has_sound_without_inventing_a_completed_target() -> void:
	const Planner = preload("res://ui/plan/planner.gd")
	var report := {"timeline": [], "tick": 25, "dry": true,
		"unfinished": {"action": "A13", "start_s": 15, "end_s": 35},
		"cause": {"observed_at": 25}}
	assert_true(Planner.report_rows(report).is_empty())
	var rows := Planner.report_rows(report, true)
	assert_eq(rows.size(), 2)
	assert_false(rows[0].has("target"))
	assert_eq(rows[0].end_s, 25)
	assert_eq(Cues.cue(rows[0])[0], "S12")
	assert_eq(Cues.cue(rows[1])[1], "PLAN_DETECTED")
	assert_eq(report.unfinished.end_s, 35)
