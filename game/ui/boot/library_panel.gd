extends RefCounted

const Library = preload("res://meta/city_library.gd")
const Data = Library.Data
const Workshop = preload("res://data/workshop.gd")
var discreet := false
var yard := false
var echo_id := ""
var item := ""
var notice := ""


func _t(key: String) -> String:
	return tr("LIB_"+key.to_upper())


func locked(s: Dictionary) -> bool:
	return s.profile.reputation < 100 and Library.status(s,"job") != "active"


func open(h: Control, bath: bool, source := "") -> void:
	if not Library.City.allowed(h.state):
		return
	discreet = bath
	echo_id = source
	notice = ""
	yard = h.run != null and h.run.panel().courtyard
	if source != "":
		yard = h.state.echoes[source].yard
	elif bath and Library.status(h.state,"job") == "active":
		yard = h.state.library.job.yard
	h._go("Catalogue")


func _place(site: bool) -> String:
	return tr("LOG_YARD" if site else "LOG_CASTLE")


func _switch(h: Control) -> void:
	yard = not yard
	notice = ""
	h.draw_page()


func _select(h: Control, key: String) -> void:
	if h.page != "Catalogue" or not Library.City.allowed(h.state):
		return
	item = key
	notice = ""
	h._go("Entry")


func draw(h: Control) -> void:
	if h.page == "Dates":
		_dates(h)
	elif h.page == "Entry":
		_detail(h)
	else:
		_catalogue(h)


func _catalogue(h: Control) -> void:
	var s: Dictionary = h.state
	var heading := _t("bath" if discreet else "reading")
	if discreet and locked(s):
		heading = _t("gate")
	if notice != "":
		heading = notice
	h.label(Rect2(40,135,1190,82),heading,24,h.GOLD)
	var keys: Array = Data.PRIVATE if discreet else Data.PUBLIC
	for i in keys.size():
		var key: String = keys[i]
		var label := _t(key)
		var status := Library.status(s,key,yard)
		if status != "":
			label += "  ·  "+_t(status)
		var btn: Button = h.button(key,Rect2(44+600*(i%2),225+116*(i/2),584,104),label,_select.bind(h,key),h.INK,23)
		if discreet:
			btn.disabled = (locked(s) and status == "") or (key == "brief" and Library.status(s,"job") != "active")
		elif key == "archive":
			btn.disabled = not Library.archive(s)
			if btn.disabled:
				btn.text = _t("archive_gate")
				btn.accessibility_name = btn.text
	h.button("Site",Rect2(44,586,584,100),_place(yard)+"  ↔",_switch.bind(h),h.TEAL,24).disabled = echo_id != ""
	h.button("Dates",Rect2(644,586,584,100),_t("dates"),h._go.bind("Dates"),h.RED,23)


func _recipes(h: Control) -> String:
	var lines := PackedStringArray()
	for id: String in Workshop.RECIPES:
		var recipe: Dictionary = Workshop.RECIPES[id]
		lines.append(_t("formula") % [h._t(id),h._t(recipe.material),recipe.fee])
	return "\n".join(lines)


func _retry(h: Control) -> String:
	var window := Library.retry_window(h.state)
	if window.is_empty():
		return ""
	return _t("retry") % [h.city._time(window.dawn),h.city._time(window.opening)]


