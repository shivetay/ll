extends RefCounted

const Playback = preload("zone_playback.gd")
const Plan = preload("zone_plan.gd")
const Sketch = preload("sketch.gd")
const REASONS := ["NO_PLAN","TIME_WINDOW","NPC_UNAVAILABLE","KEY_LATE","BAD_KEY",
	"FACT_UNAVAILABLE","LOCKED","MISSING_TARGET"]


static func identity(source_id: String, point: Array, method: String) -> String:
	return "%s/%d/%d/%s" % [source_id,point[0],point[1],method]


static func valid(card: Dictionary) -> bool:
	var rows: Variant = card.get("reports")
	if not rows is Array or rows.size() != card.recon.entries.size()+1:
		return false
	var points: Array = card.recon.entries+[card.recon.gate]
	for i in rows.size():
		var row: Variant = rows[i]
		if not row is Dictionary or row.size() != 2:
			return false
		for method in Plan.methods(card):
			var result: Variant = row.get(method)
			if not result is Dictionary or result.get("id") != identity(card.source_id,points[i],method):
				return false
			if not result.has("blocked") and not Playback.valid(result.get("run"),result.id,method,REASONS):
				return false
			if not _valid_result(result,int(card.k)):
				return false
	return true


static func _valid_result(r: Variant, k: int) -> bool:
	if not r is Dictionary:
		return false
	if r.has("blocked"):
		return r.size() == 2 and r.blocked in REASONS
	if r.size() != 9 or not r.get("failures") is Dictionary or not r.get("passed") is bool:
		return false
	for field in ["hits","fast","slow","margin","required"]:
		if not Plan.Recon._integer(r.get(field),-1,1800):
			return false
	var total := int(r.hits)
	for code in r.failures:
		if code not in REASONS or not Plan.Recon._integer(r.failures[code],1,32):
			return false
		total += int(r.failures[code])
	if total != 32 or r.hits < 0 or r.required != maxi(1,5-k/8)*60:
		return false
	if r.passed != (r.hits >= 23 and r.margin >= r.required):
		return false
	if r.hits == 0:
		return r.fast == 0 and r.slow == 0 and r.margin == -1
	return r.fast > 0 and r.fast <= r.slow and r.margin >= 0 and r.margin+r.slow <= 1800


static func lookup(plan: Plan, card: Dictionary, stage: int) -> Dictionary:
	if plan == null or stage != 1 or plan.stage != stage or plan.status(card,plan.minute()) != "DRAFT":
		return {}
	if not valid(card):
		return {}
	var index := Plan.entrances(plan.visible()).find(plan.entry)
	return card.reports[index].get(plan.method,{}).duplicate(true)


static func _time(seconds: int) -> String:
	return "%d:%02d" % [seconds/60,seconds%60]


static func _control(h: Control, sheet_id: int, execute: bool) -> void:
	if h.page != "SampleReport" or not h.is_visible_in_tree() or h.sheet.get_instance_id() != sheet_id:
		return
	if execute:
		h._go("SampleRun")
	else:
		h._back()


static func draw(h: Control, board: RefCounted, plan: Plan, result: Dictionary) -> void:
	h.panel(Rect2(54,24,1172,672),Color("10191cf5"))
	var title: String = board.text(board.current().family)+"   ·   "+board.text("ENTER")+" "+Sketch.cell_name(plan.entry)
	h.label(Rect2(90,45,1100,65),title+"   ·   "+board.text(plan.method),34,h.GOLD,true)
	var passed: bool = result.get("passed",false)
	h.panel(Rect2(90,126,1100,91),h.TEAL if passed else h.RED)
	var verdict := "PASS" if passed else "BELOW"
	if result.has("blocked"):
		verdict = "BLOCKED"
	h.label(Rect2(100,130,1080,80),board.text(verdict),36,h.PAPER,true).name = "Verdict"
	if result.has("blocked"):
		h.label(Rect2(105,250,1070,125),board.text("WHY_"+result.blocked),30).name = "Cause"
	else:
		var duration := "—"
		var margin := "—"
		if result.hits:
			duration = _time(result.fast)
			if result.slow != result.fast:
				duration += " – "+_time(result.slow)
			margin = _time(result.margin)
		var values := ["%d / 32" % result.hits,duration,margin]
		var fields := ["HITS","DURATION","MARGIN"]
		for i in fields.size():
			var x := 100+i*365
			h.label(Rect2(x,242,350,48),board.text(fields[i]),23,h.MUTED)
			h.label(Rect2(x,296,350,67),values[i],38,h.GOLD,true).name = fields[i]
		h.label(Rect2(108,374,1064,55),board.text("LIMITS") % _time(result.required),24)
		var causes := PackedStringArray()
		for code in result.failures:
			causes.append("%s × %d" % [board.text("WHY_"+code),result.failures[code]])
		if not causes.is_empty():
			h.label(Rect2(108,430,1064,112),"   ·   ".join(causes),20).name = "Cause"
	h.label(Rect2(92,554,358,110),board.text("REPORT_NOTE"),18,h.MUTED)
	h.button("Execute",Rect2(462,554,376,110),board.text("EXECUTE"),_control.bind(h,h.sheet.get_instance_id(),true),
		h.RED,25).disabled = not result.has("run")
	h.button("Back",Rect2(852,554,326,110),board.text("EDIT"),_control.bind(h,h.sheet.get_instance_id(),false),h.TEAL)
