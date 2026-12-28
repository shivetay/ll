extends RefCounted

## Szkic odczytuje wiedzę z własnej migawki oferty, nigdy z widoku innej karty.
const Recon = preload("recon.gd")
const VISIT := 1440
const WINDOW := 30
const LIMIT := 32
var _card: Dictionary
var stage := 0
var entry := []
var method := ""
var equipped := false
var history: Array[Dictionary] = []


func _init(card: Dictionary) -> void:
	_card = card.duplicate(true)


func matches(card: Dictionary) -> bool:
	return _card == card


func minute() -> int:
	return Recon.times(_card.recon)[stage]


func visible() -> Dictionary:
	return Recon.visible_at(_card.recon,minute())


static func methods(card: Dictionary) -> Array:
	return ["quiet","distract"] if card.family == "market" else ["key","force"]


static func entrances(data: Dictionary) -> Array:
	var result: Array = data.entries.duplicate(true)
	if data.has("gate"):
		result.append(data.gate.duplicate())
	return result


func blocked(choice: String) -> String:
	return _blocked_at(choice,minute())


func _blocked_at(choice: String, at: int) -> String:
	if choice not in methods(_card):
		return "BAD_METHOD"
	if choice == "force" and not equipped:
		return "NO_TOOL"
	if choice == "distract":
		if not equipped:
			return "NO_LURE"
		var data := Recon.visible_at(_card.recon,at)
		if not data.has("work") or data.work[1] <= at or data.work[0] >= at+WINDOW:
			return "NO_WORK"
	return ""


func status(card: Dictionary, at: int) -> String:
	if not matches(card):
		return "WRONG_OFFER"
	if at+VISIT > _card.recon.start+_card.hours*60:
		return "LATE"
	var data := Recon.visible_at(_card.recon,at)
	# Ocena późniejszego terminu nie zastępuje zwiadu ani nie cofa czasu.
	if at < minute() or not visible().has("gate") or not data.has("gate"):
		return "NEED_SCOUT"
	if entry not in entrances(data):
		return "PICK_GATE"
	if method.is_empty():
		return "PICK_METHOD"
	var reason := _blocked_at(method,at)
	return "DRAFT" if reason.is_empty() else reason


func _remember() -> void:
	if history.size() >= LIMIT:
		history.pop_front()
	history.append({"entry":entry.duplicate(),"method":method,"equipped":equipped})


func choose_entry(point: Array) -> void:
	if point != entry and point in entrances(visible()):
		_remember()
		entry = point.duplicate()


func choose_method(choice: String) -> void:
	if choice != method and blocked(choice).is_empty():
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
func sync(next_stage: int) -> void:
	if next_stage not in range(Recon.STAGES.size()):
		return
	if stage != next_stage:
		history.clear()
		stage = next_stage
	var data := visible()
	if entry not in entrances(data):
		entry = []
	if not method.is_empty() and not blocked(method).is_empty():
		method = ""


func steps() -> Array:
	return sequence(method)


static func sequence(choice: String) -> Array:
	match choice:
		"key": return ["ENTER","GET_KEY","OPEN","TAKE","GIVE_BACK","EXIT"]
		"force": return ["ENTER","FORCE","TAKE","EXIT"]
		"distract": return ["ENTER","DISTRACT","TAKE","EXIT"]
		"quiet": return ["ENTER","QUIET","TAKE","EXIT"]
	return ["ENTER","METHOD","TAKE","EXIT"]
