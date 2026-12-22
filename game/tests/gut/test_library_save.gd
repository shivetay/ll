extends GutTest

const Fake = preload("countdown_clock.gd")
var old: String


func before_each() -> void:
	old = SaveService.directory
	SaveService.directory = "user://lib_%s_%s" % [OS.get_process_id(),Time.get_ticks_usec()]
	assert_eq(ProfileService.initialize(),OK)
	var store := ProfileService.slots.store
	assert_eq(ProfileService.change(["create","Runa",2,0],store.token()),OK)
	assert_ne(change("history"),OK)
	var next := store.snapshot()
	next.state.trained = true
	next.state.profile.gold = 300
	ProfileService.Player.reward(next.state,0,100)
	assert_eq(store.commit(2,{"test":"trained"},next,{}),OK)
	assert_eq(ProfileService.open_recon(),OK)


func after_each() -> void:
	SaveService.directory = old


func state() -> Dictionary:
	return ProfileService.slots.store.data.state


func change(key: String, yard := false) -> Error:
	return ProfileService.change(["library",key,yard],ProfileService.slots.store.token())


func test_deposit_survives_lost_reply_and_is_refunded_once() -> void:
	ProfileService.slots.store.cut = "response"
	assert_eq(change("loan"),OK)
	assert_eq(state().profile.gold,200)
	assert_ne(change("loan",true),OK)
	assert_eq(ProfileService.initialize(),OK)
	assert_eq(ProfileService.open_recon(),OK)
	assert_eq(change("return"),OK)
	assert_ne(change("return"),OK)
	assert_eq(state().profile.gold,300)


func test_origin_is_unique_and_expired_hearsay_stays_in_history() -> void:
	var start: int = state().minute
	assert_eq(change("rumour"),OK)
	assert_ne(change("rumour"),OK)
	assert_eq(state().minute,start)
	assert_eq(state().profile.gold,280)
	assert_eq(change("rumour",true),OK)
	assert_eq(state().library.size(),2)
	assert_eq(ProfileService.change(["city","room"],ProfileService.slots.store.token()),OK)
	assert_ne(change("rumour"),OK)
	assert_eq(state().library.size(),2)


func test_hugo_pays_once_only_for_matching_discreet_visit() -> void:
	assert_eq(change("job"),OK)
	assert_ne(change("job",true),OK)
	var run := ProfileService.recon
	var plan: Dictionary = run.journey.scenario.plan.duplicate(true)
	plan.selected = 0
	assert_eq(ProfileService.visit(plan,false,true),OK)
	assert_eq(Fake.complete(run.journey),OK)
	assert_eq(ProfileService.collect(),OK)
	assert_eq(state().library.job.status,"done")
	var id: String = run.journey.report().visit_id
	var bill: Dictionary = state().billing.entries[id]
	assert_eq(bill.after[0],state().profile.gold)
	assert_eq(bill.get("hugo"),20)
	var panel := preload("res://ui/plan/report_panel.gd").new()
	var locale := TranslationServer.get_locale()
	for lang in ["pl","en"]:
		TranslationServer.set_locale(lang)
		var lines := panel.receipt(state().billing.entries,id)
		assert_true(lines[0].contains("300 → 392"))
		assert_true(lines.back().contains("Hugona  +20" if lang == "pl" else "Hugo’s bonus  +20"))
	TranslationServer.set_locale(locale)
	assert_eq(ProfileService.initialize(),OK)
	assert_eq(ProfileService.open_recon(),OK)
	assert_eq_deep(state().billing.entries[id],bill)
	assert_eq(state().profile.gold,392)
	assert_eq(ProfileService.collect(),OK)
	assert_eq(state().profile.gold,392)


func test_failed_purchase_does_not_remove_gold_or_create_entry() -> void:
	ProfileService.slots.store.cut = "manifest"
	assert_ne(change("history"),OK)
	assert_eq(ProfileService.initialize(),OK)
	assert_eq(ProfileService.open_recon(),OK)
	assert_eq(state().profile.gold,300)
	assert_false(state().has("library"))
	assert_eq(change("history"),OK)
	assert_eq(state().profile.gold,285)
