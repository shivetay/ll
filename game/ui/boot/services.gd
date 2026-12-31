extends "res://ui/player/sheet.gd"

signal navigate(target: String, path: int)
const Countdown = preload("countdown_panel.gd")
const Icons = preload("res://ui/art/icons.gd")
const World = preload("res://sim/time/world_time.gd")
const SAMPLES := ["SampleBoard","SampleRecon","SamplePlan","SampleReport","SampleRun"]
const ROOMS := ["Table","Info","Mail","Chest","Training","Workshop","Skills","City","Equipment"]
const ART := ["U19","U08","U13","A13","U20","A11","U11","U02","A08"]
const STOCK := ["bag","worn_boots","picks","workshop","boots","scarf","belt","parts","potions","notebook","gloves","herbs"]
const Run = preload("res://core/offline/recon_run.gd")
var theft := preload("offer_result.gd").new()
var offers := preload("player_board_panel.gd").new()
var recovery := preload("storm_panel.gd").new()
var signature := preload("signature_panel.gd").new()
var contract := preload("contract_panel.gd").new()
var study := preload("study_panel.gd").new()
var library := preload("library_panel.gd").new()
var echoes := preload("echo_panel.gd").new()
var delivery := preload("delivery_panel.gd").new()
var city := preload("city_panel.gd").new()
var shop := preload("workshop_panel.gd").new()
var page := "Home"
var sample_board: RefCounted
var _trail: Array[String] = []
var icons := Icons.new(true)
var state: Dictionary
var running := false
var run: Run


func _ready() -> void:
	if OS.is_debug_build() and ResourceLoader.exists("res://debug_board/panel.gd"):
		sample_board = load("res://debug_board/panel.gd").new()
	mount()
	draw_page()


func _process(delta: float) -> void:
	if sheet.has_node("VisitClock"):
		theft.tick(self)
		return
	signature.tick(self,delta)


func _notification(what: int) -> void:
	if signature == null:
		return
	if what in [NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_APPLICATION_FOCUS_OUT]:
		signature.flush()
	if signature.screen != null or (sheet != null and sheet.has_node("K4Clock")):
		return
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_visible_in_tree():
		_back()


func _back() -> void:
	if sheet.has_node("VisitClock"):
		return
	if page == "PlayerBoard" and offers.planner.open:
		if offers.planner.picker.mask >= 0:
			offers.planner.picker.reset()
		else:
			offers.planner.reset()
		draw_page()
		return
	if page == "Confirm":
		shop.command = []
	if _trail.is_empty():
		_route("Back")
	else:
		page = _trail.pop_back()
		if page == "PlayerBoard":
			if _board_available():
				offers.begin()
			else:
				page = "Home"
				_trail.clear()
		draw_page()


func _board_available() -> bool:
	if not ProfileService.is_ready or running:
		return false
	var current: Dictionary = ProfileService.slots.store.data.state
	return ProfileService.Player.City.allowed(current) and not ProfileService.Player.Contract.active(current) \
		and not ProfileService.main_occupied()


func _route(target: String, path := -1) -> void:
	if is_visible_in_tree():
		navigate.emit(target, path)


func _has_samples() -> bool:
	return sample_board != null and sample_board.available()


func _go(target: String) -> void:
	if ProfileService.slots.store.data.state.has("theft"):
		return
	if target in SAMPLES and (running or not _has_samples()):
		return
	if target == "SampleRecon":
		if page != "SampleBoard":
			return
		sample_board.recon.stage = sample_board.planner.resume(sample_board.current())
	if target == "SampleReport" and (page != "SamplePlan" or sample_board.planner.report(sample_board).is_empty()):
		return
	if target == "SampleRun" and (page != "SampleReport" or not sample_board.playback.begin(sample_board)):
		return
	if target == "SamplePlan" and page not in ["SampleRecon","SampleRun"]:
		return
	if target == "PlayerBoard":
		if not _board_available() and not ProfileService.Slots.Store.BoardRecord.active(state):
			return
		offers.begin()
	if target == "City" and not is_same(state.get("trained"),true):
		return
	## Przejście w obie strony między skrzynią i warsztatem nie tworzy pętli.
	if target in _trail:
		_trail.resize(_trail.find(target))
	elif page != target:
		_trail.append(page)
	page = target
	draw_page()


