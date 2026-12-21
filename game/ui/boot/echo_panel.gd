extends RefCounted

const Echo = preload("res://meta/echoes.gd")
const City = Echo.City
const World = City.World
var id := ""
var days := 1
var token := {}
var message := ""


static func tier(alert: int) -> String:
	return TranslationServer.translate("ECHO_TIER%d" % mini(3,alert/25))


static func lines(data: Dictionary) -> Array:
	var result := []
	for value: int in [data.then.alert,data.current,data.forecast]:
		result.append("C %d  ·  %s" % [value,tier(value)])
	return result


func _day(h: Control, change: int) -> void:
	days = clampi(days+change,1,7)
	h.draw_page()


func _tell(h: Control, who: String) -> void:
	if h.page != "Contacts":
		return
	var status := ProfileService.change(["tell",id,who],token)
	message = tr("ECHO_TOLD") if status == OK else tr("CITY_RETRY")
	h.draw_page()


func _contacts(h: Control) -> void:
	var s: Dictionary = h.state
	h.label(Rect2(42,148,1196,83),tr("ECHO_CONTACTS_INFO") if message == "" else message,22,h.GOLD)
	for i in Echo.PEOPLE.size():
		var who: String = Echo.PEOPLE[i]
		var present := City.present(who,s.minute)
		var people: Dictionary = s.echoes[id].people
		var text := tr("ECHO_READY")
		if not present:
			text = tr("ECHO_ABSENT") % (City.Data.SHIFTS[who][0]/60)
		elif people.has(who):
			var remaining: int = people[who]+Echo.MEMORY-s.minute
			text = tr("ECHO_REMEMBER") % remaining if remaining > 0 else tr("ECHO_FORGOT")
		elif Echo.remembers(s,id,who,s.minute):
			text = tr("ECHO_RUMOUR") % s.echoes[id].rumours[who]
		var y := 250+i*144
		h.label(Rect2(56,y,788,114),who+"  ·  "+text,23)
		h.button(who,Rect2(868,y,344,114),tr("ECHO_TALK"),_tell.bind(h,who),h.TEAL,23).disabled = h.running or not present or people.has(who)


func _chances(h: Control) -> void:
	var s: Dictionary = h.state
	var world := World.at(s.minute)
	var active := World.city_events(s.minute)
	var fair: String = h.city._market(s)
	for event: String in active:
		fair += "  ·  "+tr("CITY_"+event.to_upper())
	h.label(Rect2(45,133,1190,64),fair,22,h.GOLD)
	var facts := tr("CITY_NO_INFO")
	var can_buy := false
	var resume := false
	if h.run != null and not h.running:
		var q: Dictionary = h.run.offer("FILE")
		can_buy = q.allowed
		if can_buy:
			facts = tr("ECHO_FACT") % q.price
		var visits: Dictionary = h.run.slots.store.data.visits
		var panel: Dictionary = h.run.panel()
		resume = (visits.get("id") == id and h.run.complete() and s.echoes[id].contract == "ACTIVE") or h.run.slots.store.data.state.get("parent_visit") == id
		resume = resume and panel.now+1440 <= panel.deadline
	var heat: int = s.profile.heat
	var after := maxi(0,heat-20)
	var fee: int = 30*s.profile.level
	var reduced := mini(3,heat/25) > mini(3,after/25)
	var can_pay: bool = reduced and City.present("Bernard",s.minute) and s.profile.gold >= fee
	var reason := tr("ECHO_FEE") % [heat,after,fee] if reduced else tr("ECHO_SAME")
	if reduced and not can_pay:
		reason += "  ·  "+tr("ECHO_CLOSED")
	var rows := [
		["News",facts,tr("CITY_FILE"),h.city._ask.bind(h,"FILE"),can_buy],
		["Office",reason,tr("CITY_BRIBE") if can_pay else tr("CITY_HISTORY"),h.city._ask.bind(h,"bribe") if can_pay else h._go.bind("History"),true],
		["Return",tr("ECHO_RETURN" if resume else "ECHO_HISTORY"),tr("HUB_TABLE") if resume else tr("ECHO_ARCHIVE"),h._route.bind("Table" if resume else "Reports"),h.run != null],
		["Fair",tr("ECHO_DATE") % world.day,tr("CITY_CALENDAR"),h._go.bind("Calendar"),true]]
	for i in rows.size():
		var row: Array = rows[i]
		h.label(Rect2(50,207+i*122,737,108),row[1],20)
		h.button(row[0],Rect2(812,207+i*122,398,108),row[2],row[3],h.TEAL,21).disabled = h.running or not row[4]


