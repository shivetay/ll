extends RefCounted

const Summary = preload("res://core/offline/visit_summary.gd")
const Cursor = preload("replay_cursor.gd")
var cursor := Cursor.new()
var tab := "Result"
var rows := []
var reasons := []
var selected := -1
var first := 0
var comparison := []
var can_revise := false
var echo_days := 1
var playing_view := false


func setup(p: CanvasLayer) -> void:
	var report: Dictionary = p._report
	rows = p.report_rows(report)
	cursor.setup(rows, report.tick)
	comparison = compare(report, rows)
	reasons = Summary.reasons(report, rows)
	selected = Summary.divergence(report)
	if selected < 0 and not reasons.is_empty():
		selected = reasons[0].step


func _tab(name: String) -> void:
	tab = name


func _page(delta: int) -> void:
	first += delta


func _focus(p: CanvasLayer, i: int) -> void:
	selected = reasons[i].step
	var event: int = reasons[i].get("event", -1)
	if event >= 0:
		cursor.select_event(event)
	else:
		cursor.seek(reasons[i].tick)
	if not p._report.get("track", []).is_empty():
		p._show_route(true)
	else:
		tab = "Timeline"
		first = maxi(0, cursor.index) / 4 * 4


func _line(p: CanvasLayer, row: Dictionary) -> String:
	if row.has("result"):
		return p._text(row.result)
	if row.has("incident"):
		var e: Dictionary = row.incident
		var text: String = p._text(e.kind)
		if e.kind == "ALARM":
			text += " %d" % e.level
		if e.volume > 0:
			text += "  ·  %d/1000" % e.volume
		return text
	if row.has("decision"):
		var d: Dictionary = row.decision
		return "%s   ·   %s   ·   %s" % [p._text("STEP") % d.step, p._text(d.kind), p._text(d.reason)]
	if row.get("interrupted", false):
		return "%s   ·   %d s   ·   %s" % [p._text(row.action), row.end_s - row.start_s, p.tr("LOG_INTERRUPTED")]
	var line: String = p._step_name([row.action, row.target])
	line += "   ·   %d s" % (row.end_s - row.start_s)
	if row.get("attempt", 1) > 1:
		line += "   #%d" % row.attempt
	if row.get("origin", "PLAN") != "PLAN":
		line = p.tr("LOG_" + row.origin) + "   ·   " + line
	if row.has("roll"):
		line += "   %d %s %d" % [row.roll, "<" if row.roll < row.chance else "≥", row.chance]
	if row.get("skip", false):
		line += "   ·   " + p._text("SKIP")
	if row.get("amount", 0) > 0:
		line += "   ·   %s ×%d" % [p.tr("LOG_" + row.resource) if row.resource in ["slot", "gold"] else p._text(row.resource), row.amount]
	return line


func _box(p: CanvasLayer, box: Rect2, color: Color) -> void:
	var bg := ColorRect.new()
	bg.position = box.position
	bg.size = box.size
	bg.color = color
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.board.add_child(bg)


