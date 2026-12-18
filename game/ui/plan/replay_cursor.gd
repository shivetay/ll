extends RefCounted

var seconds := 0.0
var speed := 1
var playing := false
var events := []
var index := -1
var end := 0
var next_sound := 0
var sounds := preload("res://ui/audio/replay_sounds.gd").new()


func setup(rows: Array, tick: int) -> void:
	events.clear()
	end = tick
	for row: Dictionary in rows:
		var event: Dictionary = row.get("incident", row.get("decision", row))
		events.append(event.get("tick", event.get("start_s", 0)))
	seek(0)
	next_sound = 0


func seek(value: float) -> void:
	seconds = clampf(value, 0, end)
	index = events.bsearch(floori(seconds), false) - 1
	playing = false
	next_sound = index + 1
	sounds.reset()


func select_event(position: int) -> void:
	if position < 0 or position >= events.size():
		return
	playing = false
	index = position
	seconds = events[index]
	next_sound = events.bsearch(events[index], false)
	sounds.reset()


## Między zdarzeniami indeks wskazuje ostatni wcześniejszy wpis.
func _target(direction: int) -> int:
	if direction < 0 and index >= 0 and seconds > events[index]:
		return index
	return index + direction


func can_jump(direction: int) -> bool:
	var target := _target(direction)
	return target >= 0 and target < events.size()


func jump(direction: int) -> void:
	select_event(_target(direction))


func advance(delta: float) -> void:
	if playing:
		seconds = minf(end, seconds + delta * speed)
		index = events.bsearch(floori(seconds), false) - 1
		playing = seconds < end


func toggle() -> void:
	if seconds >= end:
		seek(0)
		next_sound = 0
	playing = not playing


func faster() -> void:
	speed = 1 if speed == 8 else speed * 2


func take_sounds(rows: Array, delta: float) -> Array[String]:
	var cues := sounds.collect(rows, next_sound, index, speed, delta)
	next_sound = index + 1
	return cues
