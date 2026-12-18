extends RefCounted

var seconds := 0.0
var speed := 1
var playing := false
var events := []
var index := -1
var end := 0


func setup(rows: Array, tick: int) -> void:
	end = tick
	for row: Dictionary in rows:
		var event: Dictionary = row.get("incident", row.get("decision", row))
		events.append(event.get("tick", event.get("start_s", 0)))
	seek(0)


func seek(value: float) -> void:
	seconds = clampf(value, 0, end)
	index = events.bsearch(floori(seconds), false) - 1
	playing = false


func jump(direction: int) -> void:
	if events.is_empty():
		return
	playing = false
	index = clampi(index + direction, 0, events.size() - 1)
	seconds = events[index]


func advance(delta: float) -> void:
	if playing:
		seek(seconds + delta * speed)
		playing = seconds < end


func toggle() -> void:
	if seconds >= end:
		seek(0)
	playing = not playing


func faster() -> void:
	speed = 1 if speed == 8 else speed * 2