func draw(p: CanvasLayer) -> void:
	playing_view = false
	var r: Dictionary = p._report
	_box(p, Rect2(0, 0, 1280, 720), p.Board.INK)
	var place: String = p.tr("LOG_YARD" if r.courtyard else "LOG_CASTLE")
	if r.has("stage"):
		place = p.tr("K4_TITLE")+" · "+str(r.weight)+"%"
	var day: Dictionary = p.World.at(r.return_min)
	p._label(Rect2(36, 12, 1208, 58), "%s   /   %s   ·   %s   /   %s" % [
		place, p.tr("LOG_VISIT") % r.number, p.tr("LOG_BACK") % [day.day, day.clock / 60, day.clock % 60],
		p.tr("LOG_" + r.contract)], 25, p.GOLD)
	var tabs := ["Result", "Balance", "Timeline"]
	if ProfileService.is_ready and ProfileService.slots.store.data.state.get("echoes",{}).has(r.get("visit_id","")):
		tabs.append("Echo")
	var stride := 1220 / tabs.size()
	for i in tabs.size():
		var key: String = tabs[i]
		p._button(key, Rect2(40 + i * stride, 86, stride-18, 96), p.tr("LOG_" + key), _tab.bind(key),
			p.GOLD if tab == key else p.DARK, 26)
	match tab:
		"Echo": _echo(p,r)
		"Result":
			_result(p, r)
		"Balance":
			_balance(p, r)
		"Timeline":
			_timeline(p)
	p._button("Notebook", Rect2(40, 590, 338, 100), p.tr("K4_TITLE" if r.has("stage") else "REC_TITLE"), p._back, p.DARK, 26)
	if not r.get("track", []).is_empty():
		p._button("Route", Rect2(398, 590, 378, 100), p.tr("LOG_ROUTE"), p._show_route.bind(true), p.GREEN, 25)
	else:
		p._label(Rect2(398, 590, 378, 100), p.tr("LOG_MISSING"), 22)
	if can_revise:
		p._button("Revise", Rect2(796, 590, 444, 100), p.tr("LOG_FIX") % (maxi(0, selected) + 1),
			p.revision_requested.emit.bind(r.visit_id, maxi(0, selected)), p.GREEN, 25)
	else:
		var status := "LOG_CLOSED" if r.contract != "ACTIVE" else "LOG_HISTORY"
		p._label(Rect2(796, 590, 444, 100), p.tr(status), 23, p.GOLD)


func _result(p: CanvasLayer, r: Dictionary) -> void:
	_box(p, Rect2(40, 204, 510, 362), Color("19262b"))
	var color := Color("9cdaca") if r.outcome == "SUCCESS" else Color("f1bd80")
	p._label(Rect2(52, 220, 486, 72), p.tr("LOG_" + r.outcome), 39, color)
	p._label(Rect2(52, 296, 486, 48), "%s %d   ·   %d s" % [p._text("ALARM"), r.peak_alarm, r.tick], 25)
	p._label(Rect2(52, 344, 486, 52), p.tr("LOG_GOLD") % [r.gold_before, r.kit.gold], 26, p.GOLD)
	var diff := Summary.divergence(r)
	var hint: String = p.tr("LOG_DIFF") % (diff + 1) if diff >= 0 else p.tr("LOG_MATCH")
	p._label(Rect2(52, 408, 486, 50), hint, 22)
	var detail: String = p._text(r.code)
	if r.outcome == "PARTIAL":
		detail = p.tr("LOG_DISCRETION")
	elif r.contract == "FAILED":
		detail = p.tr("LOG_LIMIT" if r.number == 2 else "LOG_LATE")
	if r.has("stage"):
		detail = p.tr("K4_RESULT_"+r.contract) % r.vigilance
	if r.contract == "FAILED" and ProfileService.is_ready:
		var store := ProfileService.slots.store
		var bill: Dictionary = store.data.state.get("billing",{}).get("entries",{}).get(r.visit_id,{})
		if bill.get("losses",0) >= 2 and r.get("owner",r.get("player",{}).get("id","")) == store.id:
			detail = p.tr(advice(r))
	p._label(Rect2(52, 464, 486, 82), detail, 20, p.GOLD).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if reasons.is_empty():
		p._label(Rect2(576, 263, 660, 160), p.tr("LOG_QUIET"), 26, color)
	for i in reasons.size():
		var reason: Dictionary = reasons[i]
		var line := "%s   ·   %d s\n%s" % [p._text("STEP") % (reason.step + 1), reason.tick, p._text(reason.key)]
		p._button("Cause%d" % i, Rect2(576, 204 + 125 * i, 664, 108), line, _focus.bind(p, i), p.DARK, 22)


