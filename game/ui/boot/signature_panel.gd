extends RefCounted

const Planner = preload("res://ui/plan/planner.gd")
const Run = preload("res://core/offline/signature_run.gd")
var screen: Planner
var dirty := {}
var elapsed := 0.0
var token := {}
var owner := ""
var id := ""
var failed := false


func actions(h: Control, revision: int) -> void:
	var s: Dictionary = h.state
	var current := ProfileService.slots.store.token()
	var active := Run.C.active(s)
	var left := Rect2(48,424,360,104)
	var right := Rect2(872,424,360,104)
	var middle := Rect2(460,424,360,104)
	if not s.has("k4"):
		if active:
			for yard in [false,true]:
				var key := "Yard" if yard else "Castle"
				var callback := _choose.bind(h,s.contract.id,yard,current,revision)
				h.button(key,left if yard else right,tr("PLAN_COURTYARD" if yard else "PLAN_SIMPLE"),callback,h.TEAL,23).disabled = h.running or Run.C.slack(s) < 0
		return
	var history: Array = s.k4.history
	for i in history.size():
		h.button("Report%d" % i,left if i == 0 else middle,tr("K4_REPORT") % (i+1),open.bind(h,i,revision),h.INK,23)
	if active:
		h.button("PlanK4",right,tr("K4_PLAN") % (history.size()+1),open.bind(h,-1,revision),h.TEAL,23).disabled = h.running or Run.C.slack(s) < 0


func _choose(h: Control, target: String, yard: bool, expected: Dictionary, revision: int) -> void:
	if not _current(h,revision):
		return
	if ProfileService.change(["layout",target,yard],expected) != OK:
		h.contract.notice = tr("CITY_RETRY")
	h.draw_page()


func _current(h: Control, revision: int) -> bool:
	return screen == null and h.is_visible_in_tree() and h.page == "Contract" and h.contract.revision == revision


func open(h: Control, index: int, revision: int) -> void:
	if not _current(h,revision):
		return
	var store := ProfileService.slots.store
	var s: Dictionary = store.data.state
	if Run.pending(s) or not s.has("k4") or (index < 0 and (not Run.C.active(s) or Run.C.slack(s) < 0)):
		return
	owner = store.id
	token = store.token()
	id = s.contract.id
	var view := Run.view(s,owner)
	if view == null:
		h.contract.notice = tr("CITY_RETRY")
		h.draw_page()
		return
	var report: Dictionary = s.k4.history[index] if index >= 0 else {}
	if not report.is_empty():
		view.resume(report.projection)
	screen = Planner.new()
	screen.practice = true
	screen.setup(view)
	if report.is_empty():
		var draft: Dictionary = s.k4.draft
		if not draft.is_empty():
			screen.restore(draft,{})
		screen.draft_changed.connect(_draft)
		screen.visit_requested.connect(_launch.bind(h))
	else:
		screen.show_report(report,{})
	screen.closed.connect(close.bind(h))
	h.sheet.hide()
	h.add_child(screen)


func _draft(value: Dictionary) -> void:
	dirty = value.duplicate(true)
	elapsed = 0


func _save(op: String, draft: Dictionary) -> bool:
	if ProfileService.slots.store.id != owner:
		return false
	var result := ProfileService.change(["k4",op,id,draft],token)
	if result != OK:
		return false
	token = ProfileService.slots.store.token()
	dirty = {}
	return true


func flush() -> bool:
	return dirty.is_empty() or _save("draft",dirty)


func _launch(plan: Dictionary, dry: bool, _operation: int, h: Control) -> void:
	if dry or screen == null:
		return
	if _save("launch",plan):
		close(h)
	else:
		_error()


func _error() -> void:
	var popup := AcceptDialog.new()
	popup.dialog_text = tr("CITY_RETRY")
	popup.confirmed.connect(popup.queue_free)
	popup.canceled.connect(popup.queue_free)
	screen.add_child(popup)
	popup.popup_centered()


func close(h: Control) -> void:
	if screen == null:
		return
	if not flush():
		_error()
		return
	screen.hide()
	screen.queue_free()
	screen = null
	h.sheet.show()
	h.draw_page()


func countdown(h: Control) -> void:
	var pending: Dictionary = h.state.k4.pending
	h.panel(Rect2(18,16,1244,688),Color("10191cf5"))
	h.label(Rect2(60,125,1160,100),tr("K4_TITLE"),44,h.GOLD,true)
	h.label(Rect2(60,250,1160,140),Run.Clock.label(Run.Clock.left(pending)),68,h.GOLD).name = "K4Clock"
	h.label(Rect2(60,410,1160,90),tr("CITY_RETRY" if failed else "TIMER_HINT"),25)
	if failed:
		h.button("Retry",Rect2(426,530,428,110),tr("SAVE_RETRY"),_retry)


func _retry() -> void:
	failed = false


func tick(h: Control, delta: float) -> void:
	if screen != null:
		if not dirty.is_empty():
			elapsed += delta
			if elapsed >= 2.0:
				elapsed = 0
				flush()
		return
	if not h.sheet.has_node("K4Clock") or failed:
		return
	var store := ProfileService.slots.store
	var s: Dictionary = store.data.state
	if not Run.pending(s):
		h.draw_page()
		return
	var left := Run.Clock.left(s.k4.pending)
	h.sheet.get_node("K4Clock").text = Run.Clock.label(left)
	if left > 0:
		return
	var visit: String = s.k4.pending.id
	if ProfileService.change(["k4","reveal",s.contract.id,{}],store.token()) != OK:
		failed = true
		h.draw_page()
		return
	Run.Clock.finish(visit)
	h._go("Contract")
	open(h,h.state.k4.history.size()-1,h.contract.revision)
