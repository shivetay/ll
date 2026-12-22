@tool
extends VBoxContainer

const Doc = preload("document.gd")
const Level = preload("level.gd")
const Form = preload("inspector.gd")
const Board = preload("board.gd")
const Search = preload("res://solver/search.gd")
var previous_view: Array[Control] = []
var maps := preload("maps/preview.gd").new()
var variant := OptionButton.new()
var rank := SpinBox.new()
var search: Search
var solve_button: Button
var doc := Doc.new()
var board := Board.new()
var pack := LineEdit.new()
var top := HFlowContainer.new()
var left := VBoxContainer.new()
var right := VBoxContainer.new()
var side := ScrollContainer.new()
var listing := ItemList.new()
var brush := OptionButton.new()
var status := RichTextLabel.new()
var time := HSlider.new()
var phase := Label.new()
var tabs := OptionButton.new()
var mode := 0
var site := 0
var lang: Translation
var dialog := ConfirmationDialog.new()
var _pending: Callable
var form := Form.new()


func title(key: String) -> String:
	return lang.get_message("ED_" + key)


func label(parent: Control, text: String) -> Label:
	var item := Label.new()
	item.text = text
	parent.add_child(item)
	return item


func button(parent: Control, key: String, action: Callable) -> Button:
	var b := Button.new()
	b.name = key
	b.text = title(key)
	b.pressed.connect(action, CONNECT_DEFERRED)
	parent.add_child(b)
	return b


func _ready() -> void:
	var locale := TranslationServer.get_locale()
	if Engine.is_editor_hint():
		locale = EditorInterface.get_editor_settings().get_setting("interface/editor/editor_language")
	lang = load("res://data/localization/editor/%s.po" % ("pl" if locale.begins_with("pl") else "en"))
	size_flags_vertical = SIZE_EXPAND_FILL
	size_flags_horizontal = SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 9)
	add_child(dialog)
	dialog.confirmed.connect(func() -> void: _pending.call())
	var head := HFlowContainer.new()
	add_child(head)
	label(head, "LOCKPICK LORDS    /    M1     ").modulate = Board.GOLD
	var modes := OptionButton.new()
	for key in ["AUTHOR", "START", "SCOUT"]:
		modes.add_item(title(key))
	head.add_child(modes)
	button(head,"MAPS",show_maps)
	var sites := OptionButton.new()
	for id: String in Level.Design.SITES:
		sites.add_item(id)
	head.add_child(sites)
	sites.hide()
	sites.item_selected.connect(func(i: int) -> void:
		site = i
		refresh())
	modes.item_selected.connect(func(i: int) -> void:
		mode = i
		sites.visible = mode == 2
		refresh())
	add_child(top)
	pack.text = "castle_m1"
	pack.custom_minimum_size.x = maxi(135, get_theme_default_font_size() * 8)
	top.add_child(pack)
	button(top, "NEW", request.bind(_new_level))
	button(top, "OPEN", request.bind(_open.bind(false)))
	button(top, "DRAFT_OPEN", request.bind(_open.bind(true)))
	button(top, "DRAFT", _save.bind(true))
	button(top, "EXPORT", _save.bind(false)).modulate = Color("98eec8")
	button(top, "FILES", _folder)
	button(top, "UNDO", history.bind(false))
	button(top, "REDO", history.bind(true))
	button(top, "CHECK", _check)
	var tools := HBoxContainer.new()
	top.add_child(tools)
	variant.add_item(title("CASTLE"))
	variant.add_item(title("YARD"))
	tools.add_child(variant)
	rank.min_value = 1
	rank.max_value = 30
	rank.prefix = "K"
	tools.add_child(rank)
	solve_button = button(tools, "SOLVE", _solve)
	variant.item_selected.connect(func(_value: int) -> void: refresh())
	rank.value_changed.connect(func(_value: float) -> void: refresh())
	set_process(false)
	var split := HBoxContainer.new()
	split.size_flags_vertical = SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 10)
	add_child(split)
	left.custom_minimum_size.x = 165
	split.add_child(left)
	left.add_child(tabs)
	for key in Form.TABS:
		tabs.add_item(title(key))
	tabs.item_selected.connect(func(i: int) -> void:
		doc.selection.tab = i
		doc.selection.row = 0
		refresh())
	left.add_child(listing)
	listing.size_flags_vertical = SIZE_EXPAND_FILL
	listing.item_selected.connect(func(i: int) -> void:
		doc.selection.row = i
		refresh.call_deferred())
	for key in ["PICK","FLOOR","WALL","FOG","SHOW","ZONE"]:
		brush.add_item(title(key))
	left.add_child(brush)
	var center := VBoxContainer.new()
	center.size_flags_horizontal = SIZE_EXPAND_FILL
	split.add_child(center)
	center.add_child(board)
	board.custom_minimum_size = Vector2(365, 180)
	board.size_flags_vertical = SIZE_EXPAND_FILL
	board.picked.connect(_pick)
	center.add_child(phase)
	time.max_value = 1799
	time.step = 1
	time.value_changed.connect(func(_value: float) -> void: _render())
	center.add_child(time)
	split.add_child(side)
	side.custom_minimum_size.x = 265
	side.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right.size_flags_horizontal = SIZE_EXPAND_FILL
	side.add_child(right)
	status.custom_minimum_size.y = maxi(82, get_theme_default_font_size() * 5)
	status.selection_enabled = true
	add_child(status)
	maps.lang = lang
	maps.hide()
	add_child(maps)
	maps.close.pressed.connect(func() -> void:
		maps.hide()
		for node in previous_view:
			node.show()
		previous_view.clear())
	form.host = self
	refresh()


