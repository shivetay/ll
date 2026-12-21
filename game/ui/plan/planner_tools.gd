extends RefCounted

const World = preload("res://sim/time/world_time.gd")
const Solo = preload("res://sim/time/solo_time.gd")
const ROWS := 4
var panel := ""
var minute := 0
var first := 0
var large := false
var deck_open := false


func open_bag() -> void:
	panel = "bag"


func open_forecast() -> void:
	panel = "forecast"


func open_time(start: int) -> void:
	panel = "time"
	minute = start


func open_list(selected: int) -> void:
	panel = "list"
	first = maxi(0, selected) / ROWS * ROWS


func close() -> void:
	panel = ""


func _adjust(delta: int, low: int, high: int) -> void:
	minute = clampi(minute + delta, low, high)


func _apply(p: CanvasLayer) -> void:
	p.editor.choose(p.editor.entry, minute)
	close()


func _pick(p: CanvasLayer, i: int) -> void:
	p._select(i)
	deck_open = false
	close()


func _turn(offset: int) -> void:
	first += offset


func toggle_size() -> void:
	large = not large


func _date(p: CanvasLayer, at: int) -> String:
	return "D%d  %s" % [World.at(at).day, p._clock(at)]


func draw(p: CanvasLayer) -> void:
	var shade := ColorRect.new()
	shade.size = p.board.size
	shade.color = p.Board.INK
	p.board.add_child(shade)
	if panel == "forecast":
		shade.name = "ForecastShade"
		p.ForecastPanel.draw(p)
	elif panel == "confirm_launch":
		p.packing.confirm_view(p)
	elif panel == "bag":
		p.packing.draw(p)
	elif panel == "time":
		_time(p)
	else:
		_list(p)


func _time(p: CanvasLayer) -> void:
	var low: int = p.board.view.minute
	var high: int = low + World.DAY - 1 if p.board.view.rules.has("k4") else p.board.view.deadline - World.DAY
	p._label(Rect2(40, 20, 1200, 76), p._text("DATE") + "   " + _date(p, minute), 38, p.GOLD)
	for i in 3:
		var step: int = [1440, 60, 1][i]
		var key: String = ["Day", "Hour", "Minute"][i]
		var title: String = p._text(key.to_upper())
		var x := 76 + 384 * i
		p._button(key + "Minus", Rect2(x, 134, 360, 106), "−  " + title, _adjust.bind(-step, low, high), p.DARK, 28)
		p._button(key + "Plus", Rect2(x, 262, 360, 106), "+  " + title, _adjust.bind(step, low, high), p.GREEN, 28)
	p._label(Rect2(40, 402, 1200, 60), p._text("RETURN") + "   " + _date(p, (low if p.board.view.rules.has("k4") else minute) + World.DAY), 30)
	p._label(Rect2(40, 466, 1200, 60), p._text("DUE") + "   " + _date(p, p.board.view.deadline), 30, p.GOLD)
	p._button("Cancel", Rect2(76, 564, 540, 108), p._text("CANCEL"), close, p.DARK, 28)
	if minute >= low and minute <= high:
		p._button("ApplyTime", Rect2(640, 564, 564, 108), p._text("APPLY"), _apply.bind(p), p.GREEN, 28)


## Potwierdzenie musi dotyczyć tego samego celu i obejmować cały okres użycia.
func _stale(facts: Array, step: int) -> bool:
	var expired := {}
	var confirmed := {}
	for fact: Dictionary in facts:
		for use: Dictionary in fact.uses:
			if use.step != step:
				continue
			if use.confirmed:
				confirmed[fact.target] = true
			elif not use.current:
				expired[fact.target] = true
	for target: String in expired:
		if not confirmed.has(target):
			return true
	return false


func warning(p: CanvasLayer, i: int) -> String:
	var messages := PackedStringArray()
	if p.editor.conflicts.has(i):
		var hit: Dictionary = p.editor.conflicts[i]
		messages.append("%s · %s · %d s" % [p._text("MEETING"), p._text(hit.point), hit.tick])
	if _stale(p.editor.result.get("forecast", {}).get("facts", []), i + 1):
		messages.append(p._text("STALE"))
	for issue: Dictionary in p.editor.result.errors:
		if issue.path == "/plan/steps/%d" % i:
			messages.append(p._text(issue.code))
	return "  /  ".join(messages)


