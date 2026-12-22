extends RefCounted

const City = preload("res://meta/city.gd")
const Data = City.Data
const World = City.World
const Map = preload("ravengrad.gd")
var place := ""
var key := ""
var source := {}
var expected := {}
var request := {}
var quote := {}
var notice := ""
var index := 0
var operation := ""


func _t(id: String) -> String:
	return tr("CITY_" + id.to_upper())


func _time(minute: int) -> String:
	var d := World.at(minute)
	return _t("date") % [d.day,d.clock/60,d.clock%60]


func _go(h: Control, target: String) -> void:
	notice = ""
	if target in ["library","private"]:
		h.library.open(h,target == "private")
		return
	place = target
	h._go("Calendar" if target == "calendar" else "District")


func draw(h: Control) -> void:
	source = ProfileService.slots.store.token()
	var s: Dictionary = h.state
	h.panel(Rect2(8,8,1264,704),Color("0c1519f9"))
	h.button("Back",Rect2(24,22,207,100),tr("HERO_BACK"),h._back)
	if not City.allowed(s):
		h.label(Rect2(250,220,780,180),tr("HERO_TITLE"),36)
		return
	var title: String = h._t("Ravengrad") if h.page == "City" else _t(place)
	if h.page == "History" or (h.page == "Checkout" and key == "bribe"):
		title = _t("hall")
	if h.page == "Checkout" and key == "FILE":
		title = _t("inn")
	if h.page in ["Catalogue","Entry"]:
		title = _t("private" if h.library.discreet else "library")
	if h.page == "Dates":
		title = _t("calendar")
	if h.page in ["Delivery","TradeOffer"]:
		title = _t("delivery")
	if h.page in ["Calendar","Schedule"]:
		title = _t(h.page)
	var city: bool = h.page == "City"
	var x := 244 if city else 240
	var width := 320 if city else 458
	var right := 564 if city else 698
	var space := 424 if city else 545
	h.label(Rect2(x,15,width,68),title,38,h.GOLD,true)
	h.label(Rect2(x,78,width,44),_time(s.minute) + "  ·  " + _t(World.at(s.minute).city),21)
	h.label(Rect2(right,20,space,48),_t("balance") % [s.profile.gold,s.profile.reputation,s.profile.heat],21,h.GOLD)
	h.label(Rect2(right,73,space,46),_t("condition") % [s.fatigue,_t("fed" if City.stock(s).meal else "hungry")],20,h.MUTED)
	match h.page:
		"Delivery","TradeOffer": h.delivery.draw(h)
		"Catalogue","Entry","Dates": h.library.draw(h)
		"City": _map(h)
		"District": _district(h)
		"Calendar": _calendar(h)
		"Checkout": _checkout(h)
		"Tools": _tools(h)
		"History": _history(h)
		"Schedule": _schedule(h)


func _map(h: Control) -> void:
	var art := Map.new()
	art.private_locked = h.library.locked(h.state)
	art.modulate = Color("c6d3ea") if World.at(h.state.minute).city in ["night","late_night"] else Color.WHITE
	h.sheet.add_child(art)
	for id: String in Data.PLACES:
		var locked := id == "private" and art.private_locked
		var box := art.target(id)
		var btn: Button = h.button(id,box,"",_go.bind(h,id))
		btn.accessibility_name = _t(id)
		for state in ["normal","hover","pressed"]:
			var fill: Color = h.INK if locked else Color("102324")
			if state != "normal":
				fill = h.TEAL
			var style := StyleBoxFlat.new()
			style.bg_color = fill
			style.set_corner_radius_all(8)
			style.set_border_width_all(2)
			style.border_color = h.MUTED if locked else h.GOLD
			style.shadow_size = 5
			style.shadow_color = Color("090804de")
			style.expand_margin_bottom = -52
			btn.add_theme_stylebox_override(state,style)
		var offset := 28 if locked else 0
		h.label(Rect2(box.position+Vector2(offset,0),Vector2(box.size.x-offset,50)),_t(id),24,h.PAPER,true)
		if locked:
			var lock := TextureRect.new()
			lock.texture = h.icons.get_icon("U16")
			lock.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
			lock.position = Vector2(9,8)
			lock.size = Vector2(34,34)
			btn.add_child(lock)
	h.button("calendar",Rect2(1000,22,256,100),_t("calendar"),_go.bind(h,"calendar"),h.RED,23)


