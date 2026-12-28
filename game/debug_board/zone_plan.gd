extends RefCounted

## Szkic dotyczy jednej oferty. Przechowuje wyłącznie decyzje gracza.
const VISIT := 1440
const WINDOW := 30
const LIMIT := 32
var stage := 0
var entry := []
var method := ""
var equipped := false
var history: Array[Dictionary] = []


static func methods(card: Dictionary) -> Array:
	return ["quiet","distract"] if card.family == "market" else ["key","force"]


static func entrances(data: Dictionary) -> Array:
	var result: Array = data.entries.duplicate(true)
	if data.has("gate"):
		result.append(data.gate.duplicate())
	return result


func blocked(card: Dictionary, data: Dictionary, minute: int, choice: String) -> String:
	if choice not in methods(card):
		return "BAD_METHOD"
	if choice == "force" and not equipped:
		return "NO_TOOL"
	if choice == "distract":
		if not equipped:
			return "NO_LURE"
		if not data.has("work") or data.work[1] <= minute or data.work[0] >= minute+WINDOW:
			return "NO_WORK"
	return ""


func status(card: Dictionary, data: Dictionary, minute: int) -> String:
	if minute+VISIT > card.recon.start+card.hours*60:
		return "LATE"
	if not data.has("gate"):
		return "NEED_SCOUT"
	if entry not in entrances(data):
		return "PICK_GATE"
	if method.is_empty():
		return "PICK_METHOD"
	var reason := blocked(card,data,minute,method)
	return "DRAFT" if reason.is_empty() else reason


func _remember() -> void:
	if history.size() >= LIMIT:
		history.pop_front()
	history.append({"entry":entry.duplicate(),"method":method,"equipped":equipped})


func choose_entry(data: Dictionary, point: Array) -> void:
	if point != entry and point in entrances(data):
		_remember()
		entry = point.duplicate()


func choose_method(card: Dictionary, data: Dictionary, minute: int, choice: String) -> void:
	if choice != method and blocked(card,data,minute,choice).is_empty():
		_remember()
		method = choice


func toggle_gear() -> void:
	_remember()
	equipped = not equipped
	if not equipped and method in ["distract","force"]:
		method = ""


func undo() -> void:
	if history.is_empty():
		return
	var prior: Dictionary = history.pop_back()
	entry = prior.entry
	method = prior.method
	equipped = prior.equipped


func clear() -> void:
	entry = []
	method = ""
	equipped = false
	history.clear()


## Cofnięcie nie może przywrócić wiedzy sprzed zmiany czasu.
func sync(card: Dictionary, data: Dictionary, minute: int, next_stage: int) -> void:
	if stage != next_stage:
		history.clear()
		stage = next_stage
	if entry not in entrances(data):
		entry = []
	if not method.is_empty() and not blocked(card,data,minute,method).is_empty():
		method = ""


func steps() -> Array:
	match method:
		"key": return ["ENTER","GET_KEY","OPEN","TAKE","GIVE_BACK","EXIT"]
		"force": return ["ENTER","FORCE","TAKE","EXIT"]
		"distract": return ["ENTER","DISTRACT","TAKE","EXIT"]
		"quiet": return ["ENTER","QUIET","TAKE","EXIT"]
	return ["ENTER","METHOD","TAKE","EXIT"]