func _list(p: CanvasLayer) -> void:
	var count: int = p.editor.steps.size()
	p._label(Rect2(20, 12, 650, 96), "%s   ·   %d" % [p._text("LIST"), count], 34, p.GOLD)
	p._button("TextSize", Rect2(700, 12, 540, 96), p._text("SIZE") + ("  −" if large else "  +"), toggle_size, p.DARK, 28)
	if count == 0:
		p._label(Rect2(40, 250, 1200, 96), p._text("NO_STEPS"), 32)
	for i in range(first, mini(first + ROWS, count)):
		var line := "%d.  %s" % [i + 1, p._step_name(p.editor.steps[i])]
		if i < p.board.trial.size() and not p.board.trial[i].get("retreat", false):
			var q: Dictionary = p.board.trial[i]
			line += "     %d–%d s" % [q.start_s, q.get("action_start_s", q.end_s)]
			if q.has("action_start_s"):
				line += "   →   B · %s  %d–%d s" % [p._step_name([q.action, q.target]), q.action_start_s, q.end_s]
		var reason := warning(p, i)
		if reason != "":
			line += "\n" + reason
		p._button("Row%d" % i, Rect2(40, 126 + (i - first) * 114, 1200, 98), line,
			_pick.bind(p, i), p.RED if reason != "" else p.DARK, 30 if large else 23)
	p._button("Back", Rect2(40, 590, 370, 106), p._text("BACK"), close, p.DARK, 26)
	if first > 0:
		p._button("ListPrev", Rect2(440, 590, 380, 106), p._text("PREV"), _turn.bind(-ROWS), p.DARK, 26)
	if first + ROWS < count:
		p._button("ListNext", Rect2(840, 590, 400, 106), p._text("MORE"), _turn.bind(ROWS), p.GREEN, 26)


func footer(p: CanvasLayer) -> void:
	var view = p.board.view
	var info := "%s  %d s    ·    %s  %s" % [p._text("VISIT_TIME"), view.window[1], p._text("DUE"), _date(p, view.deadline)]
	var solo := Solo.new(p.editor.start, view.rules.fatigue, view.rules.gold)
	var forecast: Dictionary = p.editor.result.get("forecast", {})
	if forecast.has("active") and solo.visit(1, forecast.active, 0):
		info += "    ·    F %d → %d" % [view.rules.fatigue, solo.fatigue]
	if view.rules.has("patrol"):
		info = info.replace("    ·    F", "\nF")
		p._label(Rect2(10, 616, 476, 96), info, 22 if large else 19, p.GOLD)
		p._button("Forecast", Rect2(502, 616, 232, 96), p.ForecastPanel.caption(p), open_forecast, p.GREEN, 21)
	else:
		p._label(Rect2(10, 620, 724, 94), info, 24 if large else 21, p.GOLD)
	p._button("List", Rect2(750, 616, 236, 96), p._text("LIST"), open_list.bind(p.editor.selected), p.DARK, 24)
	p._button("OpenDeck", Rect2(1002, 616, 266, 96), p._text("DECK"), p._point.bind(p.target), p.GREEN, 24)


## Na szerokim ekranie pokaż tylko publiczne punkty następnej minuty.
func side_panel(p: CanvasLayer, tick: int) -> void:
	var panel := ColorRect.new()
	panel.position = Vector2(1288, 118)
	panel.size = Vector2(164, 480)
	panel.color = p.Board.INK
	p.board.add_child(panel)
	p._label(Rect2(1288, 128, 164, 54), p._text("PATROL"), 24, p.GOLD)
	for i in 7:
		var at := tick + i * 10
		var point: String = p.editor.patrol_at(at)
		var title: String = "?" if point == "" else p._text(point)
		p._label(Rect2(1288, 186 + i * 56, 164, 48), "%d s · %s" % [at, title], 19)