func show_maps() -> void:
	if maps.visible:
		return
	_stop_search()
	for node in get_children():
		if node is Control and node.visible:
			previous_view.append(node)
			node.hide()
	maps.show()


func _folder() -> void:
	DirAccess.make_dir_recursive_absolute(doc.root)
	OS.shell_open(ProjectSettings.globalize_path(doc.root))


func _confirm(key: String, action: Callable) -> void:
	_pending = action
	dialog.dialog_text = title(key)
	dialog.popup_centered()


func request(action: Callable) -> void:
	if doc.dirty:
		_confirm("DISCARD", action)
	else:
		action.call()


func _new_level() -> void:
	doc = Doc.new()
	brush.select(0)
	refresh()


func _open(draft: bool) -> void:
	doc.open(pack.text, draft)
	refresh()


func _save(draft: bool) -> void:
	var ok := doc.save(pack.text, draft)
	refresh()
	if ok:
		status.text = title("SAVED") + "   " + ProjectSettings.globalize_path(doc.path(pack.text, draft)) + "\n" + status.text


func _check() -> void:
	doc.validate()
	refresh()


func history(forward: bool) -> void:
	if forward:
		doc.redo()
	else:
		doc.undo()
	refresh()


func change(next: Dictionary, selected := {}) -> void:
	if not doc.redo_stack.is_empty():
		_confirm("REPLACE", _commit.bind(next, selected))
	else:
		_commit(next, selected)


func _commit(next: Dictionary, selected: Dictionary) -> void:
	doc.change(next, selected)
	refresh()


func _pick(cell: Array) -> void:
	if mode != 0:
		return
	if brush.selected == 0:
		doc.selection.cell = cell
		refresh()
		return
	var tool: String = ["", "floor", "wall", "fog", "show", "zone"][brush.selected]
	if tool == "zone" and doc.selection.tab != 0:
		status.text = title("SELECT_ZONE")
		return
	if doc.redo_stack.is_empty():
		_paint(cell, tool)
	else:
		_confirm("REPLACE", _paint.bind(cell, tool))


func _paint(cell: Array, tool: String) -> void:
	doc.paint(cell, tool, doc.selection.row)
	refresh()


func _render() -> void:
	var at := int(time.value)
	board.layer = Level.preview(doc.data, mode, at, site)
	if mode == 0:
		board.layer["show_zones"] = doc.selection.tab == 0
		board.layer["selected"] = doc.selection.cell
		var clock: int = posmod(doc.data.plan.start_min + 300, 1440) * 60 + at
		phase.text = "%02d:%02d:%02d    ·    +%d s    ·    %s" % [clock / 3600 % 24, clock / 60 % 60,
			clock % 60, at, board.layer.get("guard", {}).get("id", "—")]
	board.queue_redraw()


