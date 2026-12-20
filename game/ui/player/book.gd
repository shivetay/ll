extends "sheet.gd"

signal closed
const Player = preload("res://meta/player.gd")
const ROMAN := ["I","II","III","IV","V","VI"]
const ORDER := [[2,0,3,1],[1,3,0,2],[3,1,2,0],[1,2,0,3],[2,3,1,0],
	[3,0,1,2],[2,1,0,3],[1,0,3,2],[3,2,0,1]]
const BACK := {"look":"create","confirm":"look","skills":"home","path":"skills","reset":"skills","trial":"path","effects":"path","stats":"home"}
var page := "create"
var title := ""
var origin := 0
var look := 0
var path := 0
var plan := []
var state: Dictionary
var expected: Dictionary
var error := ""


func _ready() -> void:
	mount()
	state = ProfileService.slots.store.data.state
	expected = ProfileService.slots.store.token()
	if state.has("hero"):
		page = "home"
		title = state.hero.name
		origin = state.hero.origin
		look = state.hero.look
	draw_page()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_visible_in_tree():
		_back()


func _back() -> void:
	if BACK.has(page):
		_go(BACK[page])
	else:
		hide()
		queue_free()
		closed.emit()


func _go(target: String) -> void:
	page = target
	error = ""
	plan.clear()
	draw_page()


func _t(key: String) -> String:
	return tr("HERO_" + key)


func _save(command: Array, target: String) -> void:
	var result := ProfileService.change(command, expected)
	if result != OK:
		error = _t("FAIL")
		draw_page()
		return
	state = ProfileService.slots.store.data.state
	expected = ProfileService.slots.store.token()
	title = state.hero.name
	_go(target)


func draw_page() -> void:
	for child in sheet.get_children():
		sheet.remove_child(child)
		child.queue_free()
	panel(Rect2(18,16,374,688), Color("10191cef"))
	panel(Rect2(406,16,856,688), Color("0d161bf5"))
	portrait(look)
	label(Rect2(38,40,334,78), _t("ORIGIN%d" % origin), 28, GOLD, true)
	label(Rect2(34,440,342,58), _t("TRAIT%d" % origin), 23)
	var caption := _t("GIFT%d" % origin)
	if state.has("hero"):
		var p: Dictionary = state.profile
		caption = _t("CURRENCY") % [p.gold,p.skill_points,p.reputation]
	elif Player.is_legacy(state):
		caption = _t("GOLD") + "  " + str(state.profile.gold)
	label(Rect2(32,500,346,56), caption, 22, GOLD)
	button("Back", Rect2(46,582,318,100), _t("BACK"), _back)
	match page:
		"create": _creator()
		"look": _looks()
		"confirm": _confirm()
		"home": _home()
		"effects": _effects()
		"stats": _stats()
		"skills": _skills()
		"path": _details()
		"trial": _trial()
		"reset": _reset()
	if error != "":
		panel(Rect2(428,28,810,106), RED)
		label(Rect2(450,34,766,94), error, 25)


func _heading(text: String) -> void:
	label(Rect2(434,36,800,80), text, 38, GOLD, true)


func _next(text: String, action: Callable) -> Button:
	return button("Next", Rect2(804,582,430,100), text, action, RED, 29)


func _select(i: int) -> void:
	if page == "create":
		origin = i
		draw_page()
	else:
		path = i
		_go("path")


func _grid(y: int) -> void:
	for i in 9:
		var creation := page == "create"
		var text := _t("ORIGIN%d" % i) if creation else _t("PATH%d" % i) + "\n%d / 6" % state.ranks[i]
		var active: bool = i == origin if creation else state.ranks[i] > 0
		if creation and active:
			text = "• " + text
		var box := Rect2(434 + (i % 3) * 272, y + int(i / 3) * 116, 254, 100)
		button("Card%d" % i, box, text, _select.bind(i), TEAL if active else INK, 22)