func _contact(s: Dictionary, op: String) -> String:
	if not Data.CONTACTS.has(op):
		return ""
	var name: String = Data.CONTACTS[op]
	if City.present(name,s.minute):
		return "%s  ·  T %d" % [name,s.hero.trust.get(name,0)]
	return _t("closed" if op in Data.PERSONAL else "deputy") % [name,Data.SHIFTS[name][0]/60]


func _district(h: Control) -> void:
	var s: Dictionary = h.state
	var hint := _t(place+"_hint")
	if place in ["inn","alley"]:
		for who: String in (["Borys","Wiktor"] if place == "inn" else ["Miedzianek"]):
			if not City.present(who,s.minute):
				continue
			for story: String in s.get("echoes",{}):
				if preload("res://meta/echoes.gd").remembers(s,story,who,s.minute):
					hint = tr("ECHO_GREETING") % [who,tr("LOG_YARD" if s.echoes[story].yard else "LOG_CASTLE")]
					break
	if place == "hall":
		hint += "  ·  " + _t("fee") % (30*s.profile.level)
	if place == "market":
		hint += "  ·  " + _market(s)
	h.label(Rect2(46,125,1188,88),notice if notice != "" else hint,23,h.GOLD)
	var actions: Array = Data.ACTIONS[place]
	for i in actions.size():
		var op: String = actions[i]
		var box := Rect2(46+608*(i%2),228+153*(i/2),578,132)
		var caption := _t(Data.MARKET.get(op,op))
		var contact := _contact(s,op)
		var q := City.offer(s,op)
		if not q.is_empty():
			caption += "   ·   %d" % q.delta
		if op in ["potion","herbs"] and s.profile.reputation < 100:
			contact = _t("rep")
		var btn: Button = h.button(op,box,caption+("\n"+contact if contact != "" else ""),_select.bind(h,op),h.INK,24)
		btn.disabled = h.running and op not in ["history","calendar"]


func _select(h: Control, op: String) -> void:
	notice = ""
	match op:
		"delivery": h.delivery.open(h)
		"echoes": h._go("Echoes")
		"skills": h._route("Skills")
		"board": h._go("Offers")
		"calendar": h._go("Calendar")
		"history": h._go("History")
		"repair","sell":
			operation = op
			index = 0
			h._go("Tools")
		_: _ask(h,op)


func _ask(h: Control, op: String, echo_id := "") -> void:
	if not h.is_visible_in_tree() or source != ProfileService.slots.store.token():
		notice = _t("retry")
		h.draw_page()
		return
	key = op
	notice = ""
	request = {}
	expected = source
	quote = City.offer(h.state,op)
	if op in ["RUMOUR","FILE"]:
		if h.run != null:
			request = h.run.offer(op,echo_id)
		if request.get("allowed",false):
			quote = {"delta":-request.price,"after":h.run.panel().gold-request.price}
	h._go("Checkout")


func _checkout(h: Control) -> void:
	var op := key.get_slice(":",0)
	var title: String = Data.MARKET.get(op,op)
	var s: Dictionary = h.state
	var info := op in ["RUMOUR","FILE"]
	var detail := tr("REC_"+op+"_DETAIL") if info else _t(title+"_detail")
	if op == "RUMOUR":
		detail = detail % request.hours if request.has("hours") else ""
	if op in ["repair","sell"]:
		detail += "  ·  #" + key.get_slice(":",1)
	if op in ["potion","herbs"] and s.profile.reputation < 100:
		detail = _t("rep")
	h.label(Rect2(66,142,1148,75),_t(title)+"   "+_contact(s,op),29,h.GOLD,true)
	h.label(Rect2(80,219,1120,102),detail,24)
	if quote.is_empty():
		h.label(Rect2(100,359,1080,150),_t("no_info" if info else "unavailable"),25,h.MUTED)
		return
	var summary := _t("cost_m1" if info else "cost") % [quote.delta,quote.after]
	if not info and quote.until != s.minute:
		summary += "\n" + _t("until") % [_time(quote.until),quote.until-s.minute,quote.fatigue]
	if info:
		summary += "\n" + _t("deadline") % _time(h.run.panel().deadline)
	h.label(Rect2(40,331,1200,154),summary,26,h.GOLD)
	h.button("Accept",Rect2(330,516,620,128),h._t("Confirm"),_commit.bind(h),h.TEAL).disabled = h.running


