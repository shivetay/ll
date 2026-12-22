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


func test_trial_draft_timer_and_archived_report() -> void:
	tap("K4")
	tap("Accept")
	tap("Scout")
	tap("Confirm")
	tap("Castle")
	tap("PlanK4")
	var p: CanvasLayer = h.signature.screen
	assert_true(p.board.has_node("Trial"))
	var now: int = h.state.minute
	p._request(true,1)
	p._refresh()
	assert_true(p._report.has("code"))
	assert_ne(p._report.code,"INVALID")
	assert_eq(h.state.minute,now)
	assert_true(h.state.k4.history.is_empty())
	p._back()
	p._refresh()
	p.closed.emit()
	assert_false(h.state.k4.draft.is_empty())
	tap("PlanK4")
	p = h.signature.screen
	p._request(false,1)
	assert_true(h.sheet.has_node("K4Clock"))
	if not h.sheet.has_node("K4Clock"):
		return
	ProfileService.Signature.Clock.finish(h.state.k4.pending.id)
	h.signature.tick(h,0)
	p = h.signature.screen
	assert_eq(p._report.contract,"ACTIVE")
	p._back()
	for locale in ["pl","en"]:
		TranslationServer.set_locale(locale)
		h.draw_page()
		tap("Report0")
		assert_eq(h.signature.screen._report.weight,50)
		for child in h.signature.screen.board.get_children():
			if child is Label or child is Button:
				assert_false(child.text.contains("K4_"),child.text)
		h.signature.screen._back()
	tap("PlanK4")
	assert_eq(h.signature.screen.board.view.rules.k4,"copy")
	h.signature.screen._back()
