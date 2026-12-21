extends RefCounted

const Stock = preload("res://meta/delivery.gd")
var token := {}
var expected := {}
var action := ""
var item := ""
var offer := {}
var message := ""


func open(h: Control) -> void:
	if not h.state.has("delivery"):
		var status := ProfileService.change(["stock","open"],ProfileService.slots.store.token())
		if status != OK:
			h.city.notice = tr("CITY_RETRY")
			h.draw_page()
			return
	message = ""
	h._go("Delivery")


func _ask(h: Control, op: String, id: String) -> void:
	if h.page != "Delivery" or token != ProfileService.slots.store.token():
		message = tr("CITY_RETRY")
		h.draw_page()
		return
	action = op
	item = id
	expected = token
	offer = Stock.quote(h.state,op,id)
	h._go("TradeOffer")


func _commit(h: Control) -> void:
	if h.page != "TradeOffer" or offer.is_empty():
		return
	var status := ProfileService.change(["stock",action,item],expected)
	message = tr("CITY_DONE" if status == OK else "CITY_RETRY")
	offer = {}
	h._back()


func _name(key: String) -> String:
	return tr("CITY_"+key.to_upper())


func _details(h: Control) -> void:
	h.label(Rect2(40,167,1200,67),tr("ECHO_"+action.to_upper())+"  ·  "+_name(item),32,h.GOLD,true)
	var text := tr("ECHO_"+action.to_upper()+"_INFO")
	if action == "hold" and not offer.is_empty():
		text = text % [offer.price,offer.until-Stock.City.stock(h.state).closed]
	h.label(Rect2(96,238,1088,148),text,23)
	if offer.is_empty():
		h.label(Rect2(70,409,1140,120),tr("ECHO_DENIED"),23,h.GOLD)
		return
	h.label(Rect2(70,403,1140,80),tr("CITY_COST") % [offer.delta,offer.after],26,h.GOLD)
	h.button("Approve",Rect2(340,515,600,118),tr("HUB_CONFIRM"),_commit.bind(h),h.TEAL).disabled = h.running


func draw(h: Control) -> void:
	token = ProfileService.slots.store.token()
	if h.page == "TradeOffer":
		_details(h)
		return
	var d: Dictionary = h.state.delivery
	var count: int = Stock.City.stock(h.state).closed
	var hint := tr("ECHO_BATCH") % [d.cycle+1,3-count%3]
	if not Stock.City.present("Szczur",h.state.minute):
		hint = tr("ECHO_SHIFT")
	h.label(Rect2(40,129,1200,66),message if message != "" else hint,23,h.GOLD)
	for i in 3:
		var y := 210+i*155
		h.panel(Rect2(40,y,1200,142),h.INK)
		var held := i == 2
		if (held and d.held == "") or (not held and i >= d.items.size()):
			h.label(Rect2(60,y+8,1160,124),tr("ECHO_NO_HOLD" if held else "ECHO_SOLD"),22,h.MUTED)
			continue
		var id: String = d.held if held else d.items[i]
		var line := _name(id)
		if held:
			line += "  ·  " + tr("ECHO_LEFT") % (3*d.until-count)
		var buy := "claim" if held else "buy"
		var second := "cancel" if held else "hold"
		var q := Stock.quote(h.state,buy,id)
		var fee := Stock.quote(h.state,second,id)
		var reason := tr("ECHO_DENIED") if q.is_empty() else tr("CITY_COST") % [q.delta,q.after]
		h.label(Rect2(60,y+6,558,60),line,25,h.GOLD,true)
		h.label(Rect2(60,y+65,558,66),reason,18)
		var label := tr("ECHO_"+second.to_upper())
		if not held and not fee.is_empty():
			label += "  ·  %d" % -fee.delta
		h.button("Buy%d" % i,Rect2(636,y+16,250,109),tr("ECHO_BUY"),_ask.bind(h,buy,id),h.TEAL,23).disabled = h.running or q.is_empty()
		h.button("CancelHold" if held else "Hold%d" % i,Rect2(902,y+16,312,109),label,_ask.bind(h,second,id),h.RED,22).disabled = h.running or fee.is_empty()