func _commit(h: Control) -> void:
	if h.page != "Checkout" or quote.is_empty():
		return
	var result := ERR_BUSY
	if ProfileService.slots.store.token() == expected and not h.running:
		if request.is_empty():
			result = ProfileService.change(["city",key],expected)
		elif h.run != null and h.run == ProfileService.recon and City.allowed(h.state):
			result = h.run.confirm(request)
	quote = {}
	notice = _t("done" if result == OK else "retry")
	h._back()
	if h.page == "Tools" and result == OK:
		h._back()


func _move(h: Control, amount: int) -> void:
	index += amount
	h.draw_page()


func _tools(h: Control) -> void:
	var g := City.Economy.stock(h.state)
	var ids: Array = g.tools.keys()
	if ids.is_empty():
		h.label(Rect2(80,215,1120,180),_t("unavailable"),25)
		return
	index = posmod(index,ids.size())
	var id: String = ids[index]
	var tool: Dictionary = g.tools[id]
	var op := operation+":"+id
	var q := City.offer(h.state,op)
	h.label(Rect2(260,189,760,106),_t(tool.kind)+"  #"+id+"  ·  %d/100" % tool.hp,32,h.GOLD,true)
	h.button("Prev",Rect2(70,208,165,117),"‹",_move.bind(h,-1))
	h.button("Next",Rect2(1045,208,165,117),"›",_move.bind(h,1))
	h.label(Rect2(105,330,1070,112),_t("protected") if q.is_empty() else _t("cost") % [q.delta,q.after],24)
	h.button("Trade",Rect2(360,488,560,120),_t(operation),_ask.bind(h,op),h.TEAL).disabled = q.is_empty() or h.running


func _market(s: Dictionary) -> String:
	var c := City.stock(s)
	if City.market(s):
		return _t("fair")
	if c.market > World.at(s.minute).day:
		return _t("tomorrow")
	return _t("remaining") % (5-c.closed%5)


func _calendar(h: Control) -> void:
	var s: Dictionary = h.state
	var first: int = World.at(s.minute).day
	h.label(Rect2(40,139,698,70),_market(s),23,h.GOLD)
	for i in 7:
		var day: int = first+i
		var events := PackedStringArray()
		for event: Array in World.EVENTS:
			if day % event[1] == 0:
				events.append(_t(event[0])+" %02d–%02d" % [(5+event[2]/60)%24,(5+event[3]/60)%24])
		if City.stock(s).market == day:
			events.append(_t("fair"))
		var line := "%d  ·  " % day + (", ".join(events) if not events.is_empty() else "—")
		h.label(Rect2(36,199+56*i,714,56),line,18,h.PAPER if i else h.GOLD)
	h.button("Dates",Rect2(374,598,340,98),tr("LIB_DATES"),h._go.bind("Dates"),h.TEAL,22)
	h.button("Schedule",Rect2(36,598,324,98),_t("schedule"),h._go.bind("Schedule"),h.RED,24)
	for i in 5:
		var hour: int = Data.HOURS[i]
		var btn: Button = h.button("Wait%d" % i,Rect2(775,153+108*i,456,98),_t("to") % (hour/60),_ask.bind(h,"wait:"+str(hour)),h.TEAL,23)
		btn.disabled = h.running or World.at(s.minute).clock == hour


func _history(h: Control) -> void:
	var rows: Array = City.stock(h.state).history
	if rows.is_empty():
		h.label(Rect2(150,210,980,240),_t("empty"),25)
	for i in rows.size():
		var r: Array = rows[i]
		h.label(Rect2(40+605*(i/10),153+52*(i%10),582,50),_time(r[0])+"  ·  H %d → %d  ·  −%d" % [r[1],maxi(0,r[1]-20),r[2]],20)


func _schedule(h: Control) -> void:
	var deadline: String = tr("HUB_EMPTY")
	if City.Contract.active(h.state):
		deadline = tr("K4_TITLE")+"  ·  "+_time(h.state.contract.deadline)
	elif h.run != null and not h._closed_contract():
		deadline = _t("deadline") % _time(h.run.panel().deadline)
	h.label(Rect2(40,137,1200,68),deadline,24,h.GOLD).name = "Deadline"
	var names := Data.SHIFTS.keys()
	for i in names.size():
		var who: String = names[i]
		var open := City.present(who,h.state.minute)
		var hours: Array = Data.SHIFTS[who]
		var caption := "%s  ·  %02d–%02d  ·  %s" % [who,hours[0]/60,hours[1]/60,_t("here" if open else "away")]
		var box := Rect2(36+602*(i/6),218+76*(i%6),598,72)
		h.label(box,caption,22,h.PAPER if open else h.MUTED).name = who
