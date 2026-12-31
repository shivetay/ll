extends RefCounted

const Lots = preload("res://sim/maps/valuables.gd")
const Stages = preload("res://sim/contract_stages.gd")
const Items = preload("res://data/contract_items.gd")
const Clock = preload("res://core/offline/countdown.gd")
var failed := false


func lot_names(lot: Dictionary) -> String:
	var names := PackedStringArray()
	for i in Items.VALUABLES.size():
		if lot.mask & (1 << i):
			names.append(tr("PB_LOT_"+Items.VALUABLES[i][0]))
	return ", ".join(names)


func item_label(item: Dictionary) -> String:
	if item.has("lot"):
		return tr("PB_LOT_GOAL") % (item.lot.k*Lots.REQUIRED)
	var family: String = Items.KINDS.find_key(item.kind)
	return tr("PB_"+family.to_upper()+"_GOAL")+" · "+item.id.left(6).to_upper()


func stage_label(method: String, item: Dictionary, earned: Variant = null) -> String:
	var parts := PackedStringArray()
	for stage: Dictionary in Stages.for_item(method,item):
		var value: int = stage.weight if earned == null else earned.get(stage.id,0)
		var prefix := "PB_REC_" if item.has("owner") else "PB_STAGE_"
		parts.append(tr(prefix+stage.id)+" "+str(value)+"%")
	return "  ·  ".join(parts)


func latest(s: Dictionary) -> Dictionary:
	var book: Dictionary = s.get("billing",{})
	var entry: Dictionary = book.get("entries",{}).get(book.get("last_theft",""),{})
	return entry if entry.has("report") else {}


func countdown(h: Control) -> void:
	h.panel(Rect2(18,16,1244,688),Color("10191cf5"))
	h.label(Rect2(60,125,1160,100),tr("PB_RUNNING"),44,h.GOLD,true)
	var left := Clock.left(h.state.theft)
	h.label(Rect2(60,250,1160,140),Clock.label(left),68,h.GOLD).name = "VisitClock"
	h.label(Rect2(60,410,1160,90),tr("CITY_RETRY" if failed else "PB_TIMER_HINT"),25)
	if failed:
		h.button("Retry",Rect2(426,530,428,110),tr("SAVE_RETRY"),_retry)


func _retry() -> void:
	failed = false


func tick(h: Control) -> void:
	if failed or not h.is_visible_in_tree() or not ProfileService.is_ready:
		return
	var store := ProfileService.slots.store
	var pending: Dictionary = store.data.state.get("theft",{})
	if pending.is_empty() or pending.id != h.state.theft.id:
		h.draw_page()
		return
	var left := Clock.left(pending)
	h.sheet.get_node("VisitClock").text = Clock.label(left)
	if left > 0:
		return
	if ProfileService.reveal_offer(store.token(),pending.id) != OK:
		failed = true
		h.draw_page()
		return
	h.page = "Home"
	h._trail.clear()
	h._go("VisitReport")


func draw(h: Control) -> void:
	h.panel(Rect2(18,16,1244,688),Color("0d161bf5"))
	h.button("Back",Rect2(42,578,220,102),tr("HERO_BACK"),h._back)
	var entry := latest(h.state)
	if entry.is_empty():
		h.label(Rect2(140,184,1000,200),tr("PB_ERROR"))
		return
	var r: Dictionary = entry.report
	var item: Dictionary = r.get("item",{})
	var title := tr("PB_RUN_"+r.run.code)
	if item.has("owner"):
		title = tr("PB_REC_RETURNED") % item.owner if item.has("handover") else title+"  ·  "+tr("PB_REC_FAILED") % item.owner
	h.label(Rect2(40,26,1200,76),tr("PB_"+entry.family.to_upper())+"  ·  "+title,30,h.GOLD,true).name = "Result"
	h.panel(Rect2(42,112,578,438),h.INK)
	if r.has("item"):
		var status := "DELIVERED" if r.item.extracted != "" else ("LOST" if r.item.taken != "" else "MISSED")
		var caption := tr("PB_ITEM_"+status) % item_label(r.item)
		if item.has("lot"):
			caption = tr("PB_LOT_VALUE") % [item.lot.value if item.extracted != "" else 0,item.lot.k*Lots.REQUIRED]
		h.label(Rect2(52,119,558,34),caption,22,h.GOLD,true).name = "Item"
		var detail := tr("PB_"+r.method.to_upper())
		if item.has("lot"):
			detail += "  ·  "+tr("PB_LOT_LINE") % [item.get("taken_value",0),item.lot.mass if item.taken != "" else 0]
		h.label(Rect2(54,154,554,32),detail,20,h.MUTED)
	else:
		h.label(Rect2(54,124,554,60),tr("PB_"+r.method.to_upper()),26,h.GOLD,true)
	for i in r.run.steps.size():
		var step: Array = r.run.steps[i]
		var when := Clock.label(step[1])+" – "+Clock.label(step[2])
		h.label(Rect2(56,188+i*56,242,50),when,22,h.MUTED)
		h.label(Rect2(300,188+i*56,308,50),tr("PB_STEP_"+step[0]),21)
	h.panel(Rect2(640,112,596,438),h.INK)
	h.label(Rect2(654,124,568,60),tr("PB_BALANCE"),26,h.GOLD,true)
	var fields := ["GOLD","XP","REP","HEAT"]
	for i in fields.size():
		h.label(Rect2(654,184+i*49,568,48),tr("PB_STAT_"+fields[i]) % [entry.before[i],entry.after[i]],23)
	h.label(Rect2(654,380,568,48),tr("PB_STAT_FATIGUE") % [entry.fatigue_before,entry.fatigue_after],23)
	var spent := tr("PB_SPENT_"+entry.spent.to_upper() if entry.spent != "" else "PB_UNUSED")
	if item.has("lot"):
		spent += "\n"+tr("PB_LOT_PLAN") % lot_names(item.lot)
	h.label(Rect2(658,432,560,94),spent,20 if item.has("lot") else 22,h.MUTED)
	var earned := {}
	var percent := Stages.report(r,earned)
	h.label(Rect2(296,574,930,50),tr("PB_PROGRESS") % percent+"   ·   "+stage_label(r.method,item,earned),20 if item.has("owner") else 22,h.GOLD).name = "Stages"
	h.label(Rect2(296,624,930,54),tr("PB_RANGE") % [h.city._time(entry.start),h.city._time(entry.finish)],23)
