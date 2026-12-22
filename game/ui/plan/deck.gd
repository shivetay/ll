extends RefCounted

const World = preload("res://sim/time/world_time.gd")
const Actions = preload("res://sim/plan/actions.gd")
const Card = preload("res://ui/art/action_card.gd")
const Catalog = preload("res://data/actions.gd")
var page := 0
var selected := ""
var variant := 0
var _minutes := 5
var _editing := false
var _state: Actions
var _blocked := false


func _t(key: String) -> String:
	return tr("PLAN_" + key)


func _context(p: CanvasLayer) -> void:
	var context: Dictionary = p.editor.options(p.editor.selected if _editing else p.editor.selected + 1,
		p.packing.choice.is_empty())
	_state = context.state
	_blocked = context.blocked


func _quote(id: String, option: Variant) -> Dictionary:
	var q := _state.quote([id, option])
	if _blocked:
		q.error = "FIX_FIRST"
	elif q.end_s >= 1800:
		q.error = "WINDOW_CLOSED"
	return q


func _preferred(id: String, target: String) -> int:
	var options := _state.variants(id)
	return maxi(0, options.find(target))


func edit(p: CanvasLayer, step: Array) -> void:
	_editing = true
	_context(p)
	selected = step[0]
	variant = maxi(0, _state.variants(selected).find(step[1]))
	if selected == "A01" and step[1] is int:
		variant = 2
		_minutes = clampi(step[1] - _state.start_min, 1, 29)


func _open(id: String, index: int) -> void:
	selected = id
	variant = index


func _turn(offset: int, count: int) -> void:
	page = posmod(page + offset, count)


func _adjust(delta: int) -> void:
	_minutes = clampi(_minutes + delta, 1, 29)


func _cycle(count: int) -> void:
	variant = (variant + 1) % count


func _add(p: CanvasLayer, step: Array) -> void:
	if _editing:
		p.editor.replace_step(step)
	else:
		p._add(step)
	close()
	page = 0


func close() -> void:
	selected = ""
	_editing = false


func _chance(q: Dictionary) -> String:
	if q.skip:
		return _t("SKIP")
	return _t("CERTAIN") if q.chance == 0 else "%.2f%%" % (q.chance / 100.0)


func _cost(q: Dictionary) -> String:
	if q.amount == 0:
		return _t("ZERO")
	return "%s −%d" % [_t(q.resource), q.amount]


func draw(p: CanvasLayer) -> void:
	_context(p)
	if selected != "":
		_detail(p)
		return
	var groups := [[], []]
	for id: String in ["move", "run", "wait", "use"] + Catalog.ROWS.keys():
		if not _state.visible(id):
			continue
		var preferred := _preferred(id, p.target)
		var q := _quote(id, _state.variants(id)[preferred])
		groups[int(q.error != "")].append([id, preferred, q])
	var entries: Array = groups[0] + groups[1]
	var count := ceili(entries.size() / 3.0)
	page = mini(page, count - 1)
	p._button("DeckPrev", Rect2(12, 616, 98, 96), "‹", _turn.bind(-1, count), p.DARK, 38)
	p._button("DeckNext", Rect2(1044, 616, 108, 96), "›  %d/%d" % [page + 1, count], _turn.bind(1, count), p.DARK, 23)
	p._button("CloseDeck", Rect2(1168, 616, 100, 96), _t("COLLAPSE"), p._collapse)
	for i in mini(3, entries.size() - page * 3):
		var item: Array = entries[page * 3 + i]
		var id: String = item[0]
		var q: Dictionary = item[2]
		var ready: bool = q.error == ""
		var title: String = p._text(id)
		if id in ["move", "run", "A03"]:
			title += " · " + _t(q.target)
		var text := title + "\n" + ("%d s  ·  %s" % [q.end_s - q.start_s, _chance(q)] if ready else _t(q.error))
		text += "\n" + _cost(q)
		p._card(id, Rect2(126 + i * 306, 616, 290, 96), text, _open.bind(id, item[1]),
			Card.READY if ready else Card.CONFLICT, 19)


