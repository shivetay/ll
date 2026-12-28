@tool
extends RefCounted

const Timing = preload("zone_timing.gd")
const Solo = preload("solo_time.gd")
const SECONDS := {"GET_KEY":Timing.ACTION,"GIVE_BACK":Timing.ACTION,"TAKE":Timing.ACTION,
	"OPEN":Timing.DOOR.key,"FORCE":Timing.DOOR.force,"DISTRACT":Timing.DISTRACT}


static func valid(run: Variant, id: String, method: String, reasons: Array, window := 1800, fatigue := 0) -> bool:
	if not run is Dictionary or run.get("id") != id or not run.get("spent") is bool \
			or not run.get("steps") is Array or run.steps.is_empty() or not run.get("code") is String:
		return false
	var seconds := SECONDS.duplicate()
	if fatigue >= 50:
		var clock := Solo.new(0,fatigue)
		for action in ["OPEN","FORCE","DISTRACT"]:
			seconds[action] = clock.physical(SECONDS[action])[2]
	var expected := sequence(method)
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
				or not _integer(step[1],previous,window-1) \
				or not _integer(step[2],step[1],window if label == "STOP" else window-1):
			return false
		if label in ["ENTER","EXIT","STOP","QUIET"] and step[1] != previous:
			return false
		if label == "STOP":
			return _interruption(run,method,expected[i],previous,int(step[2]),window,used,seconds)
		if label != "ENTER" and step[1] == step[2]:
			return false
		if label in seconds and step[2]-step[1] != seconds[label]:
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
		end: int, window: int, used: bool, seconds: Dictionary) -> bool:
	if (run.code == "TIME_WINDOW") != (end == window):
		return false
	if method == "quiet" and action == "TAKE" and run.get("interrupted_at") != previous:
		return false
	if not run.has("interrupted_at"):
		return run.spent == used and run.code == "TIME_WINDOW"
	if not seconds.has(action) or not _integer(run.interrupted_at,previous,window-1):
		return false
	var elapsed := end-int(run.interrupted_at)
	if elapsed <= 0 or elapsed > seconds[action] or (elapsed < seconds[action] and end != window):
		return false
	if run.spent != (used or action in ["DISTRACT","FORCE"]):
		return false
	match run.code:
		"TIME_WINDOW": return true
		"KEY_LATE": return action == "GIVE_BACK" and end > Timing.KEY_DUE
		"NPC_UNAVAILABLE": return method == "distract" and (action == "DISTRACT" or (action == "TAKE" and end < previous+Timing.EFFECT))
		"NO_PLAN": return method == "distract" and action == "TAKE" and end >= previous+Timing.EFFECT
	return false


static func _integer(value: Variant, low: int, high: int) -> bool:
	return (value is int or value is float) and value >= low and value <= high and value == int(value)


static func sequence(choice: String) -> Array:
	match choice:
		"key": return ["ENTER","GET_KEY","OPEN","TAKE","GIVE_BACK","EXIT"]
		"force": return ["ENTER","FORCE","TAKE","EXIT"]
		"distract": return ["ENTER","DISTRACT","TAKE","EXIT"]
		"quiet": return ["ENTER","QUIET","TAKE","EXIT"]
	return ["ENTER","METHOD","TAKE","EXIT"]