## Wskazówka korzysta tylko z ujawnionego wyniku i planu gracza.
static func advice(r: Dictionary) -> String:
	if r.get("stage") == "signature":
		return "STORM_TALK"
	if r.get("stage") == "copy":
		return "STORM_COPY"
	if r.get("peak_alarm",0) >= 2 or r.code == "CAUGHT":
		var limit: int = r.get("tick",2147483647)
		for event: Dictionary in r.get("security",[]):
			if event.level >= 2:
				limit = mini(limit,event.tick)
		for row: Dictionary in r.get("timeline",[]):
			if row.action == "run" and row.start_s < limit and not row.get("skip",false):
				return "STORM_QUIET"
		return "STORM_ALARM"
	if r.code in ["LATE_ESCAPE","WINDOW_CLOSED","TIMEOUT"]:
		return "STORM_TIME"
	return "STORM_PATH"


func receipt(entries: Dictionary, id: String) -> Array:
	if not entries.has(id):
		return []
	var e: Dictionary = entries[id]
	var a: Array = e.before
	var b: Array = e.after
	var lines := [tr("BILL_GOLD") % [a[0],b[0],e.fine],
		"XP %d → %d   ·   R %d → %d   ·   H %d → %d" % [a[1],b[1],a[2],b[2],a[3],b[3]],
		tr("BILL_"+e.loot.to_upper()) + "   ·   " + tr("BILL_PICK") % ("—" if e.lost == "" else "#"+e.lost)]
	if e.bags > 0:
		lines[2] += "   ·   " + tr("BILL_BAGS") % e.bags
	if e.get("storm",false):
		lines.append(tr("STORM_RATE"))
	if e.get("hugo",0) > 0:
		lines.append(tr("BILL_HUGO") % e.hugo)
	if entries.has(id+"/abandoned"):
		var close: Dictionary = entries[id+"/abandoned"]
		lines.append(tr("STORM_WAIVED") if close.reason == "waived" else tr("BILL_ABANDON") % [close.before[2],close.after[2]])
	return lines


func _balance(p: CanvasLayer, r: Dictionary) -> void:
	var lines := [p.tr("LOG_GOLD") % [r.gold_before, r.kit.gold],
		p._text("BAG_RECEIPT") % [r.kit.spent, r.kit.refund],
		p.tr("LOG_FATIGUE") % [r.fatigue_before, r.fatigue, r.active, r.kit.peak],
		p.tr("LOG_DURATION") % [r.tick / 60, r.tick % 60]]
	if ProfileService.is_ready:
		var store := ProfileService.slots.store
		var owner: String = r.get("owner",r.get("player",{}).get("id",""))
		if owner == store.id:
			var entries: Dictionary = store.data.state.get("billing",{}).get("entries",{})
			lines.append_array(receipt(entries,r.visit_id))
	var stride := 352 / lines.size()
	for i in lines.size():
		p._label(Rect2(40, 210 + i * stride, 660, stride), lines[i], 22, p.GOLD if i % 2 == 0 else p.PAPER)
	_box(p, Rect2(710, 208, 530, 350), Color("19262b"))
	p._label(Rect2(724, 222, 502, 68), p.tr("LOG_NOTES"), 28, p.GOLD)
	if r.has("seal"):
		p._label(Rect2(723,484,504,64),p.tr("K4_INTACT" if r.seal else "K4_BROKEN"),21,p.GOLD)
	if r.knowledge.is_empty():
		p._label(Rect2(724, 320, 502, 70), p.tr("LOG_NONE"), 23)
	for i in r.knowledge.size():
		var fact: Dictionary = r.knowledge[i]
		var text: String = p._text(fact.topic.to_upper()) + "   ·   " + p.tr("LOG_" + fact.status)
		p._label(Rect2(724, 312 + i * 86, 502, 78), text, 22)


