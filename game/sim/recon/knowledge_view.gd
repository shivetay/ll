@tool
extends RefCounted

const World = preload("res://sim/time/world_time.gd")
const Graph = preload("res://sim/map/route_graph.gd")
const Notes = preload("fact_book.gd")

var revision: int
var minute: int
var deadline: int
var window: Array
var rules: Dictionary
var rows: Array
var points := {}
var entries: Array[String] = []
var exit_id := ""
var objects := {}
var notes := Notes.new()


## W K4 przesunięcie wejścia odbywa się w obrębie opłaconej doby.
func return_minute(entry: int) -> int:
	return (minute if rules.has("k4") else entry) + World.DAY


func graph() -> Graph:
	return Graph.new(rows, points, rules.move)


## Migawka do wznowienia w obrębie sesji. Zawiera wyłącznie warstwy jawne.
func snapshot() -> Dictionary:
	return {"revision": revision, "minute": minute, "deadline": deadline, "window": window,
		"rules": rules, "rows": rows, "points": points, "entries": entries,
		"exit": exit_id, "objects": objects, "facts": notes.snapshot()}.duplicate(true)


func resume(saved: Dictionary) -> void:
	revision = saved.revision
	minute = saved.minute
	deadline = saved.deadline
	window = saved.window.duplicate()
	rules = saved.rules.duplicate()
	rows = saved.rows.duplicate()
	points = saved.points.duplicate(true)
	entries.assign(saved.entries)
	exit_id = saved.exit
	objects = saved.objects.duplicate()
	notes.resume(saved.facts)
