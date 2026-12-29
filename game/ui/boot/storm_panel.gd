extends RefCounted

var _revision := 0
var _error := false


func visible_for(h: Control) -> bool:
	var selected: bool = h.run != null and not h.run.complete() \
		and h.run.slots.store.data.state.get("storm",{}).get("owner") == ProfileService.slots.store.id
	return (selected or h.state.get("billing",{}).get("losses",0) >= 3) and not h.running \
		and not ProfileService.Player.Contract.active(h.state) and not ProfileService.Slots.Store.BoardRecord.active(h.state)


func rest(h: Control, token: Dictionary) -> void:
	if h.page != "Home" or not h.is_visible_in_tree():
		return
	if ProfileService.change(["rest"],token) != OK:
		var dialog := AcceptDialog.new()
		dialog.dialog_text = tr("SAVE_FAILED")
		h.add_child(dialog)
		dialog.confirmed.connect(dialog.queue_free)
		dialog.canceled.connect(dialog.queue_free)
		dialog.popup_centered()
	h.draw_page()


func open(h: Control) -> void:
	if not h.is_visible_in_tree() or not visible_for(h) or h.page not in ["Home","Offers"]:
		return
	if h.run == null and ProfileService.open_recon() != OK:
		h._route("Info")
		return
	_error = false
	h._go("Storm")


func draw(h: Control) -> void:
	_revision += 1
	var run: RefCounted = h.run
	h.panel(Rect2(18,16,1244,688),Color("10191cf5"))
	h.label(Rect2(60,32,1160,80),tr("STORM_TITLE"),42,h.GOLD,true)
	h.button("Back",Rect2(48,556,322,112),tr("HERO_BACK"),h._back)
	if run == null or not visible_for(h):
		h.label(Rect2(60,200,1160,100),tr("STORM_BUSY"))
		return
	var losses: int = h.state.get("billing",{}).get("losses",0)
	var selected: bool = run.slots.store.data.state.get("storm",{}).get("owner") == ProfileService.slots.store.id and not run.complete()
	var offer: Dictionary = run.storm_offer(false)
	h.label(Rect2(64,116,1152,64),tr("STORM_TERMS"),25,h.GOLD)
	h.label(Rect2(68,184,1144,98),tr("STORM_WEATHER"),24)
	if losses >= 4:
		h.label(Rect2(68,286,1144,80),tr("STORM_KIT"),23,h.GOLD)
	if losses >= 5:
		h.label(Rect2(68,366,1144,88),tr("STORM_BORYS"),23)
	var hint := "STORM_CHOOSE"
	if selected:
		var cancel: Dictionary = run.storm_offer(run.panel().courtyard,true)
		if cancel.allowed:
			h.button("DropStorm",Rect2(400,556,388,112),tr("STORM_DROP"),_choose.bind(h,cancel,_revision),h.RED,23)
		if run.journey.can_edit():
			h.button("Continue",Rect2(820,556,390,112),tr("HUB_TABLE"),h._route.bind("Table"),h.TEAL)
			hint = "STORM_SELECTED"
		else:
			hint = "STORM_STALE"
	elif offer.allowed:
		h.button("StormCastle",Rect2(400,556,388,112),tr("PLAN_SIMPLE"),_choose.bind(h,offer,_revision),h.TEAL)
		h.button("StormYard",Rect2(820,556,390,112),tr("PLAN_COURTYARD"),_choose.bind(h,run.storm_offer(true),_revision),h.TEAL)
	else:
		hint = "STORM_BUSY"
	h.label(Rect2(60,462,1160,74),tr("SAVE_FAILED" if _error else hint),21,h.GOLD)


func _choose(h: Control, request: Dictionary, revision: int) -> void:
	if h.page != "Storm" or revision != _revision or h.run != ProfileService.recon or not h.is_visible_in_tree():
		return
	if h.run.confirm(request) != OK:
		_error = true
		h.draw_page()
		return
	_revision += 1
	if request.cancel:
		h._back()
	else:
		h._route("Info")