func _shift(h: Control, ids: Array, change: int) -> void:
	id = ids[posmod(ids.find(id)+change,ids.size())]
	message = ""
	h.draw_page()


func draw(h: Control) -> void:
	token = ProfileService.slots.store.token()
	h.city.source = token
	var s: Dictionary = h.state
	var ids: Array = s.get("echoes",{}).keys()
	ids.sort_custom(func(a: String,b: String) -> bool:
		return s.echoes[a].at < s.echoes[b].at if s.echoes[a].at != s.echoes[b].at else a.naturalnocasecmp_to(b) < 0
	)
	h.panel(Rect2(8,8,1264,704),Color("10191cf8"))
	h.button("Back",Rect2(28,24,202,97),tr("HERO_BACK"),h._back)
	h.label(Rect2(240,26,800,88),tr("ECHO_"+h.page.to_upper()),36,h.GOLD,true)
	if ids.is_empty():
		h.label(Rect2(100,250,1080,180),tr("ECHO_EMPTY"),26)
		return
	if id not in ids:
		id = ids.back()
	if h.page == "Contacts":
		_contacts(h)
		return
	if h.page == "Chances":
		_chances(h)
		return
	var view := Echo.snapshot(s,id,days)
	var e: Dictionary = view.then
	var place := tr("LOG_YARD" if e.yard else "LOG_CASTLE")
	var heading := "%s  ·  %s  ·  %s  ·  %s" % [place,tr("LOG_"+e.result),tr("LOG_"+view.contract),h.city._time(e.at)]
	h.label(Rect2(38,128,1204,62),heading,24,h.GOLD)
	var labels := lines(view)
	var titles := [tr("ECHO_THEN"),tr("ECHO_NOW"),tr("ECHO_FORECAST") % days]
	for i in 3:
		var x := 40+406*i
		h.panel(Rect2(x,198,386,193),h.INK)
		h.label(Rect2(x+6,201,374,60),titles[i],25,h.GOLD,true)
		h.label(Rect2(x+6,262,374,54),labels[i],23)
		h.label(Rect2(x+6,318,374,54),"H %d" % (e.heat if i == 0 else view.heat),22,h.MUTED)
	h.button("Forecast",Rect2(40,408,176,98),"− 1",_day.bind(h,-1)).disabled = days == 1
	var preview := tr("ECHO_PREVIEW") % h.city._time(view.future)
	if view.contract == "ACTIVE" and view.forecast >= 25:
		preview += "\n"+tr("ECHO_INSPECTION") % preload("res://sim/ai/visit_security.gd").cadence(view.forecast)
	h.label(Rect2(230,399,820,135),preview,20,h.MUTED)
	h.button("NextDay",Rect2(1064,408,176,98),"+ 1",_day.bind(h,1)).disabled = days == 7
	h.button("Older",Rect2(40,555,200,112),"‹  %d/%d" % [ids.find(id)+1,ids.size()],_shift.bind(h,ids,-1)).disabled = ids.size()==1
	h.button("Contacts",Rect2(254,555,369,112),tr("ECHO_CONTACTS"),_open.bind(h,"Contacts"),h.TEAL,23).disabled = not City.allowed(s) or h.running
	h.button("Chances",Rect2(637,555,369,112),tr("ECHO_CHANCES"),_open.bind(h,"Chances"),h.TEAL,23).disabled = not City.allowed(s) or h.running
	h.button("Newer",Rect2(1020,555,220,112),"›",_shift.bind(h,ids,1)).disabled = ids.size()==1


func _open(h: Control, page: String) -> void:
	message = ""
	h._go(page)