func _t(id: String) -> String:
	return tr("HUB_" + id.to_upper())


func unread() -> int:
	return run.unread() if run != null else 0


func _closed_contract() -> bool:
	return run != null and run.complete() and run.slots.store.data.visits.history.back().report.get("contract") != "ACTIVE"


func _summary() -> String:
	if ProfileService.Slots.Store.BoardRecord.active(state):
		var a: Dictionary = state.board.active
		return tr("PB_"+a.offer.family.to_upper())+"  ·  "+city._time(a.deadline)
	if ProfileService.Player.Contract.active(state):
		return tr("K4_TITLE")+"  ·  "+city._time(state.contract.deadline)
	if run == null:
		if ProfileService.recon_error != OK:
			return tr("BOOT_NEWER" if ProfileService.recon_error == ERR_UNAVAILABLE else "SCENARIO_INVALID")
		return _t("EMPTY")
	var info := run.panel()
	var place := tr("PLAN_COURTYARD" if info.courtyard else "PLAN_SIMPLE")
	if run.slots.store.data.state.has("storm"):
		place = tr("STORM_TITLE")+" · "+place
	if _closed_contract():
		return place + "  ·  " + tr("REC_FINISHED")
	var end := World.at(info.deadline)
	return _t("CONTRACT") % [place, end.day, end.clock / 60, end.clock % 60, info.gold]


func draw_page() -> void:
	# Dotyk może nadal przechodzić przez starą bramę lub przycisk raportu.
	# Pozostaw poprzedni ekran w drzewie do końca obsługi zdarzenia.
	if page in ["PlayerBoard","VisitReport"] or page in SAMPLES or sheet.has_meta("sample"):
		sheet.hide()
		sheet.queue_free()
		sheet = Control.new()
		sheet.size = Vector2(1280,720)
		if page in ["PlayerBoard","VisitReport"] or page in SAMPLES:
			sheet.set_meta("sample",true)
		add_child(sheet)
		_layout()
	else:
		for child in sheet.get_children():
			sheet.remove_child(child)
			child.queue_free()
	state = ProfileService.slots.store.data.state
	run = ProfileService.recon
	running = run != null and run.journey.counting()
	if state.has("theft"):
		theft.countdown(self)
		return
	if page == "VisitReport":
		theft.draw(self)
		return
	if ProfileService.Signature.pending(state):
		signature.countdown(self)
		return
	if page == "PlayerBoard":
		offers.draw(self)
		return
	if page in SAMPLES:
		if not running and _has_samples():
			sample_board.draw(self)
			return
		page = "Home"
		_trail.clear()
	if page in ["Contract","ReleaseKey","ScoutK4"]:
		contract.draw(self)
		return
	if page == "Storm":
		recovery.draw(self)
		return
	if page == "Study":
		study.draw(self)
		return
	if page in ["Echoes","Chances","Contacts"]:
		echoes.draw(self)
		return
	if page in ["Catalogue","Entry","Dates","Delivery","TradeOffer","City","District","Checkout","Calendar","History","Tools","Schedule"]:
		city.draw(self)
		return
	var p: Dictionary = state.profile
	var hero: Dictionary = state.get("hero", {})
	panel(Rect2(18,16,374,688), Color("10191cef"))
	panel(Rect2(406,16,856,688), Color("0d161bf5"))
	label(Rect2(34,36,342,80), hero.get("name", tr("REC_BACK")), 32, GOLD, true)
	if page == "Offers" and ProfileService.Player.City.allowed(state):
		contract.card(self)
	elif page == "Home" and not hero.is_empty() and state.fatigue > 0 and not running and not ProfileService.Player.Contract.active(state):
		label(Rect2(36,152,340,86),tr("STORM_FATIGUE") % state.fatigue,25,GOLD)
		button("Rest",Rect2(44,268,320,116),tr("STORM_REST"),recovery.rest.bind(self,ProfileService.slots.store.token()),TEAL,21)
	else:
		portrait(hero.get("look", 0))
	label(Rect2(32,432,346,64), tr("HERO_CURRENCY") % [p.gold,p.skill_points,p.reputation], 22, GOLD).name = "Wallet"
	label(Rect2(32,496,346,52), _t("UNREAD") % unread(), 20, MUTED)
	button("Back", Rect2(46,566,318,114), tr("HERO_BACK"), _back)
	if page == "Home" and _has_samples():
		label(Rect2(430,24,490,62),_t(page),40,GOLD,true)
		button("SampleBoard",Rect2(936,42,302,110),sample_board.text("TITLE"),
			_go.bind("SampleBoard"),TEAL,25).disabled = running
	else:
		label(Rect2(430,30,808,70), _t(page), 42, GOLD, true)
	match page:
		"Home": _home()
		"Chest", "Equipment": _stock()
		"Workshop", "Recipes", "Confirm", "Practice":
			if state.has("hero"):
				shop.draw(self)
			else:
				_stock()
		"Mail": _mail()
		"Offers": _offers()
		"Training": _training()


