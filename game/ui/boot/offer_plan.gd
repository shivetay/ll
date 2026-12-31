extends RefCounted

const Sketch = preload("zone_sketch.gd")
const Visit = preload("res://core/offline/offer_run.gd")
var picker := preload("valuables_picker.gd").new()
var open := false
var trial := {}
var notice := ""


func reset() -> void:
	picker.reset()
	open = false
	trial = {}
	notice = ""


func description(state: Dictionary) -> String:
	if not state.has("route"):
		return tr("PB_PLAN_AUTOMATIC")
	var route: Dictionary = state.route
	var text := tr("PB_PLAN_ENTER") % Sketch.cell_name(route.entry)
	return text+"  ·  "+_via(route.via)


func _via(point: Array) -> String:
	return tr("PB_PLAN_DIRECT") if point.is_empty() else tr("PB_PLAN_VIA") % Sketch.cell_name(point)


func overload(state: Dictionary) -> String:
	if not state.has("lot_mask"):
		return ""
	var card: Dictionary = state.board.active.offer
	var lot := Visit.Item.Lots.total(card.k,state.lot_mask)
	var available := Visit.free_mass(state,card.method)
	return tr("PB_LOT_OVERLOAD") % [lot.mass,available] if lot.mass > available else ""


func refresh_trial(state: Dictionary) -> void:
	trial = Visit.forecast(state)
	notice = overload(state)
	if trial.is_empty() and notice.is_empty():
		notice = tr("PB_PLAN_BLOCK")


func _edit(h, source: Control, action: String, entry := [], via := []) -> void:
	if not open or h.page != "PlayerBoard" or h.sheet != source or not h.is_visible_in_tree() or h.running:
		return
	if h.offers.token != ProfileService.slots.store.token():
		h.draw_page()
		return
	notice = ""
	trial = {}
	if action == "trial":
		refresh_trial(h.state)
	else:
		var result := ProfileService.plan_offer(h.offers.token,h.state.board.active.id,entry,via)
		if result == OK:
			h.offers.token = ProfileService.slots.store.token()
		else:
			notice = tr("PB_RETRY")
	h.draw_page()


func draw(h) -> void:
	if picker.mask >= 0:
		picker.draw(h)
		return
	var points := Visit.zones(h.state)
	var card: Dictionary = h.state.board.active.offer
	var route: Dictionary = h.state.get("route",{})
	var entry: Array = route.get("entry",[])
	var via: Array = route.get("via",[])
	var title := tr("PB_"+card.family.to_upper())+"  ·  "
	title += tr("PB_REC_OWNER") % card.item.owner if card.item.has("owner") else tr("PB_PLAN_MAP")
	h.label(Rect2(36,24,780,38),title,25 if card.item.has("owner") else 29,h.GOLD,true)
	h.label(Rect2(36,62,780,32),h.theft.stage_label(card.method,card.item),21,h.PAPER).name = "Stages"
	var map := Sketch.new()
	map.name = "Sketch"
	map.position = Vector2(38,96)
	map.size = Vector2(780,358)
	map.points = points
	map.show_route = true
	map.chosen = trial.get("entry",entry).duplicate()
	map.via = via.duplicate()
	h.sheet.add_child(map)
	for i in points.entries.size():
		var gate: Array = points.entries[i]
		var caption := tr("PB_PLAN_ENTER") % Sketch.cell_name(gate)
		var edit := _edit.bind(h,h.sheet,"save",gate,via if via != gate else [])
		var width: float = 780.0/points.entries.size()
		h.button("Gate%d" % i,Rect2(38+i*width,466,width-6,94),caption,edit,h.TEAL if gate == entry else h.INK,23)
		var pin := Button.new()
		pin.name = "Pin%d" % i
		pin.accessibility_name = caption
		pin.size = Vector2(84,84)
		pin.position = map._center(gate)-pin.size/2
		for style in ["normal","hover","pressed","hover_pressed","focus"]:
			pin.add_theme_stylebox_override(style,StyleBoxEmpty.new())
		pin.pressed.connect(edit)
		map.add_child(pin)
	h.panel(Rect2(834,38,406,522),h.INK)
	h.label(Rect2(848,48,378,54),tr("PB_"+card.method.to_upper()),27,h.GOLD,true)
	h.label(Rect2(848,105,378,72),tr("PB_PLAN_GOAL") % Sketch.cell_name(points.target),21)
	h.label(Rect2(846,179,382,60),description(h.state),20,h.GOLD)
	var choices := [[]]
	for gate: Array in points.entries:
		if gate != entry:
			choices.append(gate)
	var next: Array = choices[(choices.find(via)+1)%choices.size()]
	h.button("Via",Rect2(854,248,366,94),_via(via)+"   ›",_edit.bind(h,h.sheet,"save",entry,next),h.TEAL,23).disabled = entry.is_empty()
	if trial.is_empty():
		var hint := tr("PB_PLAN_HINT" if entry.is_empty() else "PB_PLAN_SAVED")
		var warning := overload(h.state)
		if warning != "":
			h.label(Rect2(854,350,366,130),warning,20,h.GOLD)
		else:
			h.label(Rect2(854,350,366,130),notice if notice != "" else hint,22,h.MUTED)
	else:
		h.label(Rect2(850,353,374,56),tr("PB_PLAN_PASS" if trial.passed else "PB_PLAN_FAIL"),25,h.GOLD,true)
		h.label(Rect2(850,410,374,54),tr("PB_PLAN_SCORE") % [trial.hits,trial.count,maxi(0,trial.margin)],20).name = "Forecast"
	var required: int = Visit.Access.Trials.Evidence.threshold([],card.k).minutes*60
	h.label(Rect2(850,480,374,60),tr("PB_PLAN_NEED") % [Visit.Access.Trials.Evidence.REQUIRED,Visit.Access.Trials.Evidence.COUNT,required],19,h.MUTED)
	h.button("Back",Rect2(40,578,220,102),tr("HERO_BACK"),h._back)
	h.button("Auto",Rect2(834,578,406,102),tr("PB_PLAN_AUTOMATIC"),_edit.bind(h,h.sheet,"save"),h.INK,23)
	h.button("Trial",Rect2(276,578,310,102),tr("PB_PLAN_TRIAL"),_edit.bind(h,h.sheet,"trial"),h.TEAL,23)
	if card.item.has("lot"):
		var lot := Visit.Item.Lots.total(card.k,h.state.get("lot_mask",card.item.lot.mask))
		h.button("Lot",Rect2(596,578,222,102),tr("PB_LOT_EDIT") % lot.value,picker.edit.bind(h,h.sheet,"open"),h.INK,21)
		return
	h.label(Rect2(596,578,222,102),h.theft.item_label(card.item),20,h.GOLD,true).name = "Item"