func refresh() -> void:
	_stop_search()
	for child in right.get_children():
		right.remove_child(child)
		child.queue_free()
	top.visible = mode == 0
	left.visible = mode == 0
	time.visible = mode == 0
	phase.visible = mode == 0
	phase.text = ""
	listing.clear()
	form.fields.clear()
	_render()
	status.text = ""
	if mode != 0:
		if board.layer.is_empty():
			status.text = title("INVALID")
			return
		label(right, title("FACTS")).modulate = Board.GOLD
		for fact: Dictionary in board.layer.facts:
			var line := "%s  ·  %s\n%s  ·  %d/1000" % [fact.target, fact.status, fact.source, fact.confidence]
			label(right, line).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		status.text = "%s   %d     ·     %s   %d" % [title("GOLD"), board.layer.gold, title("MINUTE"), board.layer.minute]
		return
	tabs.select(doc.selection.tab)
	form.draw()
	top.get_node("UNDO").disabled = doc.undo_stack.is_empty()
	top.get_node("REDO").disabled = doc.redo_stack.is_empty()
	status.text = ("●  " if doc.dirty else "") + title("HELP") + "\n"
	for item: Dictionary in doc.issues:
		status.text += "%s   %s   %s\n" % [item.path, item.code, item.get("expected", "")]
	if not doc.results.is_empty():
		for key: String in ["trial","execution"]:
			var result: Dictionary = doc.results[key]
			status.text += "%s   %s   %d s     " % [title(key.to_upper()), result.code, result.tick]


func _stop_search() -> void:
	set_process(false)
	search = null
	solve_button.text = title("SOLVE")
	status.custom_minimum_size.y = maxi(82, get_theme_default_font_size() * 5)


func _solve() -> void:
	if mode != 0:
		return
	if search != null:
		refresh()
		return
	var scenario := doc.data.duplicate(true)
	if variant.selected == 1:
		scenario.location.courtyard = 1
	else:
		scenario.location.erase("courtyard")
	search = Search.new()
	search.start(scenario, Search.DEFAULT_BUDGET, int(rank.value))
	solve_button.text = title("STOP")
	set_process(true)


func _process(_delta: float) -> void:
	if search == null:
		return
	var until := Time.get_ticks_msec() + 10
	while search.report.code == "" and Time.get_ticks_msec() < until:
		search.advance()
	var report := search.report
	status.text = title("PROGRESS") % [report.checked, report.expanded]
	if report.code == "":
		return
	_stop_search()
	status.custom_minimum_size.y = clampf(size.y * 0.27, 105, get_theme_default_font_size() * 12)
	var k: Dictionary = report.threshold
	status.text = title(report.code) + "   ·   " + status.text
	if report.limited and report.code == "SOLVED":
		status.text += "   ·   " + title("PARTIAL")
	status.text += "\n" + title("THRESHOLD") % [k.k, k.minutes, k.eligible, k.methods]
	status.text += "   ·   " + title("BAND") % [k.minimum, k.maximum]
	for error: Dictionary in report.errors:
		status.text += "\n%s  %s" % [error.path, error.code]
	for item: Dictionary in report.plans:
		status.text += "\n\n" + title("CERT") % [item.method, item.hits, item.margin_s, item.tests, item.plan.start_min, item.gold]
		var prep := title("REST_NONE" if item.rest == "" else "REST_" + item.rest.to_upper())
		for stop: Dictionary in item.route:
			prep += " · " + title("SCOUT_AT") % [stop.site, stop.start, stop.end]
		status.text += "\n%s   %s   ·   %s   %s" % [title("PREP"), prep, title("FACTS"), ", ".join(item.facts)]
		var steps := PackedStringArray()
		for step: Array in item.plan.steps:
			steps.append("%s %s" % step)
		status.text += "\n" + " → ".join(steps)
		if item.plan.has("backup"):
			status.text += "   ·   A09 → B (A12)"
		var bag := PackedStringArray()
		for id: String in item.plan.bag:
			if item.plan.bag[id] > 0:
				bag.append("%s × %d" % [id, item.plan.bag[id]])
		status.text += "\n%s   %s" % [title("BAG"), ", ".join(bag) if not bag.is_empty() else "—"]