func _home() -> void:
	var summary_box := Rect2(430,86,490,88) if sheet.has_node("SampleBoard") else Rect2(437,100,794,70)
	label(summary_box, _summary(), 22)
	var trained := is_same(state.get("trained"), true)
	for i in ROOMS.size():
		var id: String = ROOMS[i]
		var locked := not trained and id in ["City","Equipment"]
		var text := _t(id)
		if id == "Mail" and unread() > 0:
			text += "  ·  %d" % unread()
		var box := Rect2(430 + (i % 3)*276,182 + int(i/3)*138,254,116)
		var btn := button(id, box, text, _select.bind(id), RED if i == 0 else INK, 24)
		btn.disabled = locked or (running and (id == "Skills" or (id == "Training" and not state.has("hero"))))
		btn.icon = icons.get_icon("U16" if locked else ART[i])
		btn.add_theme_constant_override("h_separation", 6)
	var help := recovery.visible_for(self)
	if help:
		button("Storm",Rect2(828,580,410,110),tr("STORM_TITLE"),recovery.open.bind(self),TEAL,25)
	var hint := "BUSY" if running else ("READY" if trained else "LOCKED")
	if trained and state.has("hero"):
		button("Study",Rect2(430,580,382,110),tr("ST_TITLE"),study.open.bind(self,0),TEAL,25).disabled = running
		if not help:
			label(Rect2(828,580,410,110),_t(hint),19,MUTED)
	elif not help:
		label(Rect2(430,598,806,80), _t(hint), 21, MUTED)
	if running:
		tick(run.journey.remaining(), run.slots.store.data.visits.duration_s)


func tick(left: int, total: int) -> void:
	if page == "Home":
		var btn: Button = sheet.get_node("Table")
		btn.icon = null
		Countdown.bar(btn, left, total)


func _select(id: String) -> void:
	match id:
		"Table":
			if ProfileService.Player.Contract.active(state):
				_go("Contract")
			elif ProfileService.Slots.Store.BoardRecord.active(state) or _board_available():
				_go("PlayerBoard")
			elif run == null or _closed_contract():
				_go("Offers")
			else:
				_route("Table")
		"Info", "Skills": _route(id)
		_: _go(id)


func _link(id: String, caption: String, action: Callable) -> Button:
	return button(id, Rect2(464,542,740,116), caption, action, TEAL)


func _contacts() -> String:
	var trust: Dictionary = state.get("hero", {}).get("trust", {})
	var names := PackedStringArray()
	for key: String in trust:
		names.append("%s +%d" % [key, trust[key]])
	return ", ".join(names) if not names.is_empty() else "—"


func _mail() -> void:
	label(Rect2(444,130,778,100), _t("CONTACTS") % _contacts(), 25)
	label(Rect2(444,230,778,100), _summary(), 23, GOLD)
	var count := run.journey.archive().size() if run != null else 0
	button("Echoes",Rect2(840,390,364,116),tr("ECHO_ECHOES"),_go.bind("Echoes"),TEAL,23).disabled = running
	button("Reports", Rect2(464,390,364,116), _t("REPORTS") % count, _route.bind("Reports")).disabled = running or count == 0
	_link("Offers", _t("Offers"), _go.bind("Offers")).disabled = running


