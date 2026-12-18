@tool
extends RefCounted

const Schema = preload("res://sim/input/scenario_schema.gd")
const TRIGGERS := ["CARD_FAILED", "TIMEOUT", "NO_ROUTE", "RESOURCE", "SHIFT_END", "ALARM", "KEY", "GATE_CLOSED", "SUSPICION", "DETECTED"]
const RETURN_MARGIN := 1200
const EXIT := ["return", "east"]
const DEFAULT := {"stance": "cautious", "rules": []}

var used := {}
var decisions := []
var returning := false
var bold_goal := ""
var _episode := false
var _quiet := 0


## Kolejność na liście jest priorytetem. ID pozostaje stałe po edycji.
static func valid(config: Variant, steps: Array) -> bool:
	if not config is Dictionary or config.size() != 2 or config.get("stance") not in ["bold", "cautious"] \
			or not config.get("rules") is Array or config.rules.size() > 4:
		return false
	var ids := {}
	var schema := Schema.new()
	schema.cards = true
	for item: Variant in config.rules:
		if not item is Dictionary or item.size() != 4 or not item.get("id") is int or item.id <= 0 \
				or ids.has(item.id) or not item.get("step") is int or item.step < 0 or item.step >= steps.size() \
				or item.get("when") not in TRIGGERS or not item.get("action") is Array:
			return false
		ids[item.id] = true
		var action: Array = item.action
		if action == EXIT:
			continue
		if action.size() != 2 or not action[0] is String:
			return false
		if action[0] == "retry":
			if not action[1] is int or action[1] not in [2, 3] or item["when"] != "CARD_FAILED":
				return false
		else:
			if action == steps[item.step]:
				return false
			if action[0] in ["move", "run", "A03"] and action[1] not in ["west", "south", "bell", "seal", "book", "east", "passage"]:
				return false
			if action[0] == "use" and (not action[1] is String or action[1] != "desk"):
				return false
			schema.check_draft("west", 0, [action])
	return schema.errors.is_empty()


## Premie są danymi profilu. Szkic nie może przyznać sobie dodatkowych slotów.
static func limits(cunning: int, intelligence: int, extra_tries := 0) -> Dictionary:
	return {"slots": 1 + mini(3, clampi(cunning, 0, 3) + clampi(intelligence, 0, 3)),
		"tries": 1 + clampi(extra_tries, 0, 2)}


static func allowed(config: Dictionary, limits: Dictionary) -> bool:
	if config.rules.size() > limits.get("slots", 1):
		return false
	for rule: Dictionary in config.rules:
		if rule.action[0] == "retry" and rule.action[1] > limits.get("tries", 1):
			return false
	return true


func first(config: Dictionary, index: int, reasons: Array) -> Dictionary:
	for rule: Dictionary in config.rules:
		if rule.step == index and rule["when"] in reasons and not used.has(rule.id):
			used[rule.id] = true
			return rule
	return {}


func record(tick: int, index: int, kind: String, reason: String, id := 0) -> void:
	decisions.append({"tick": tick, "step": index + 1, "kind": kind, "reason": reason, "id": id})


## Tylko jawne podejrzenie dotyczące postaci. Hałas miejsca nie jest wykryciem.
func episode(score: int) -> bool:
	_quiet = _quiet + 1 if score < 250 else 0
	if _quiet >= 3:
		_episode = false
	if score < 400 or _episode:
		return false
	_episode = true
	return true