## Zdarzenie świata nie zużywa pozycji na liście intencji.
static func compare(report: Dictionary, events: Array) -> Array:
	var result := []
	var seen := {}
	for i in events.size():
		var row: Dictionary = events[i]
		var step: int = row.get("plan_index", -1)
		if row.has("decision"):
			step = row.decision.step - 1
		if row.get("origin", "") in ["RETURN", "REFLEX"] or step >= report.steps.size():
			step = -1
		if step >= 0:
			seen[step] = true
		result.append({"step": step, "event": i})
	for i in report.steps.size():
		if not seen.has(i):
			result.append({"step": i, "event": -1})
	return result


func _timeline(p: CanvasLayer) -> void:
	var total := comparison.size()
	for i in range(first, mini(total, first + 4)):
		var y := 202 + (i - first) * 92
		_box(p, Rect2(40, y, 980, 82), Color("19262b"))
		var step: int = comparison[i].step
		var event: int = comparison[i].event
		if step >= 0:
			p._label(Rect2(50, y, 336, 82), "%d  ·  %s" % [step + 1, p._step_name(p._report.steps[step])], 19, p.GOLD)
		var text: String = p.tr("LOG_SKIPPED")
		if event >= 0:
			text = "%d s    %s" % [cursor.events[event], _line(p, rows[event])]
		p._label(Rect2(394, y, 610, 82), text, 20).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if first > 0:
		p._button("ReportPrev", Rect2(1040, 210, 200, 150), p._text("PREV"), _page.bind(-4))
	if first + 4 < total:
		p._button("ReportNext", Rect2(1040, 390, 200, 150), p._text("MORE"), _page.bind(4))


## Próba korzysta wyłącznie z wierszy prognozy i zachowuje automatyczne tempo trasy.
func start_trial(p: CanvasLayer) -> void:
	rows = p.report_rows(p._report, true)
	cursor.setup(rows, p._report.tick)
	cursor.speed = int(p.Route.SPEED)
	cursor.playing = true


func draw_trial(p: CanvasLayer) -> void:
	playing_view = true
	p._label(Rect2(80, 4, 1120, 52), p._text("ROUTE"), 32, p.GOLD)
	_add_captions(p)
	_update(p)


func _add_captions(p: CanvasLayer) -> void:
	var captions: Label = p._label(Rect2(40, 55, 1200, 48), "", 18, p.PAPER)
	captions.name = "Captions"
	captions.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	captions.add_theme_constant_override("outline_size", 5)


func draw_player(p: CanvasLayer) -> void:
	playing_view = true
	var route := preload("res://ui/castle/route_preview.gd").new()
	route.name = "Playback"
	p.board.add_child(route)
	route.setup(p._report, p._report.move_seconds)
	route.set_process(false)
	p._label(Rect2(40, 8, 580, 72), p._text("DASHED"), 23, p.GOLD)
	p._label(Rect2(660, 8, 580, 72), p._text("ACTUAL"), 23, route.LINE)
	_add_captions(p)
	var event: Label = p._label(Rect2(40, 450, 1200, 50), "", 21, p.GOLD)
	event.name = "Event"
	var slider := HSlider.new()
	slider.name = "Seek"
	slider.accessibility_name = p.tr("LOG_SEEK")
	slider.position = Vector2(48, 492)
	slider.size = Vector2(1184, 96)
	slider.max_value = p._report.tick
	slider.step = 1
	slider.value_changed.connect(_seek.bind(p))
	p.board.add_child(slider)
	p._button("Summary", Rect2(40, 594, 210, 98), p._text("REPORT"), p._show_route.bind(false))
	p._button("PrevEvent", Rect2(266, 594, 242, 98), p.tr("LOG_PREV"), _jump.bind(p, -1))
	p._button("Play", Rect2(524, 594, 210, 98), p.tr("LOG_PLAY"), _toggle.bind(p), p.GREEN, 25)
	p._button("Speed", Rect2(750, 594, 144, 98), "×%d" % cursor.speed, cursor.faster, p.DARK, 26)
	p._button("NextEvent", Rect2(910, 594, 330, 98), p.tr("LOG_NEXT"), _jump.bind(p, 1))
	_update(p)


