extends RefCounted

const World = preload("res://sim/maps/world.gd")


static func _point(cell: Vector2i) -> Array:
	return [cell.x,cell.y]


## Świat wizyty ma obsadę dnia wejścia, ale fakty mogą pochodzić z dnia zlecenia.
## Ustawiamy chwilę obserwacji według faktycznego końca zwiadu, nie od świtu.
static func project(w: Dictionary, start: int, finish: int) -> Dictionary:
	if finish != start+720 or w.day != finish/1440+1:
		return {}
	var day_end: int = w.day*1440
	var gate := World.gate_at(w,finish)
	if gate.is_empty():
		return {}
	var evidence := [gate]
	var visit := World.populate(w.map,w.day)
	if visit.is_empty() or visit.client != w.client:
		return {}
	for fact: Dictionary in World.scout(visit):
		if fact.topic == "shift":
			fact.from = finish
			fact.until = day_end
			evidence.append(fact)
	var client := World.player(w,start)
	var known := World.player(w,finish,evidence)
	if known.staff.size() != 1 or known.entries.size() != client.entries.size()+1:
		return {}
	var entries := []
	for cell: Vector2i in client.entries:
		entries.append(_point(cell))
	var shift: Dictionary = known.staff.front()
	return {"start":start,"target":_point(client.target),"entries":entries,
		"gate":_point(known.entries.back()),"role":shift.id,
		"work":[shift.start/60,shift.end/60]}
