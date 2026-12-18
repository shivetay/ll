@tool
extends RefCounted

const Profile = preload("res://data/courtyard.gd")
const Senses = preload("guard_senses.gd")
const Grid = preload("res://sim/map/grid_path.gd")
var cell: Vector2i
var tracking := false
var _rows: Array
var _marks := {}
var _until := 0


func _init(rows: Array, start: Vector2i) -> void:
	_rows = rows
	cell = start


## A21 jest statusem konkretnego psa. Talia M1 nadal kończy się na A14.
func distract(tick: int) -> void:
	_until = tick + Profile.DISTRACTION
	tracking = false


func mark(point: Vector2i, tick: int, water := false) -> void:
	if water:
		_marks.erase(point)
	else:
		_marks[point] = tick


@warning_ignore("integer_division")
func strength(point: Vector2i, tick: int, rain := false) -> int:
	if not _marks.has(point):
		return 0
	var age: int = tick - _marks[point]
	return maxi(0, 1000 - age * Profile.DECAY * (2 if rain else 1) / 60)


## Jeden krok co 5 s. Zwraca początek tropienia, żeby szczeknięcie nie powtarzało się co tik.
func advance(tick: int, player: Vector2i, wind: Vector2i, rain := false) -> bool:
	if tick <= 0 or tick % Profile.SAMPLE != 0 or tick < _until:
		return false
	var was_tracking := tracking
	var direct := player == cell or (cell.distance_squared_to(player) <= Profile.RANGE_CELLS ** 2 \
		and Senses.sight(_rows, cell, -wind, player) == "main")
	tracking = direct
	if direct:
		var path := Grid.find(_rows, cell, player, Profile.SAMPLE)
		if path.size() > 1:
			cell = path[1]
	else:
		var best := cell
		var score := strength(cell, tick, rain)
		for direction: Vector2i in [Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN]:
			var neighbor := cell + direction
			var value := strength(neighbor, tick, rain)
			if value > score and Senses.floor_at(_rows, neighbor):
				best = neighbor
				score = value
		tracking = best != cell
		cell = best
	return tracking and not was_tracking
