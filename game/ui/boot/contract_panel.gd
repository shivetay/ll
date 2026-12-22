extends RefCounted

const Contract = preload("res://meta/contract.gd")
var notice := ""
var revision := 0


func _t(key: String) -> String:
	return tr("K4_"+key.to_upper())


func card(h: Control) -> void:
	h.label(Rect2(36,134,338,62),_t(h.state.get("contract",{}).get("status","offer")),23,h.GOLD)
	h.button("K4",Rect2(38,208,334,116),_t("title"),h._go.bind("Contract"),h.TEAL,24)
	h.label(Rect2(36,334,338,76),"K4  ·  60 h  ·  Helena",22)


func hugo(h: Control) -> String:
	if ProfileService.Player.Library.status(h.state,"job") != "active":
		return ""
	var until: int = h.state.library.job.until
	var text := _t("hugo") % h.city._time(until)
	if h.state.minute + 1440 >= until:
		text += "  ·  "+_t("late")
	return text


func draw(h: Control) -> void:
	revision += 1
	var s: Dictionary = h.state
	var c: Dictionary = s.get("contract",{})
	var active := Contract.active(s)
	var due: int = c.get("deadline",s.minute+Contract.TERMS.minutes)
	var status: String = c.get("status","offer")
	var token := ProfileService.slots.store.token()
	h.panel(Rect2(18,16,1244,688),Color("10191cf5"))
	h.label(Rect2(44,30,1192,74),_t("title")+"  ·  K4  ·  "+_t(status),36,h.GOLD,true)
	h.label(Rect2(44,102,1192,54),_t("client"),25)
	var date: String = h.city._time(due) if due <= Contract.World.MAX_MINUTE else "—"
	h.label(Rect2(44,158,586,62),_t("due") % date,23,h.GOLD)
	h.label(Rect2(640,158,596,62),hugo(h),21,h.GOLD)
	h.label(Rect2(44,225,586,140),_t("goals"),23)
	var details := _t("terms")
	if active:
		details = _t("budget") % [Contract.weight(c),Contract.slack(s)]
		if c.scout >= 0:
			details += "\n"+_t("hours" if ProfileService.Signature.survey(s) else "stale")
	elif not c.is_empty():
		details = _t("receipt") % [Contract.weight(c),h.city._time(c.closed)]
	h.label(Rect2(640,225,596,140),details,23)
	var hint := _t("preview")
	var busy := ProfileService.main_occupied()
	if c.is_empty() and busy:
		hint = _t("occupied")
	elif h.page == "ReleaseKey":
		hint = _t("warning")
	elif h.page == "ScoutK4":
		hint = _t("cost")
	elif not active and not c.is_empty():
		hint = _t("closed")
		var bill: Dictionary = s.get("billing",{}).get("entries",{}).get(c.id,{})
		if not bill.is_empty():
			hint = tr("BILL_END") % [bill.after[1]-bill.before[1],bill.before[2],bill.after[2],bill.before[3],bill.after[3]]
			if bill.get("losses",0) >= 2:
				hint += "\n" + tr("STORM_COPY")
	if h.page == "Contract" and not c.is_empty():
		if active:
			hint = _t("choose")
			if s.has("k4"):
				var place := tr("PLAN_COURTYARD" if s.k4.yard else "PLAN_SIMPLE")
				hint = _t(ProfileService.Signature.stage(s)) % [place,s.k4.vigilance]
			if Contract.slack(s) < 0:
				hint = _t("late")
		h.signature.actions(h,revision)
		h.label(Rect2(48,360,1184,62),notice if notice != "" else hint,21,h.GOLD)
	else:
		h.label(Rect2(68,380,1144,144),notice if notice != "" else hint,23,h.GOLD)
	notice = ""
	var left := Rect2(46,556,360,114)
	var mid := Rect2(460,556,360,114)
	var right := Rect2(874,556,360,114)
	if c.is_empty():
		h.button("Decline",left,_t("decline"),h._back)
		h.button("Accept",right,_t("accept"),_change.bind(h,"accept",Contract.TERMS.version,token,h.page,revision),h.TEAL).disabled = busy or h.running or due > Contract.World.MAX_MINUTE
		return
	h.button("Back",left,tr("HERO_BACK"),h._back)
	if not active:
		return
	if h.page == "Contract":
		h.button("Scout",mid,_t("scout"),h._go.bind("ScoutK4"),h.TEAL).disabled = h.running or c.scout >= 0 or Contract.slack(s) < 720 or not c.proofs.is_empty()
		h.button("Abandon",right,_t("abandon"),h._go.bind("ReleaseKey"),h.RED).disabled = h.running
	else:
		var op := "abandon" if h.page == "ReleaseKey" else "scout"
		## Drugie dotknięcie w tym samym miejscu nie zatwierdza operacji.
		var box := right if op == "scout" else mid
		var confirm := _change.bind(h,op,c.id,token,h.page,revision)
		h.button("Confirm",box,_t("confirm"),confirm,h.RED).disabled = h.running


func _change(h: Control, op: String, id: String, token: Dictionary, page: String, generation: int) -> void:
	if generation != revision or h.page != page or h.running or not h.is_visible_in_tree():
		return
	if ProfileService.change(["contract",op,id],token) != OK:
		notice = tr("CITY_RETRY")
	if h.page in ["ReleaseKey","ScoutK4"]:
		h._back()
	else:
		h.draw_page()
