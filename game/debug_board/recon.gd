extends RefCounted

const Sketch = preload("sketch.gd")
const TimeOfDay = preload("res://sim/time/world_time.gd")
const STAGES := ["CLIENT","SCOUTED","DAWN","EXPIRED"]
const ACTIONS := ["SCOUT","WAIT_DAWN","WAIT_GATE","RESET"]
var stage := 0


static func _integer(value: Variant, low: int, high: int) -> bool:
	return (value is int or value is float) and value >= low and value <= high and value == int(value)


static func _point(p: Variant) -> bool:
	return p is Array and p.size() == 2 and _integer(p[0],-1,6) and _integer(p[1],0,2)


static func valid(r: Variant, k: int) -> bool:
	if not r is Dictionary or r.size() != 6 or not _point(r.get("target")) or not _point(r.get("gate")):
		return false
	if not r.get("entries") is Array or r.entries.size() != (2 if k <= 10 else 1):
		return false
	var seen := [r.target]
	for p: Variant in r.entries+[r.gate]:
		if not _point(p) or p in seen:
			return false
		seen.append(p)
	if not _integer(r.get("start"),960,960) or not r.get("role") is String:
		return false
	if r.role.length() != 3 or not r.role.begins_with("N") or not r.role.substr(1).is_valid_int():
		return false
	return r.get("work") is Array and r.work.size() == 2 and _integer(r.work[0],1440,2879) \
		and _integer(r.work[1],1441,2880) and r.work[0] < r.work[1]


static func times(r: Dictionary) -> Array:
	var finish := int(r.start)+720
	return [int(r.start),finish,(finish/1440+1)*1440,finish+1440]


## Wyłącznie ta projekcja trafia do rysowania i opisów.
static func visible_at(r: Dictionary, minute: int) -> Dictionary:
	var t := times(r)
	var data := {"target":r.target,"entries":r.entries}
	if minute >= t[1] and minute < t[3]:
		data.gate = r.gate
	if minute >= t[1] and minute < t[2]:
		data.role = r.role
		data.work = r.work
	return data.duplicate(true)


static func _clock(minute: int) -> String:
	var clock: int = TimeOfDay.at(minute).clock
	return "%02d:%02d" % [clock/60,clock%60]


func _advance(h: Control) -> void:
	if h.is_visible_in_tree() and h.page == "SampleRecon":
		stage = (stage+1)%STAGES.size()
		if h._has_samples():
			h.sample_board.planner.sync(h.sample_board.current(),stage)
		h.draw_page()


func draw(h: Control, board: RefCounted, card: Dictionary) -> void:
	var minute: int = times(card.recon)[stage]
	var data := visible_at(card.recon,minute)
	h.panel(Rect2(18,16,822,688),Color("10191cf5"))
	h.panel(Rect2(848,16,414,688),Color("0d161bf5"))
	h.label(Rect2(42,32,774,60),board.text(card.family)+"   ·   "+board.text(card.family+"_GOAL"),36,h.GOLD,true)
	var map := Sketch.new()
	map.name = "Sketch"
	map.position = Vector2(39,112)
	map.size = Vector2(780,358)
	map.points = data
	h.sheet.add_child(map)
	var cells := PackedStringArray()
	for p: Array in data.entries:
		cells.append(Sketch.cell_name(p))
	h.label(Rect2(40,484,778,48),board.text("LEGEND") % [Sketch.cell_name(data.target),", ".join(cells)],24)
	var gate: String = board.text("FOUND") % Sketch.cell_name(data.gate) if data.has("gate") else board.text("FOG")
	h.label(Rect2(40,538,778,52),gate,24,h.GOLD).name = "Gate"
	var shift: String = board.text("NO_SHIFT")
	if data.has("role"):
		shift = board.text("SHIFT") % [board.text(data.role),_clock(data.work[0]),_clock(data.work[1])]
	h.label(Rect2(40,594,778,86),shift,22,h.PAPER).name = "Shift"
	h.label(Rect2(872,27,366,49),board.text("RECON"),34,h.GOLD,true)
	h.label(Rect2(872,76,366,46),board.text("DAY") % [TimeOfDay.at(minute).day,_clock(minute)],30).name = "Clock"
	h.label(Rect2(872,124,366,48),board.text(STAGES[stage]),24,h.GOLD,true).name = "Phase"
	h.label(Rect2(875,174,360,142),board.text("NOTE_"+STAGES[stage]),22,h.MUTED)
	h.button("Advance",Rect2(878,322,354,110),board.text(ACTIONS[stage]),_advance.bind(h),h.TEAL,25)
	h.button("Plan",Rect2(878,444,354,110),board.text("PLAN"),h._go.bind("SamplePlan"),h.RED,25)
	h.button("Back",Rect2(878,566,354,110),board.text("RETURN"),h._back)
