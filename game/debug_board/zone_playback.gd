extends RefCounted

const Timing = preload("res://sim/time/zone_timing.gd")
const Plan = preload("zone_plan.gd")
const Sketch = preload("sketch.gd")
var cursor := 0
var active := {}


## Przykładowe profile po zwiadzie pozostają poniżej progu wydłużenia akcji.
const SECONDS := {"GET_KEY":Timing.ACTION,"GIVE_BACK":Timing.ACTION,"TAKE":Timing.ACTION,
	"OPEN":Timing.DOOR.key,"FORCE":Timing.DOOR.force,"DISTRACT":Timing.DISTRACT}


static func valid(run: Variant, id: String, method: String, reasons: Array, window := 1800) -> bool:
	if not run is Dictionary or run.get("id") != id or not run.get("spent") is bool \
			or not run.get("steps") is Array or run.steps.is_empty() or not run.get("code") is String:
		return false
	var expected := Plan.sequence(method)
	var success: bool = run.code == "SUCCESS"
	if run.size() != 4+int(run.has("interrupted_at")) or run.steps.size() > expected.size() \
			or (success and (run.steps.size() != expected.size() or run.has("interrupted_at"))) \
			or (not success and run.code not in reasons):
		return false
	var previous := 0
	var used := false
	for i in run.steps.size():
		var step: Variant = run.steps[i]
		var terminal: bool = i == run.steps.size()-1
		var label: String = "STOP" if terminal and not success else expected[i]
		if not step is Array or step.size() != 3 or step[0] != label \
				or not Plan.Recon._integer(step[1],previous,window-1) \
				or not Plan.Recon._integer(step[2],step[1],window if label == "STOP" else window-1):
			return false
		if label in ["ENTER","EXIT","STOP","QUIET"] and step[1] != previous:
			return false
		if label == "STOP":
			return _interruption(run,method,expected[i],previous,int(step[2]),window,used)
		if label != "ENTER" and step[1] == step[2]:
			return false
		if label in SECONDS and step[2]-step[1] != SECONDS[label]:
			return false
		if label == "GIVE_BACK" and step[2] > Timing.KEY_DUE:
			return false
		if method == "quiet" and label == "TAKE" and step[1] != previous:
			return false
		if method == "distract" and label == "TAKE" and step[2] >= previous+Timing.EFFECT:
			return false
		used = used or label in ["DISTRACT","FORCE"]
		previous = int(step[2])
	return run.spent == used


## STOP obejmuje również dojście. Tylko przerwanie wewnątrz akcji ma chwilę rozpoczęcia.
static func _interruption(run: Dictionary, method: String, action: String, previous: int,
		end: int, window: int, used: bool) -> bool:
	if (run.code == "TIME_WINDOW") != (end == window):
		return false
	if method == "quiet" and action == "TAKE" and run.get("interrupted_at") != previous:
		return false
	if not run.has("interrupted_at"):
		return run.spent == used and run.code == "TIME_WINDOW"
	if not SECONDS.has(action) or not Plan.Recon._integer(run.interrupted_at,previous,window-1):
		return false
	var elapsed := end-int(run.interrupted_at)
	if elapsed <= 0 or elapsed > SECONDS[action] or (elapsed < SECONDS[action] and end != window):
		return false
	if run.spent != (used or action in ["DISTRACT","FORCE"]):
		return false
	match run.code:
		"TIME_WINDOW": return true
		"KEY_LATE": return action == "GIVE_BACK" and end > Timing.KEY_DUE
		"NPC_UNAVAILABLE": return method == "distract" and (action == "DISTRACT" or (action == "TAKE" and end < previous+Timing.EFFECT))
		"NO_PLAN": return method == "distract" and action == "TAKE" and end >= previous+Timing.EFFECT
	return false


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