func _offers() -> void:
	if ProfileService.Player.Contract.active(state):
		label(Rect2(450,165,768,130),tr("K4_BUSY"),26,GOLD)
		label(Rect2(450,310,768,110),contract.hugo(self),23)
		_link("Details",tr("K4_TITLE"),_go.bind("Contract"))
		return
	if run == null and ProfileService.recon_error != OK:
		label(Rect2(450,154,768,150), _summary(), 24)
		if ProfileService.recon_can_restore:
			label(Rect2(450,300,768,150), tr("SAVE_RESTORE"), 22)
			_link("Restore", tr("SAVE_CONFIRM"), _route.bind("Info"))
		else:
			_link("Retry", tr("SAVE_RETRY"), _route.bind("Info"))
		return
	if ProfileService.Player.Library.status(state,"job") == "active":
		var job: Dictionary = state.library.job
		var place := tr("LOG_YARD" if job.yard else "LOG_CASTLE")
		var top := 424 if run != null and not run.variant().allowed else 621
		label(Rect2(444,top,778,68),tr("LIB_BOARD") % [place,city._time(job.until)],21,GOLD).name = "Hugo"
	label(Rect2(444,110,778,100), _summary() if run != null else _t("FIRST"), 22)
	var help := recovery.visible_for(self)
	if help:
		button("Storm",Rect2(448,210,766,104),tr("STORM_TITLE"),recovery.open.bind(self),TEAL,25)
	if _closed_contract():
		label(Rect2(462,322,740,90) if help else Rect2(462,236,740,160), tr("REC_RESET_DETAIL"), 22 if help else 24)
		_link("Reset", tr("REC_RESET"), _route.bind("Reset"))
		return
	if run != null and not run.variant().allowed:
		_link("Continue", _t("Table"), _route.bind("Table"))
		return
	if not help:
		label(Rect2(444,216,778,80), _t("TERMS"), 22, GOLD)
	for i in 2:
		var x := 446 + i * 398
		var id := "Castle" if i == 0 else "Yard"
		button(id, Rect2(x,330,376,118), tr("PLAN_SIMPLE" if i == 0 else "PLAN_COURTYARD"), _route.bind(id), TEAL, 28)
		label(Rect2(x+10,466,356,152), _t(id), 22)


func _stock() -> void:
	var kit: Dictionary = state.get("hero", {}).get("kit", {})
	var lines := PackedStringArray()
	for item: String in STOCK:
		if kit.has(item):
			lines.append("%s   × %d" % [_t(item), kit[item]])
	if state.has("goods"):
		for material: String in state.goods.materials:
			if state.goods.materials[material].size() > 0:
				lines.append("%s   × %d" % [_t(material),state.goods.materials[material].size()])
	label(Rect2(444,136,778,338), "\n".join(lines) if not lines.is_empty() else _t("NO_STOCK"), 24).name = "Stock"
	if state.has("hero"):
		_link("Workshop", _t("Workshop"), _go.bind("Workshop"))
	else:
		_link("Book", tr("HERO_TITLE"), _route.bind("Book")).disabled = running


func _training() -> void:
	var hero: Dictionary = state.get("hero", {})
	label(Rect2(436,100,792,64), tr("HERO_LOCK"), 22)
	for i in 9:
		var ready: bool = not hero.is_empty() and state.ranks[i] == 5 and not hero.mastered[i]
		var box := Rect2(430 + (i % 3)*276,166 + int(i/3)*124,254,112)
		var btn := button("Trial%d" % i, box, tr("HERO_PATH%d" % i), _route.bind("Trial",i), TEAL, 21)
		btn.disabled = not ready or running
	if hero.is_empty():
		_link("Skills", tr("HERO_TITLE"), _route.bind("Skills")).disabled = running
	else:
		button("Skills",Rect2(430,550,390,112),tr("HERO_PATHS"),_route.bind("Skills")).disabled = running
		button("Practice",Rect2(842,550,392,112),_t("Practice"),_go.bind("Practice"),TEAL)
