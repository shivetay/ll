extends RefCounted

const Bag = preload("res://sim/plan/loadout.gd")
const ICONS := {"tool": "A11", "lure": "A04", "sleep": "A05", "rope": "A09", "key": "A08"}
const CARDS := {"tool": "A08 / A11", "lure": "A04", "sleep": "A05", "rope": "A09 / A14", "key": "A08"}
var choice := {}
var _confirmed := {}


func _confirm(p: CanvasLayer) -> void:
	_confirmed = p.draft()
	p.tools.panel = "confirm_launch"


func _launch(p: CanvasLayer, operation: int) -> void:
	if _confirmed != p.draft() or not p.editor.bag_valid or not p.editor.result.errors.is_empty():
		p.tools.open_bag()
		return
	p._request(false, operation)


func confirm_view(p: CanvasLayer) -> void:
	var date: Dictionary = p.World.at(p.board.view.return_minute(_confirmed.start_min))
	var info := Bag.assess(_confirmed, p.board.view.rules.gold, p.board.view)
	p._label(Rect2(48, 80, 1184, 90), p._text("CONFIRM_TITLE"), 42, p.GOLD)
	p._label(Rect2(48, 204, 1184, 68), p._text("CONFIRM_GEAR") % [info.slots, info.mass, _confirmed.bag.gold], 29)
	p._label(Rect2(48, 286, 1184, 68), p._text("CONFIRM_RETURN") % [date.day, date.clock / 60, date.clock % 60], 30)
	var gear: Dictionary = p.board.view.rules.get("hero",{}).get("gear",{})
	var pick: String = gear.get("pick","") if _confirmed.bag.tool > 0 else ""
	var line: String = p._text("BAG_READY")
	if not gear.is_empty():
		if _confirmed.bag.tool > 0:
			line = p.tr("HUB_LOAN") if pick == "" else p.tr("HUB_OWN") % pick + "   ·   " + p.tr("HUB_WEAR")
		if p.board.view.rules.get("training_kit",false) and _confirmed.bag.tool > 0:
			line = p.tr("STORM_TOOL")
		if not gear.form.is_empty():
			line += "   ·   " + gear.form.card + " +3 pp"
	p._label(Rect2(48, 390, 1184, 66), line, 23, p.GOLD)
	p._button("CancelLaunch", Rect2(96, 508, 528, 116), p._text("CANCEL"), p.tools.open_bag, p.DARK, 28)
	p._button("ConfirmLaunch", Rect2(656, 508, 528, 116), p._text("BAG_GO"),
		_launch.bind(p, p._next_operation), p.GREEN, 28)


func _cycle(plan: Dictionary, id: String) -> void:
	choice = plan.bag.duplicate()
	choice[id] = (choice[id] + 1) % (Bag.Items.STOCK[id] + 1)
	if id == "tool" and choice.tool > 0:
		choice.tool = Bag.Items.STOCK.tool


func _gold(plan: Dictionary, amount: int, wallet: int) -> void:
	choice = plan.bag.duplicate()
	choice.gold = clampi(amount, 0, wallet)


func _pack(p: CanvasLayer, plan: Dictionary, wallet: int) -> void:
	choice = Bag.suggest(plan, wallet, p.board.view)


func _item(p: CanvasLayer, plan: Dictionary, info: Dictionary, id: String, box: Rect2) -> void:
	var qty: int = plan.bag[id]
	var required: int = info.need[id]
	var fill: Color = p.RED if qty < required else (p.GREEN if qty else p.DARK)
	var caption := "%s   %d/%d   ·   %s" % [p._text(id), qty, Bag.Items.STOCK[id], CARDS[id]]
	caption += "\n" + p._text("BAG_ITEM") % [Bag.Items.MASS[id], required]
	p._button("Bag_" + id, box, caption, _cycle.bind(plan, id), fill, 19)
	var button: Button = p.board.get_node("Bag_" + id)
	button.icon = p.icons[ICONS[id]]
	button.add_theme_constant_override("icon_max_width", 48)


func draw(p: CanvasLayer) -> void:
	var plan: Dictionary = p.draft()
	var wallet: int = p.board.view.rules.gold
	var info := Bag.assess(plan, wallet, p.board.view)
	var bag: Dictionary = plan.bag
	p._label(Rect2(24, 8, 460, 54), p._text("BAG_TITLE"), 32, p.GOLD)
	p._label(Rect2(484, 8, 770, 54), p._text("BAG_LOAD") % [info.slots, info.mass, info.peak, info.extra], 22)
	p._label(Rect2(24, 62, 1232, 36), p._text("BAG_HELP"), 19)
	var i := 0
	for id: String in Bag.Items.STOCK:
		_item(p, plan, info, id, Rect2(24 + (i % 3) * 416, 110 if i < 3 else 236, 400, 110))
		i += 1
	p._label(Rect2(856, 236, 400, 110), p._text("BAG_BOOK") % info.max_slots, 21, p.GOLD)
	p._label(Rect2(24, 356, 1232, 54), p._text("BAG_CASH") % [
		bag.gold, wallet, info.need.gold, info.suggested, maxi(0, wallet - bag.gold)], 22)
	var deltas := [-10, -1, 1, 10]
	for j in 4:
		var id: String = ["GoldLess", "GoldMinus", "GoldPlus", "GoldMore"][j]
		p._button(id, Rect2(24 + 148 * j, 416, 132, 96), "%+d" % deltas[j],
			_gold.bind(plan, bag.gold + deltas[j], wallet), p.DARK, 26)
	p._button("Minimum", Rect2(616, 416, 312, 96), p._text("BAG_MIN") % info.need.gold,
		_gold.bind(plan, info.need.gold, wallet))
	p._button("Suggested", Rect2(944, 416, 312, 96), p._text("BAG_RESERVE") % info.suggested,
		_gold.bind(plan, info.suggested, wallet))
	var error: String = info.error
	if not p.editor.result.errors.is_empty() or p.editor.result.forecast.get("failure_step", 0):
		error = "F_FIX"
	p._label(Rect2(24, 521, 1232, 64), p._text(error if error != "" else "BAG_READY"), 23,
		Color("ffb29c") if error != "" else Color("a9e3ca"))
	p._button("Back", Rect2(24, 600, 312, 100), p._text("F_BACK"), p.tools.close)
	p._button("Pack", Rect2(352, 600, 440, 100), p._text("BAG_PACK"), _pack.bind(p, plan, wallet), p.GOLD, 23)
	if error == "":
		p._button("Launch", Rect2(808, 600, 448, 100), p._text("BAG_GO"),
			_confirm.bind(p), p.GREEN, 28)
	else:
		p._label(Rect2(808, 600, 448, 100), p._text("BAG_BLOCK"), 24, p.GOLD)
