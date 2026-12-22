extends GutTest

const Boot = preload("res://ui/boot/boot.tscn")

var old: String
var lang: String
var boot: Control
var h: Control


func before_each() -> void:
	old = SaveService.directory
	lang = TranslationServer.get_locale()
	SaveService.directory = "user://city_%s_%s" % [OS.get_process_id(),Time.get_ticks_usec()]
	boot = Boot.instantiate()
	add_child_autofree(boot)
	var store := ProfileService.slots.store
	assert_eq(ProfileService.change(["create","Runa",2,0],store.token()),OK)
	assert_ne(ProfileService.change(["city","meal"],store.token()),OK)
	var next := store.snapshot()
	next.state.trained = true
	ProfileService.Player.reward(next.state,0,100,0)
	assert_eq(store.commit(2,{"test":"trained"},next,{}),OK)
	boot._services()
	h = boot.hub
	tap("Mail")
	tap("Offers")


func after_each() -> void:
	TranslationServer.set_locale(lang)
	SaveService.directory = old


func tap(key: String) -> void:
	var btn: Button = h.sheet.get_node(key)
	assert_false(btn.disabled,key)
	btn.pressed.emit()


const Run = preload("res://core/offline/signature_run.gd")


func start(scout: bool) -> void:
	tap("K4")
	tap("Accept")
	if scout:
		tap("Scout")
		tap("Confirm")
	tap("Castle")
	tap("PlanK4")


func labels(p: CanvasLayer) -> Array:
	var result := []
	for item in p.board.get_children():
		if item is Label:
			result.append(item.text)
	return result


func test_return_uses_profile_day_on_map_and_confirmation() -> void:
	start(true)
	var p: CanvasLayer = h.signature.screen
	assert_eq(p.editor.result.forecast.return_min,3120)
	assert_true(p._text("RETURN")+"   D3  09:00" in labels(p))
	p.packing._confirm(p)
	p._refresh()
	assert_true(p._text("CONFIRM_RETURN") % [3,9,0] in labels(p))


func test_timer_uses_public_duration_even_after_early_retreat() -> void:
	start(false)
	var s: Dictionary = h.state.duplicate(true)
	var plan := Run.plan(s,"test")
	plan.start_min = 1980
	for i in 3:
		plan.steps.insert(2,["wait",150])
	assert_true(Run.change(s,"test",s.contract.id,"launch",plan))
	var r: Dictionary = s.k4.pending.report
	assert_lt(r.tick,60)
	assert_eq(r.planned.back().end_s,496)
	assert_eq(s.k4.pending.duration_s,37)
	var owner: String = ProfileService.slots.store.id
	s = h.state.duplicate(true)
	assert_true(Run.change(s,owner,s.contract.id,"launch",plan))
	assert_true(Run.valid(s,owner))
	s.k4.pending.duration_s = Run.Clock.duration(r.tick)
	assert_false(Run.valid(s,owner))


func test_scout_keeps_edited_draft_and_rechecks_time() -> void:
	start(false)
	var p: CanvasLayer = h.signature.screen
	p.editor.steps.insert(0,["wait",13])
	p.editor.choose("west",1200)
	p._refresh()
	p.closed.emit()
	var draft: Dictionary = h.state.k4.draft.duplicate(true)
	assert_eq(draft.steps.front(),["wait",13])
	tap("Scout")
	tap("Confirm")
	tap("PlanK4")
	p = h.signature.screen
	assert_eq(p.draft().steps,draft.steps)
	assert_eq(p.draft().backup,draft.backup)
	assert_gte(p.editor.start,h.state.minute)
	assert_true(p.editor.result.errors.is_empty())


func test_known_shift_checks_entire_gesture_before_launch() -> void:
	start(true)
	var p: CanvasLayer = h.signature.screen
	p.editor.choose("west",1980)
	p._refresh()
	assert_false(p.board.has_node("Execute"))
	assert_false(p.editor.result.errors.is_empty())
	var s: Dictionary = h.state.duplicate(true)
	assert_false(Run.change(s,"test",s.contract.id,"launch",p.draft()))
	p.editor.choose("west",1979)
	var plan: Dictionary = p.draft()
	plan.steps.push_front(["wait",47])
	p.editor.edit_copy(plan)
	p._refresh()
	assert_false(p.board.has_node("Execute"))
	plan.steps[0] = ["wait",46]
	p.editor.edit_copy(plan)
	p._refresh()
	assert_true(p.board.has_node("Execute"))


func test_blind_forecast_does_not_grant_proof_or_reveal_shift() -> void:
	start(false)
	var p: CanvasLayer = h.signature.screen
	var totals := []
	for minute in [1920,1980]:
		p.editor.choose("west",minute)
		p._refresh()
		var hits := 0
		var reports := []
		for i in 16:
			var sample: Dictionary = p.Forecast.sample(p.board.view.snapshot(),p.draft(),i)
			reports.append(sample)
			if i == 0:
				assert_false(sample.effects.has("signature"))
			hits += int(sample.code == "SUCCESS")
		var stats: Dictionary = p.Forecast.summarize(p.board.view.snapshot(),p.draft(),reports)
		assert_eq(stats.uncertainty,"K4_BLIND")
		assert_lt(hits,16)
		assert_gt(hits,0)
		totals.append(hits)
	assert_eq(totals[0],totals[1])
