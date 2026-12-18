@tool
extends RefCounted

const Grid = preload("grid_path.gd")

var points: Dictionary = {}
var blocked: Dictionary = {}
var _rows: Array
var _seconds: int


## Po walidacji geometrii zachowujemy wyłącznie punkty dostępne w danej siatce.
func _init(rows: Array, source: Dictionary, seconds: int) -> void:
	_rows = rows.duplicate()
	_seconds = seconds
	for id: String in source:
		var pair: Array = source[id]
		if rows[pair[1]][pair[0]] == ".":
			points[id] = Vector2i(pair[0], pair[1])


## Pion M1 stanowi osobne połączenie. Nie wymaga otwartego korytarza.
func can_climb(from_id: String, to_id: String) -> bool:
	if from_id != "south" or to_id != "seal" or not points.has(from_id) or not points.has(to_id):
		return false
	var start: Vector2i = points[from_id]
	var goal: Vector2i = points[to_id]
	return start != goal and not blocked.has(start) and not blocked.has(goal)


func route(from_id: String, to_id: String, closed: Array = []) -> Dictionary:
	if not points.has(from_id) or not points.has(to_id):
		return {"code": "TARGET_UNAVAILABLE"}
	var edge: Array[Vector2i] = []
	if not closed.is_empty():
		edge = Grid.resolve_edge(_rows, closed, points)
		if edge.is_empty():
			return {"code": "INVALID_EDGE"}
	var goal: Vector2i = points[to_id]
	if blocked.has(goal):
		return {"code": "BLOCKED", "id": blocked[goal]}
	var path := Grid.find_cells(_rows, points[from_id], goal, _seconds, blocked, edge)
	if path.is_empty():
		return {"code": "NO_ROUTE"}
	var cells := []
	for cell in path:
		cells.append([cell.x, cell.y])
	return {"code": "OK", "cells": cells, "seconds": (path.size() - 1) * _seconds}
