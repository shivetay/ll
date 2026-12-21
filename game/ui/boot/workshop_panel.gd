extends RefCounted

const Economy = preload("res://meta/economy.gd")
const Data = Economy.Data
const Clock = preload("res://core/offline/countdown.gd")
var index := 0
var command := []
var source := {}
var expected := {}
var summary := ""
var feedback := ""


func _move(h: Control, direction: int) -> void:
	index = posmod(index + direction, Economy.stock(h.state).tools.size())
	feedback = ""
	h.draw_page()


func _ask(h: Control, op: Array, caption: String) -> void:
	if not command.is_empty() or not h.is_visible_in_tree():
		return
	if not ProfileService.is_ready or source != ProfileService.slots.store.token():
		feedback = h.tr("SAVE_UNKNOWN")
		if ProfileService.is_ready:
			h.draw_page()
		return
	var quote := Economy.quote(h.state, op, ProfileService.locked_pick())
	if quote.is_empty():
		return
	expected = source
	command = op
	summary = caption + "\n\n" + h._t("BALANCE") % [h.state.profile.gold,quote.after]
	h._go("Confirm")


func _commit(h: Control) -> void:
	if command.is_empty() or h.page != "Confirm":
		return
	var status := ProfileService.change(command, expected)
	feedback = h._t("SAVED") if status == OK else h.tr("SAVE_UNKNOWN" if status == ERR_BUSY else "SAVE_FAILED")
	h._back()


func _action(h: Control, key: String, box: Rect2, op: Array, caption: String, detail := "") -> void:
	var q := Economy.quote(h.state, op, ProfileService.locked_pick())
	var text := caption
	if not q.is_empty() and q.delta != 0:
		text += "  (%+d)" % q.delta
	var btn: Button = h.button(key, box, text, _ask.bind(h, op, text + "\n" + detail), h.TEAL, 22)
	btn.disabled = q.is_empty()


func draw(h: Control) -> void:
	source = ProfileService.slots.store.token()
	var g := Economy.stock(h.state)
	if h.page == "Confirm":
		h.label(Rect2(450,144,758,338), summary, 25)
		h._link("Confirm", h.tr("REC_CONFIRM"), _commit.bind(h))
		return
	match h.page:
		"Workshop": _workshop(h, g)
		"Recipes": _recipes(h, g)
		"Practice": _practice(h, g)
	if feedback != "":
		h.label(Rect2(428,650,810,46), feedback, 19, h.GOLD)
		feedback = ""


func _workshop(h: Control, g: Dictionary) -> void:
	var ids: Array = g.tools.keys()
	ids.sort_custom(func(a: String,b: String) -> bool: return int(a) < int(b))
	index = clampi(index,0,maxi(0,ids.size()-1))
	var current: String = h._t("LOAN") if g.selected == "" else h._t("OWN") % g.selected
	h.label(Rect2(430,98,810,54), h._t("STOCK") % [ids.size(),current], 23).name = "Stock"
	if not ids.is_empty():
		var id: String = ids[index]
		var item: Dictionary = g.tools[id]
		var bonus: int = Data.RECIPES[item.kind].bonus
		if item.hp <= 25:
			bonus = int(bonus / 2)
		var description: String = h._t("DURABILITY") % [h._t(item.kind), id, item.hp, bonus]
		h.button("Prev",Rect2(432,170,114,114),"‹",_move.bind(h,-1),h.INK,40)
		h.label(Rect2(557,152,552,144), description, 23, h.GOLD)
		h.button("Next",Rect2(1124,170,114,114),"›",_move.bind(h,1),h.INK,40)
		var chosen: bool = g.selected == id
		_action(h,"Equip",Rect2(432,310,256,114),["equip","" if chosen else id],h._t("BORROW" if chosen else "EQUIP"),description)
		_action(h,"Repair",Rect2(706,310,256,114),["repair",id],h._t("REPAIR"),description)
		_action(h,"Sell",Rect2(980,310,256,114),["sell",id],h._t("SELL"),description)
		var reason := "USE_HELP"
		if ProfileService.locked_pick() == id:
			reason = "IN_USE"
		elif item.hp < 10:
			reason = "BROKEN"
		elif Economy.last_usable(g,id):
			reason = "LAST"
		h.label(Rect2(436,430,796,84), h._t(reason), 20, h.MUTED)
	else:
		h.label(Rect2(430,200,810,184), h._t("NO_STOCK"), 24)
	var archive: bool = not Economy.Study.stock(h.state).recipes.is_empty()
	h.button("Recipes", Rect2(432,526,256 if archive else 530,114),h._t("Recipes"),h._go.bind("Recipes"),h.RED)
	if archive:
		h.button("Archive",Rect2(706,526,256,114),tr("ST_TITLE"),h.study.open.bind(h,4),h.TEAL)
	h.button("Chest", Rect2(980,526,256,114),h._t("Chest"),h._go.bind("Chest"))


func _recipes(h: Control, g: Dictionary) -> void:
	for i in 2:
		var id: String = Data.RECIPES.keys()[i]
		var r: Dictionary = Data.RECIPES[id]
		var mat: String = r.material
		var text: String = h._t("RECIPE") % [h._t(id),h._t(mat),g.materials[mat].size(),r.fee]
		var x := 434 + 410*i
		h.label(Rect2(x,106,390,128),text,22,h.GOLD)
		_action(h,"Buy%d" % i,Rect2(x,250,390,114),["supply",mat],h._t("BUY") % h._t(mat),h._t("MATERIAL") % [g.materials[mat].size(),g.materials[mat].size()+1])
		_action(h,"Make%d" % i,Rect2(x,386,390,114),["craft",id],h._t("MAKE"),text)
		_action(h,"Resell%d" % i,Rect2(x,522,390,114),["sell_material",mat],h._t("SELL_MAT") % h._t(mat),h._t("MATERIAL") % [g.materials[mat].size(),g.materials[mat].size()-1])


func _practice(h: Control, g: Dictionary) -> void:
	var xp: int = Economy.Study.training(h.state,g.credit)
	var form: String = "—" if g.form.is_empty() else g.form.card
	h.label(Rect2(432,100,806,70),h._t("DAY") % [g.sessions,form],23,h.GOLD)
	h.label(Rect2(432,168,806,78),"",21).name = "Session"
	update(h)
	for i in Data.DRILLS.size():
		var card: String = Data.DRILLS[i]
		var box := Rect2(432 + i%3*274,252 + int(i/3)*130,256,112)
		var text: String = card + "  " + h._t(card)
		_action(h,"Drill%d" % i,box,["train",card],text,h._t("SESSION") % [xp,form])
	h.label(Rect2(712,513,518,108),h._t("XP_HELP"),19,h.MUTED)


func update(h: Control) -> void:
	if not h.sheet.has_node("Session"):
		return
	var g := Economy.stock(h.state)
	var value: String
	if g.session.is_empty():
		value = h._t("READY_DRILL") % [Economy.Study.training(h.state,g.credit)]
	else:
		value = h._t("CLOCK") % [g.session.card,Clock.label(ceili(Economy.left(g.session)/1000.0)),g.session.xp]
	h.sheet.get_node("Session").text = value