func _creator() -> void:
	var field := LineEdit.new()
	field.name = "Name"
	field.position = Vector2(434,42)
	field.size = Vector2(798,96)
	field.text = title
	field.placeholder_text = _t("NAME")
	field.accessibility_name = _t("NAME")
	field.alignment = HORIZONTAL_ALIGNMENT_CENTER
	field.add_theme_font_override("font", BODY)
	field.add_theme_font_size_override("font_size", 32)
	field.add_theme_stylebox_override("normal", frame(INK))
	sheet.add_child(field)
	label(Rect2(432,140,800,52), _t("CHARS"), 22, MUTED)
	_grid(202)
	var next := _next(_t("CONTINUE"), _go.bind("look"))
	next.disabled = not Player.name_ok(title.strip_edges())
	field.text_changed.connect(func(value: String) -> void:
		title = value
		next.disabled = not Player.name_ok(title.strip_edges())
	)
	if not Player.is_legacy(state):
		label(Rect2(428,580,358,100), Player.CONTACT[origin] + "\n" + _t("TRUST"), 24, GOLD)


func _looks() -> void:
	_heading(_t("LOOK"))
	label(Rect2(446,124,770,90), title.strip_edges(), 32, PAPER, true)
	for i in 3:
		button("Look%d" % i, Rect2(434 + i*272,260,254,120), _t("DYES").split("|")[i],
			_set_look.bind(i), TEAL if look == i else INK, 28)
	label(Rect2(450,404,760,110), _t("COSMETIC"), 25, MUTED)
	_next(_t("CONTINUE"), _go.bind("confirm"))


func _set_look(i: int) -> void:
	look = i
	draw_page()


func _confirm() -> void:
	_heading(_t("CHECK"))
	label(Rect2(440,132,788,90), title.strip_edges(), 36, PAPER, true)
	var legacy := Player.is_legacy(state)
	var terms: String = _t("LEGACY") if legacy else _t("START") + "\n" + _t("GIFT%d" % origin) + "   ·   " + Player.CONTACT[origin] + " +5"
	label(Rect2(460,228,748,144), terms, 25)
	var gold: int = state.profile.gold if legacy else (90 if origin == 2 else 55)
	label(Rect2(454,374,756,72), _t("GOLD") + "   " + str(gold), 32, GOLD)
	label(Rect2(444,458,780,88), _t("FINAL"), 23, MUTED)
	_next(_t("CONFIRM"), _save.bind(["create", title, origin, look], "home"))


func _home() -> void:
	var p: Dictionary = state.profile
	var h: Dictionary = state.hero
	var ranks := _t("RANKS").split("|")
	var stats := Player.stats(state)
	_heading(title)
	var bar := Player.progress(state)
	var xp := "%d / %d XP" % bar if bar[1] else _t("OVER") % bar[0]
	label(Rect2(438,112,792,58), "%s %d     ·     %s" % [_t("LEVEL"), p.level, xp], 28)
	var meter := ProgressBar.new()
	meter.position = Vector2(476,178)
	meter.size = Vector2(716,14)
	meter.show_percentage = false
	meter.max_value = maxi(1, bar[1])
	meter.value = bar[0] if bar[1] else 1
	var fill := StyleBoxFlat.new()
	fill.bg_color = GOLD
	meter.add_theme_stylebox_override("fill", fill)
	sheet.add_child(meter)
	label(Rect2(432,204,802,56), _t("GUILD") + "  ·  " + ranks[h.guild] + "      " + _t("HEAT") + " " + str(stats.heat), 28, GOLD)
	var target := str(Player.GUILD[h.guild + 1]) if h.guild < 5 else "MAX"
	label(Rect2(430,256,806,48), _t("KEEP") % [Player.GUILD[h.guild]*85/100,target,Player.OFFER[h.guild]], 22)
	label(Rect2(432,302,802,46), _t("HIGH") + "  ·  " + ranks[h.highest], 22, MUTED)
	label(Rect2(432,354,802,58), _t("SPENT") % [Player.spent(state),h.earned,h.mastered.count(true)], 25, GOLD)
	label(Rect2(432,416,802,52), _t("STATS") % [stats.slots,stats.noise,stats.lock], 23)
	label(Rect2(458,480,750,80), _t("EARN"), 21, MUTED)
	button("Stats", Rect2(434,582,350,100), _t("STATS_TITLE"), _go.bind("stats"))
	_next(_t("PATHS"), _go.bind("skills"))


func _skills() -> void:
	_heading(_t("PATHS"))
	_grid(144)
	label(Rect2(434,488,796,70), _t("LOCK"), 24, MUTED)
	_next(_t("RESET"), _go.bind("reset")).disabled = Player.spent(state) == 0