func _toggle(p: CanvasLayer) -> void:
	cursor.toggle()
	if not cursor.playing and p.sound != null:
		p.sound.stop_effects()


func _jump(p: CanvasLayer, direction: int) -> void:
	cursor.jump(direction)
	if p.sound != null:
		p.sound.stop_effects()


func _seek(value: float, p: CanvasLayer) -> void:
	if p.sound != null:
		p.sound.stop_effects()
	cursor.seek(value)
	_update(p)


func pause(p: CanvasLayer) -> void:
	if playing_view and cursor.playing:
		cursor.playing = false
		_update(p)


func advance(p: CanvasLayer, delta: float) -> void:
	if cursor.playing:
		cursor.advance(delta)
		var cues := cursor.take_sounds(rows, delta)
		if p.sound != null and not p.sound.counting:
			for id in cues:
				p.sound.play(id)
		_update(p)
	elif cursor.sounds.elapse(delta):
		_update_captions(p)


func _update_captions(p: CanvasLayer) -> void:
	var show_text: bool = p.sound != null and p.sound.options.text and not p.sound.counting
	p.board.get_node("Captions").text = cursor.sounds.caption() if show_text else ""


func _update(p: CanvasLayer) -> void:
	_update_captions(p)
	var route: Node2D = p.board.get_node("Playback")
	route.seek(cursor.seconds)
	if p._memory_trial:
		## Pozwól dokończyć animację reakcji po ostatnim tiku.
		if cursor.seconds < cursor.end:
			route.set_process(false)
		return
	route.set_process(false)
	p.board.get_node("Seek").set_value_no_signal(cursor.seconds)
	p.board.get_node("PrevEvent").disabled = not cursor.can_jump(-1)
	p.board.get_node("NextEvent").disabled = not cursor.can_jump(1)
	var play: Button = p.board.get_node("Play")
	play.text = p.tr("LOG_PAUSE" if cursor.playing else "LOG_PLAY")
	play.accessibility_name = play.text
	var text := ""
	if cursor.index >= 0:
		text = "%d / %d    ·    %s" % [cursor.index + 1, rows.size(), _line(p, rows[cursor.index])]
	p.board.get_node("Event").text = text


func _day(change: int) -> void:
	echo_days = clampi(echo_days+change,1,7)


func _echo(p: CanvasLayer,r: Dictionary) -> void:
	var view := ProfileService.Player.Echo.snapshot(ProfileService.slots.store.data.state,r.visit_id,echo_days)
	if view.is_empty():
		return
	var lines := preload("res://ui/boot/echo_panel.gd").lines(view)
	var titles := [p.tr("ECHO_THEN"),p.tr("ECHO_NOW"),p.tr("ECHO_FORECAST") % echo_days]
	for i in 3:
		var x := 40+406*i
		_box(p,Rect2(x,207,386,184),Color("19262b"))
		p._label(Rect2(x,214,386,54),titles[i],25,p.GOLD)
		p._label(Rect2(x,274,386,54),lines[i],22)
		p._label(Rect2(x,329,386,54),"H %d" % (view.then.heat if i == 0 else view.heat),22)
	p._button("LessDays",Rect2(40,428,190,108),"− 1",_day.bind(-1))
	p._button("MoreDays",Rect2(1050,428,190,108),"+ 1",_day.bind(1))
	var hint: String = p.tr("ECHO_FORECAST_INFO")
	if view.contract == "ACTIVE" and view.forecast >= 25:
		hint += "\n"+p.tr("ECHO_INSPECTION") % preload("res://sim/ai/visit_security.gd").cadence(view.forecast)
	p._label(Rect2(242,410,796,144),hint,21,p.GOLD)
