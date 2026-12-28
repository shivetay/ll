extends RefCounted

const Plan = preload("zone_plan.gd")
const Recon = preload("recon.gd")
const Sketch = preload("sketch.gd")
var drafts := {}


func resume(card: Dictionary) -> int:
	var plan: Plan = drafts.get(card.source_id)
	if plan == null or (plan.entry.is_empty() and plan.method.is_empty() and not plan.equipped):
		return 0
	return plan.stage


func sync(card: Dictionary, stage: int) -> void:
	var plan: Plan = drafts.get(card.source_id)
	if plan != null:
		var minute: int = Recon.times(card.recon)[stage]
		plan.sync(card,Recon.visible_at(card.recon,minute),minute,stage)


func _edit(h: Control, source: String, action: String, value: Variant = null) -> void:
	if not h.is_visible_in_tree() or h.page != "SamplePlan" or h.running or not h._has_samples():
		return
	var board: RefCounted = h.sample_board
	var card: Dictionary = board.current()
	if card.source_id != source or not drafts.has(source):
		return
	var plan: Plan = drafts[source]
	var minute: int = Recon.times(card.recon)[board.recon.stage]
	var data := Recon.visible_at(card.recon,minute)
	match action:
		"entry": plan.choose_entry(data,value)
		"method": plan.choose_method(card,data,minute,value)
		"gear": plan.toggle_gear()
		"undo": plan.undo()
		"clear": plan.clear()
	h.draw_page()


func _map(h: Control, board: RefCounted, card: Dictionary, plan: Plan, data: Dictionary) -> void:
	var map := Sketch.new()
	map.name = "Sketch"
	map.position = Vector2(39,94)
	map.size = Vector2(780,358)
	map.points = data
	map.chosen = plan.entry.duplicate()
	h.sheet.add_child(map)
	for point: Array in Plan.entrances(data):
		var cell := Sketch.cell_name(point)
		var pin := Button.new()
		pin.name = "Gate"+cell
		pin.flat = true
		pin.size = Vector2(110,110)
		pin.position = map._center(point)-pin.size/2
		pin.accessibility_name = board.text("ENTER")+" "+cell
		for state in ["normal","hover","pressed","hover_pressed"]:
			pin.add_theme_stylebox_override(state,StyleBoxEmpty.new())
		pin.pressed.connect(_edit.bind(h,card.source_id,"entry",point))
		map.add_child(pin)


func _sequence(h: Control, board: RefCounted, plan: Plan, data: Dictionary) -> void:
	var steps := plan.steps()
	var width := 780.0/steps.size()
	var gate := Sketch.cell_name(plan.entry) if not plan.entry.is_empty() else "?"
	for i in steps.size():
		var x := 39+width*i
		var step: String = steps[i]
		var title: String = board.text(step)
		if step in ["ENTER","EXIT"]:
			title += " "+gate
		if step == "TAKE":
			title += " "+Sketch.cell_name(data.target)
		h.panel(Rect2(x,464,width-3,94),h.TEAL if step == "TAKE" else h.INK)
		h.label(Rect2(x+4,470,width-11,28),"%02d" % (i+1),19,h.GOLD,true)
		h.label(Rect2(x+4,498,width-11,54),title,18).name = "Step%d" % i


func draw(h: Control, board: RefCounted, card: Dictionary) -> void:
	var id: String = card.source_id
	if not drafts.has(id):
		drafts[id] = Plan.new()
	sync(card,board.recon.stage)
	var plan: Plan = drafts[id]
	var minute: int = Recon.times(card.recon)[plan.stage]
	var data := Recon.visible_at(card.recon,minute)
	h.panel(Rect2(18,16,822,688),Color("10191cf5"))
	h.panel(Rect2(848,16,414,688),Color("0d161bf5"))
	h.label(Rect2(38,28,782,60),board.text(card.family)+"   ·   "+board.text(card.family+"_GOAL"),33,h.GOLD,true)
	_map(h,board,card,plan,data)
	_sequence(h,board,plan,data)
	h.button("Undo",Rect2(39,572,228,110),board.text("UNDO"),_edit.bind(h,id,"undo")).disabled = plan.history.is_empty()
	h.button("Clear",Rect2(275,572,230,110),board.text("CLEAR"),_edit.bind(h,id,"clear"))
	h.button("Back",Rect2(513,572,306,110),board.text("RECON"),h._back,h.TEAL)
	var remaining := int((card.recon.start+card.hours*60-minute)/60)
	h.label(Rect2(866,30,378,48),board.text("BUDGET") % remaining,20,h.GOLD).name = "Budget"
	h.label(Rect2(868,80,374,80),board.text(plan.status(card,data,minute)),21).name = "Status"
	var methods := Plan.methods(card)
	for i in methods.size():
		var method: String = methods[i]
		var reason := plan.blocked(card,data,minute,method)
		var btn: Button = h.button(method,Rect2(878,170+118*i,354,110),board.text(method),
			_edit.bind(h,id,"method",method),h.RED if plan.method == method else h.INK,26)
		btn.disabled = not reason.is_empty()
	var lock := plan.blocked(card,data,minute,methods[1])
	h.label(Rect2(866,404,378,70),board.text(lock if lock else "EQUIPPED"),20,h.MUTED).name = "GearHint"
	var gear := "LURE" if card.family == "market" else "TOOL"
	h.button("Gear",Rect2(878,478,354,110),board.text(("REMOVE_" if plan.equipped else "ADD_")+gear),
		_edit.bind(h,id,"gear"),h.TEAL,23)
	h.label(Rect2(866,590,378,90),board.text("PLAN_NOTE"),19,h.MUTED)
