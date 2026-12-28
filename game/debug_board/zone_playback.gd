extends RefCounted

const Run = preload("res://sim/time/zone_run.gd")
const Plan = preload("zone_plan.gd")
const Sketch = preload("sketch.gd")
var cursor := 0
var active := {}


static func valid(run: Variant, id: String, method: String, reasons: Array, window := 1800) -> bool:
	return Run.valid(run,id,method,reasons,window)


func begin(board: RefCounted) -> bool:
	var report: Dictionary = board.planner.report(board)
	active = report.get("run",{})
	cursor = 0
	return not active.is_empty()


## Każde rysowanie ma własny arkusz, również po restarcie tego samego skoku.
func _control(h: Control, sheet_id: int, action: String) -> void:
	if not h.is_visible_in_tree() or h.page != "SampleRun" or h.running \
			or h.sheet.get_instance_id() != sheet_id or not h._has_samples():
		return
	if h.sample_board.planner.report(h.sample_board).get("run") != active:
		h._back()
		return
	match action:
		"Back": h._back()
		"Edit": h._go("SamplePlan")
		"Continue":
			cursor = (cursor+1)%active.steps.size()
			h.draw_page()


static func _clock(tick: int) -> String:
	return "%02d:%02d" % [tick/60,tick%60]


func draw(h: Control, board: RefCounted) -> void:
	if active.is_empty() or board.planner.report(board).get("run") != active:
		h._back()
		return
	var card: Dictionary = board.current()
	var plan: Plan = board.planner.drafts[card.source_id]
	var steps: Array = active.steps
	var last := cursor == steps.size()-1
	var gate := Sketch.cell_name(plan.entry)
	var title: String = board.text(card.family)+"   ·   "+board.text(plan.method)+"   ·   "+gate
	h.panel(Rect2(24,22,1232,676),Color("10191cf5"))
	h.label(Rect2(46,37,845,66),title,34,h.GOLD,true)
	h.label(Rect2(908,37,324,66),board.text("RUN_CLOCK") % _clock(steps[cursor][2]),26)
	h.panel(Rect2(48,114,648,414),h.INK)
	var seen := []
	for i in cursor+1:
		var step: Array = steps[i]
		var y := 120+i*67
		seen.append(step[0])
		if i == cursor:
			h.panel(Rect2(54,y,636,62),h.RED if step[0] == "STOP" else h.TEAL)
		h.label(Rect2(62,y,60,62),"%02d" % (i+1),22,h.GOLD,true)
		h.label(Rect2(124,y,291,62),board.text(step[0]),23).name = "Action%d" % i
		var interval := _clock(step[2]) if step[1] == step[2] else _clock(step[1])+" – "+_clock(step[2])
		h.label(Rect2(423,y,254,62),interval,22,h.MUTED).name = "Time%d" % i
	var status := "RUN_PROGRESS"
	if last:
		status = "RUN_SUCCESS" if active.code == "SUCCESS" else "RUN_FAILURE"
	h.label(Rect2(720,113,504,70),board.text(status),33,h.GOLD,true).name = "Outcome"
	if last:
		var details := [board.text("RUN_TAKEN" if "TAKE" in seen else "RUN_EMPTY")]
		if plan.method == "key":
			details.append(board.text("RUN_RETURNED" if "GIVE_BACK" in seen else
				("RUN_HELD" if "GET_KEY" in seen else "RUN_NO_KEY")))
		var gear := "RUN_UNUSED"
		if active.spent:
			gear = "RUN_TOOL" if plan.method == "force" else "RUN_LURE"
		details.append(board.text(gear))
		details.append(board.text("RUN_ESCAPED" if "EXIT" in seen else "RUN_NO_ESCAPE"))
		h.label(Rect2(720,186,504,211),"\n".join(details),24).name = "Effects"
		var note: String = board.text("REPORT_NOTE" if active.code == "SUCCESS" else "WHY_"+active.code)
		h.label(Rect2(720,410,504,115),note,21,h.MUTED).name = "Reason"
	else:
		h.label(Rect2(729,198,486,258),board.text("RUN_HELP"),25,h.MUTED)
	var sheet_id: int = h.sheet.get_instance_id()
	h.button("Back",Rect2(48,557,335,112),board.text("RUN_REPORT"),_control.bind(h,sheet_id,"Back"))
	h.button("Edit",Rect2(398,557,359,112),board.text("EDIT"),_control.bind(h,sheet_id,"Edit"),h.TEAL)
	h.button("Continue",Rect2(772,557,458,112),board.text("REPLAY" if last else "NEXT_STEP"),
		_control.bind(h,sheet_id,"Continue"),h.RED)