func _detail(p: CanvasLayer) -> void:
	var options := _state.variants(selected)
	var option: Variant = options[variant]
	var clock: bool = selected == "A01" and variant == 2
	if clock:
		option = _state.start_min + _minutes
	var q := _quote(selected, option)
	var shade := ColorRect.new()
	shade.size = p.board.size
	shade.color = Color("101619fa")
	p.board.add_child(shade)
	var picture := TextureRect.new()
	picture.texture = p.icons.get(selected)
	picture.position = Vector2(70, 42)
	p.board.add_child(picture)
	var title: String = p._text(selected)
	if selected.begins_with("A"):
		title = selected + "   " + title
	p._label(Rect2(36, 16, 1208, 62), title, 36, p.GOLD)
	var source := tr("REC_" + _wire_source(p)) if selected == "A11" else _t("SOURCE")
	var stamp := World.at(_state.start_min + q.start_s / 60)
	source += "   ·   D%d %02d:%02d" % [stamp.day, stamp.clock / 60, stamp.clock % 60]
	p._label(Rect2(32, 82, 1216, 48), _t("SHEET") % [p.editor.selected + (1 if _editing else 2), _t(_state.position), q.start_s] + "    ·    " + source, 22)
	var label: String = "%d s" % option if option is int else p._text(option)
	if option is String and option == "shift":
		label = label % _state.handover
	if selected == "A02" and option != "shift":
		label = option
	if clock:
		var date := World.at(option)
		label = "D%d  %02d:%02d" % [date.day, date.clock / 60, date.clock % 60]
		p._button("Less", Rect2(244, 142, 106, 96), "−", _adjust.bind(-1), p.DARK, 32)
		p._button("More", Rect2(930, 142, 106, 96), "+", _adjust.bind(1), p.DARK, 32)
	if options.size() > 1:
		p._button("Variant", Rect2(368, 142, 544, 96), "%s   %d/%d  ›" % [label, variant + 1, options.size()], _cycle.bind(options.size()), p.GREEN, 26)
	else:
		p._label(Rect2(368, 142, 544, 96), label, 28, p.GOLD)
	p._label(Rect2(32, 248, 1216, 44), _t("DETAIL") % [q.end_s - q.start_s, q.noise, _chance(q)], 25)
	var balance := _cost(q)
	if q.amount:
		balance = _t("SPEND") % [_t(q.resource), q.amount, _state.kit[q.resource] - q.amount]
	p._label(Rect2(32, 294, 1216, 44), balance, 23, p.GOLD)
	if q.chance:
		var parts := _t("PARTS") % q.parts.map(func(n: int) -> String: return "%+.2f" % (n / 100.0))
		p._label(Rect2(32, 340, 1216, 84), parts, 23)
	var effect: String = p._text("UNTIL_CLOCK" if clock else "E_" + selected)
	if not clock and selected in ["A01", "A05"]:
		effect = effect % _state.handover
	p._label(Rect2(32, 434, 1216, 48), effect, 24)
	if selected != "A03":
		p._label(Rect2(32, 484, 1216, 46), _t("FAIL" if q.chance else "STOP"), 21)
	if q.error != "":
		p._label(Rect2(32, 535, 1216, 52), _t(q.error), 26, Color("ffa18a"))
	else:
		p._button("AddCard", Rect2(656, 596, 430, 104), _t("SAVE_CARD" if _editing else "ADD"), _add.bind(p, [selected, option]), p.GREEN, 28)
	p._button("CancelCard", Rect2(194, 596, 430, 104), _t("CANCEL"), close, p.DARK, 28)


func _wire_source(p: CanvasLayer) -> String:
	for fact: Dictionary in p.board.view.notes.entries(p.editor.start):
		if fact.get("topic") == "wire" and fact.status == "confirmed":
			return fact.source
	return "CLIENT"