func _details() -> void:
	_heading(_t("PATH%d" % path))
	var grade: int = state.ranks[path]
	var skills := _t("SKILLS%d" % path).split("|")
	for i in 6:
		var y := 128 + i * 61
		var ink := GOLD if i == grade else (PAPER if i < grade else MUTED)
		if i == grade:
			panel(Rect2(444,y,780,60), TEAL)
		label(Rect2(458,y,80,60), ROMAN[i], 22, ink)
		label(Rect2(538,y,482,60), skills[i], 24, ink)
		var cost := "%d %s" % [Player.COST[i],_t("POINTS")] if i >= grade else "✓"
		label(Rect2(1020,y,180,60), cost, 23, ink)
	var passed: bool = state.hero.mastered[path]
	var badge := _t("BADGES").split("|")[path] if passed else _t("LOCK")
	label(Rect2(430,498,804,66), badge, 22, GOLD)
	button("Effects", Rect2(434,582,350,100), _t("EFFECTS"), _go.bind("effects"))
	if grade == 6:
		return
	if grade == 5 and not passed:
		_next(_t("TRIAL"), _go.bind("trial"))
		return
	var missing: int = Player.COST[grade] - state.profile.skill_points
	var text := _t("SHORT") % missing if missing > 0 else _t("BUY") % [ROMAN[grade],Player.COST[grade]]
	_next(text, _save.bind(["buy",path,grade + 1], "path")).disabled = missing > 0


func _reset() -> void:
	_heading(_t("RESET"))
	label(Rect2(476,156,716,218), _t("REFUND") % Player.spent(state), 28)
	var price := Player.price(state)
	label(Rect2(460,394,748,100), _t("PRICE") % price, 32, GOLD)
	_next(_t("APPLY"), _save.bind(["reset"],"skills")).disabled = price > state.profile.gold


func _trial() -> void:
	_heading(_t("QUEST%d" % path))
	label(Rect2(442,132,784,64), _t("TRIAL_HINT"), 23)
	var tasks := _t("TASK%d" % path).split("|")
	for i in 4:
		var index: int = ORDER[path][i]
		var pos := plan.find(index)
		var text := ("%d. " % (pos + 1) if pos >= 0 else "") + tasks[index]
		button("Step%d" % index, Rect2(434 + i%2*408,222 + int(i/2)*126,390,110), text,
			_append.bind(index), TEAL if pos >= 0 else INK, 23)
	label(Rect2(438,472,790,96), _t("PRIZE") % Player.PRIZES[path] + "\n" + _t("BADGES").split("|")[path], 21, GOLD)
	button("Clear", Rect2(434,582,350,100), _t("CLEAR"), _go.bind("trial"))
	_next(_t("CHECK_PLAN"), _check).disabled = plan.size() != 4


func _append(index: int) -> void:
	if index not in plan:
		plan.append(index)
	draw_page()


func _check() -> void:
	if not Player.correct_order(plan):
		plan.clear()
		error = _t("RETRY")
		draw_page()
		return
	_save(["trial",path,plan.duplicate()], "path")


func _effects() -> void:
	_heading(_t("PATH%d" % path))
	var effects := _t("EFFECT%d" % path).split("|")
	for i in 6:
		var y := 130 + i * 70
		var active: bool = i in [[0],[0,1,2,3,4,5],[4],[1],[],[2,5],[0],[0,4],[]][path]
		label(Rect2(434,y,90,64), ROMAN[i], 24, GOLD)
		label(Rect2(526,y,592,64), effects[i], 21)
		label(Rect2(1122,y,100,64), "M1" if active else "—", 22, GOLD if active else MUTED)
	label(Rect2(456,568,750,92), _t("MARK"), 22, MUTED)


func _stats() -> void:
	_heading(_t("STATS_TITLE"))
	var info := Player.stats(state)
	var trust: int = state.hero.trust.get(Player.CONTACT[origin], 0)
	label(Rect2(448,124,768,70), _t("TRUST_NOW") % [Player.CONTACT[origin], trust], 26, GOLD)
	label(Rect2(448,206,768,80), _t("BAG") % [info.bag,info.capacity,info.capacity_bonus], 24)
	label(Rect2(448,300,768,72), _t("DRINK") % [info.potions,info.potion], 24)
	label(Rect2(448,390,768,70), _t("DISCOUNT") % info.discount, 24)
	label(Rect2(448,474,768,158), _t("CAPS"), 22, MUTED)
