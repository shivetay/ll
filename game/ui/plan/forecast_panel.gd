extends RefCounted


static func caption(p: CanvasLayer) -> String:
	var s: Dictionary = p.forecast.summary
	var title: String = p._text("FORECAST")
	if not p.editor.result.errors.is_empty():
		return title + "\n" + p._text("F_FIX")
	if s.is_empty():
		return title + "\n" + p._text("F_NONE" if p.forecast.failed else "F_WORK")
	return "%s\n%s  %d/%d" % [title, p._text("F_WIN"), s.success, s.count]


static func _ratio(n: int, total: int) -> String:
	return "%d/%d  ·  %d%%" % [n, total, roundi(100.0 * n / total)]


static func _column(p: CanvasLayer, x: int, title: String, s: Dictionary, unavailable: bool) -> void:
	var bg := ColorRect.new()
	bg.position = Vector2(x, 86)
	bg.size = Vector2(596, 424)
	bg.color = p.DARK
	p.board.add_child(bg)
	p._label(Rect2(x, 92, 596, 40), title, 26, p.GOLD)
	if s.is_empty():
		p._label(Rect2(x, 205, 596, 80), p._text("F_NONE" if unavailable else "F_WORK"), 28)
		return
	var wins := _ratio(s.success, s.count)
	if s.success == s.count:
		wins = "%s  ·  %d/%d" % [p._text("F_ALL"), s.success, s.count]
	p._label(Rect2(x, 137, 596, 42), p._text("F_WIN") + "   " + wins, 27, Color("9cdaca"))
	var caught: String = p._text("F_NONE") if s.caught < 0 else _ratio(s.caught, s.count)
	var lines := [
		"%s   %d–%d%%" % [p._text("F_RANGE"), s.range[0], s.range[1]],
		p._text("CAUGHT") + "   " + caught,
		p._text("F_LATE") + "   " + _ratio(s.late, s.count),
		"%s  %d/%d    ·    %s  %d" % [p._text("B"), s.backup, s.count, p._text("F_SAVED"), s.saved],
		"%s   %d / %d s" % [p._text("F_TIME"), s.typical, s.latest],
		"%s   %d" % [p._text("F_TOOLS"), s.tools],
		p._text("F_UNKNOWN"), p._text("F_" + s.uncertainty)]
	for i in lines.size():
		p._label(Rect2(x, 182 + i * 39, 596, 39), lines[i], 22, p.GOLD if i >= 6 else p.PAPER)


## Wynik może nadejść między naciśnięciem i puszczeniem przycisku.
static func redraw(p: CanvasLayer) -> void:
	for child in p.board.get_children():
		if child is Label or (child is ColorRect and child.name != &"ForecastShade"):
			p.board.remove_child(child)
			child.queue_free()
	draw(p, true)


static func draw(p: CanvasLayer, results_only := false) -> void:
	var task: RefCounted = p.forecast
	var comparing: bool = not task.pinned.is_empty()
	var title: String = p._text("FORECAST")
	if not task.summary.is_empty():
		title += "   ·   %s  %d/16" % [p._text("F_PRELIM" if task.summary.count < 16 else "F_SAMPLES"), task.summary.count]
	p._label(Rect2(24, 6, 1232, 70), title, 32, p.GOLD)
	var invalid: bool = task.failed or not p.editor.result.errors.is_empty()
	if comparing:
		_column(p, 32, "A  ·  %s  ·  %s" % [p._text("F_STORED"), p._clock(task.pinned.start_min)], task.baseline, invalid or task.invalid_baseline)
		_column(p, 652, "B  ·  %s  ·  %s" % [p._text("F_NOW"), p._clock(p.editor.start)], task.summary, invalid)
	else:
		_column(p, 32, p._text("F_NOW"), task.summary, invalid)
		p._label(Rect2(652, 98, 596, 52), p._text("F_CAUSES"), 26, p.GOLD)
		var causes: Array = task.summary.get("causes", [])
		if causes.is_empty() and not task.summary.is_empty():
			p._label(Rect2(652, 220, 596, 80), p._text("F_OK"), 24)
		for i in causes.size():
			var cause: Dictionary = causes[i]
			var text := "%s  ·  %s  ·  %d/%d\n%s" % [p._text(cause.category), p._text("STEP") % cause.step, cause.count,
				task.summary.count, p._text(cause.reason)]
			p._label(Rect2(652, 158 + 106 * i, 596, 96), text, 23)
	p._label(Rect2(20, 514, 1240, 38), p._text("F_NOTE"), 21, p.GOLD)
	if comparing and not task.summary.is_empty() and not task.baseline.is_empty():
		for i in 2:
			var stats: Dictionary = task.baseline if i == 0 else task.summary
			var detail: String = p._text("F_OK")
			if not stats.causes.is_empty():
				var cause: Dictionary = stats.causes[0]
				detail = "%s · %s · %s · %d/%d" % [p._text(cause.category), p._text("STEP") % cause.step, p._text(cause.reason), cause.count, stats.count]
			p._label(Rect2(32 + i * 620, 552, 596, 38), detail, 20)
	else:
		p._label(Rect2(20, 552, 1240, 38), p._text("F_PAIR" if comparing else "F_TIP"), 20)
	if results_only:
		return
	p._button("Back", Rect2(32, 606, 574, 100), p._text("BACK"), p.tools.close, p.DARK, 26)
	if comparing or not invalid:
		p._button("Pin", Rect2(626, 606, 622, 100), p._text("F_CLEAR" if comparing else "F_PIN"),
			p._pin, p.GREEN, 26)
