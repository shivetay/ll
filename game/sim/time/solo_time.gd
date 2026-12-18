@tool
extends RefCounted

const World = preload("world_time.gd")
const SCALE := 1000
const BONUSES := ["rested", "focused", "quiet", "energetic", "clear", "confident"]
const COSTS := {
	"tutorial": [0, 0], "preview": [0, 0], "replay": [0, 0], "scout": [720, 6],
	"nap": [240, -25], "sleep": [480, -60], "rest": [720, -100],
}

var minute: int
var fatigue: int
var gold: int
var bedroom: int
var meal := false
var bonuses: Array = []
var _choice_day := 0
var _free_meal_day := 0


func _init(start := 960, initial_fatigue := 0, balance := 0, room := 1) -> void:
	minute = start
	fatigue = initial_fatigue
	gold = balance
	bedroom = room


func _valid() -> bool:
	return minute >= 0 and minute <= World.MAX_MINUTE and fatigue >= 0 and fatigue <= 100 \
		and gold >= 0 and bedroom >= 1 and bedroom <= 5


func _advance(minutes: int, change: int) -> bool:
	if not _valid() or minutes < 0 or minutes > World.MAX_MINUTE - minute:
		return false
	minute += minutes
	fatigue = clampi(fatigue + change, 0, 100)
	return true


func wait_until(clock: int, next_day := false) -> bool:
	return _advance(World.wait_until(minute, clock, next_day), 0)


func act(action: String, choices: Array = [], free_meal := false) -> bool:
	if not _valid():
		return false
	if not choices.is_empty() and action not in ["sleep", "rest"]:
		return false
	if action == "room":
		if gold < 25 or not _advance(World.DAY - minute % World.DAY, -100):
			return false
		gold -= 25
		return true
	if action == "meal":
		var day: int = World.at(minute).day
		var price := 0 if free_meal and _free_meal_day != day else 10
		if meal or gold < price:
			return false
		gold -= price
		meal = true
		if price == 0:
			_free_meal_day = day
		return true
	if not COSTS.has(action):
		return false
	var cost: Array = COSTS[action]
	if choices.is_empty():
		return _advance(cost[0], cost[1])
	var limit := 2 if bedroom == 5 else (1 if bedroom >= 3 else 0)
	if choices.size() > limit or minute > World.MAX_MINUTE - cost[0]:
		return false
	var day: int = World.at(minute + cost[0]).day
	if day == _choice_day:
		return false
	for choice in choices:
		if choice not in BONUSES or choices.count(choice) != 1:
			return false
	_choice_day = day
	bonuses = choices.duplicate()
	return _advance(cost[0], cost[1])


## Obciążenie i redukcje w tysięcznych. Każda kategoria wchodzi raz.
func visit(skulls: int, physical_seconds: int, load_q: int, outfit_q := 0, strength_q := 0) -> bool:
	if not _valid() or skulls < 1 or skulls > 5 or physical_seconds < 0 or physical_seconds > 86400 \
			or load_q < 0 or mini(outfit_q, strength_q) < 0 or maxi(outfit_q, strength_q) > SCALE:
		return false
	var effort := 16 + 2 * (skulls - 1)
	@warning_ignore("integer_division")
	effort += mini(8, 2 * (physical_seconds / 900))
	effort += 8 if load_q > SCALE else (4 if load_q > 750 else 0)
	var reduction := (bedroom - 1) * 50 + outfit_q + strength_q
	reduction += 100 if meal else 0
	reduction += 100 if "rested" in bonuses else 0
	@warning_ignore("integer_division")
	var gain := (effort * (SCALE - mini(500, reduction)) + 500) / SCALE
	if not _advance(World.DAY, gain):
		return false
	meal = false
	bonuses.clear()
	return true


## Stan, zmiana szansy w tysięcznych, czas po zaokrągleniu w górę.
func physical(seconds: int, tireless := false, tick := 0, potion_end := 0) -> Array:
	if not _valid() or seconds < 0 or seconds > 2147483647:
		return []
	var tier := 0
	for boundary in [25, 50, 75, 90]:
		if fatigue >= boundary:
			tier += 1
	var factor := 0 if tick < potion_end else (1 if tireless else 2)
	var chance: int = [0, 0, -15, -30, -50][tier] * factor
	var rate := SCALE + maxi(0, tier - 1) * 25 * factor
	@warning_ignore("integer_division")
	var duration := (seconds * rate + SCALE - 1) / SCALE
	if duration > 2147483647:
		return []
	return [tier, chance, duration]