func _detail(h: Control) -> void:
	var s: Dictionary = h.state
	var expected := ProfileService.slots.store.token()
	var request := {}
	var key := item
	var row := Library.card(s,item,yard)
	var status := Library.status(s,item,yard)
	var site: bool = row.get("yard",yard)
	var text := _t(item+"_text")
	var summary := ""
	var q := Library.quote(s,item,yard)
	if item == "chronicle":
		h.button("Shelf",Rect2(380,563,520,112),tr("ST_BOOKS"),h.study.open.bind(h,1),h.TEAL,24).disabled = h.running
	elif item == "recipes":
		text += "\n"+_recipes(h)
		h.button("Workshop",Rect2(380,563,520,112),tr("HUB_WORKSHOP"),h._go.bind("Recipes"),h.TEAL,24)
	elif item == "MAP":
		text += "\n"+tr("REC_MAP_DETAIL")
		if h.run != null and echo_id.is_empty() and h.run.panel().courtyard == yard:
			request = h.run.offer("MAP")
			if request.allowed:
				q = {"delta":-request.price,"until":h.run.panel().deadline}
			elif "MAP" in h.run.slots.store.data.state.recon.owned:
				summary = _t("owned")+"  ·  "+tr("CITY_DEADLINE") % h.city._time(h.run.panel().deadline)
		if q.is_empty() and summary.is_empty():
			summary = _t("no_map")
	elif item == "brief":
		if Library.status(s,"job") != "active":
			text = _t("expired")
		else:
			site = s.library.job.yard
			summary = _t("until") % h.city._time(s.library.job.until)
			h.button("Board",Rect2(380,563,520,112),tr("HUB_OFFERS"),h._go.bind("Offers"),h.TEAL,24)
	elif item == "archive" and not Library.archive(s):
		text = _t("archive_gate")
	if not row.is_empty():
		summary = _t("receipt") % [_t(status),h.city._time(row.at),row.paid]
		if row.until:
			summary += "\n"+_t("until") % h.city._time(row.until)
		if item in ["history","rumour"]:
			text += "\n"+_t(item+("_yard" if site else "_castle"))
		if item == "loan" and status == "active":
			text += "\n"+_t("loan_read")
			key = "return"
			q = Library.quote(s,key,yard)
	if not q.is_empty():
		site = row.yard if key == "return" else yard
		var balance: int = h.run.panel().gold if item == "MAP" else s.profile.gold
		summary = tr("CITY_COST_M1" if item == "MAP" else "CITY_COST") % [q.delta,balance+q.delta]
		if key == "return":
			summary += "\n"+_t("until") % h.city._time(row.until)
		elif q.until:
			summary += "\n"+_t("until") % h.city._time(q.until)
		var caption: String = _t("return") if key == "return" else h._t("Confirm")
		var box := Rect2(380,563,520,112)
		if item == "loan":
			box.position.x = 700 if key == "return" else 60
		h.button("Accept",box,caption,_commit.bind(h,key,expected,request),h.TEAL,25).disabled = h.running
	elif item == "job" and not Library.retry_window(s).is_empty():
		summary = _t("failed")+"\n"+_retry(h)
	elif item in Data.ITEMS and status in ["","expired","failed","returned"]:
		summary += "\n"+_t("unavailable")
	if notice != "":
		summary = notice+"\n"+summary
	h.label(Rect2(54,149,1172,74),_t(item)+"  ·  "+_place(site),32,h.GOLD,true)
	h.label(Rect2(80,228,1120,176),text,24).name = "Detail"
	h.label(Rect2(52,407,1176,144),summary,23,h.GOLD).name = "Terms"


func _commit(h: Control, key: String, token: Dictionary, offer: Dictionary) -> void:
	if h.page != "Entry" or h.running or not h.is_visible_in_tree() or token != h.city.source:
		return
	var result := ERR_BUSY
	if key == "MAP":
		if echo_id.is_empty() and h.run != null and h.run == ProfileService.recon and token == ProfileService.slots.store.token() \
				and Library.City.allowed(h.state) and h.run.panel().courtyard == yard:
			result = h.run.confirm(offer)
	else:
		result = ProfileService.change(["library",key,yard],token)
	notice = "" if result == OK else tr("CITY_RETRY")
	if result == OK and key in ["MAP","return"]:
		h._back()
	else:
		h.draw_page()


func _dates(h: Control) -> void:
	var s: Dictionary = h.state
	h.label(Rect2(32,138,1216,60),_t("hours"),24,h.GOLD)
	for i in Data.CONTACTS.size():
		var who: String = Data.CONTACTS.keys()[i]
		var hours: Array = Data.CONTACTS[who]
		var line := "%s  ·  %02d–%02d  ·  " % [who,hours[0]/60,hours[1]/60]
		line += tr("CITY_HERE") if Library.present(s,who) else h.city._time(Library.next_open(s,who))
		h.label(Rect2(38+604*(i%2),204+65*(i/2),598,60),line,21)
	var lines := PackedStringArray()
	var retry := _retry(h)
	if retry != "":
		lines.append(retry)
	if ProfileService.Player.Contract.active(s):
		lines.append(tr("K4_TITLE")+"  ·  "+h.city._time(s.contract.deadline))
	for key in ["loan","job","rumour","rumour_yard"]:
		var type := str(key).get_slice("_",0)
		var row := Library.card(s,type,key == "rumour_yard")
		if row.is_empty() or Library.status(s,type,row.yard) != "active":
			continue
		var line: String = _t(type)+"  ·  "+_place(row.yard)+"  ·  "+h.city._time(row.until)
		if s.minute + Library.World.DAY >= row.until:
			line += "  ·  "+_t("collision")
		lines.append(line)
	h.label(Rect2(40,346,1200,248),"\n".join(lines) if not lines.is_empty() else _t("empty"),22,h.GOLD).name = "Terms"
	h.button("Calendar",Rect2(390,595,500,98),tr("CITY_CALENDAR"),h._go.bind("Calendar"),h.TEAL,22)
