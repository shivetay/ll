extends RefCounted

var seconds := 0.0
var speed := 1
var playing := false
var events := []
var index := -1
var end := 0


func setup(rows: Array, tick: int) -> void:
	events.clear()
	end = tick
	for row: Dictionary in rows:
		var event: Dictionary = row.get("incident", row.get("decision", row))
		events.append(event.get("tick", event.get("start_s", 0)))
	seek(0)


func seek(value: float) -> void:
	seconds = clampf(value, 0, end)
	index = events.bsearch(floori(seconds), false) - 1
	playing = false


func select_event(position: int) -> void:
	if position < 0 or position >= events.size():
		return
	playing = false
	index = position
	seconds = events[index]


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
		seek(seconds + delta * speed)
		playing = seconds < end


func toggle() -> void:
	if seconds >= end:
		seek(0)
	playing = not playing


func faster() -> void:
	speed = 1 if speed == 8 else speed * 2
