@tool
extends RefCounted

const Kit = preload("catalog.gd")
## Sąsiedztwo oznacza przejście, a nie wspólny fragment ściany.
const NEEDS := {
	"E01":["S01","L01","L02","L03","L04"],
	"S01":["B01","E01"],
	"S02":["E05","L06","T02"],
	"S07":["B01","B04","B05","T02"],
	"B01":["S01","S07","B02","L01","L02","L03","L04"],
	"B04":["B05","S07","B04"],
	"T04":["S02","S05","B07","L06"],
	"T08":["S07","B05","T02"]}


static func links(graph: Dictionary) -> Dictionary:
	var result := {}
	for p: Vector2i in graph:
		result[p] = []
		for side in 4:
			if graph[p][side] not in ["-","X"]:
				result[p].append(p+Kit.DIR[side])
	return result


static func valid(ids: Dictionary, adjacent: Dictionary) -> bool:
	for p: Vector2i in ids:
		var id: String = ids[p]
		if id == "T08" and adjacent[p].size() != 2:
			return false
		if id == "P03" and adjacent[p].size() < 2:
			return false
		var matched := not NEEDS.has(id)
		for q: Vector2i in adjacent[p]:
			if not ids.has(q):
				## Nieprzypisany sąsiad może jeszcze spełnić wymaganie.
				matched = true
			elif id == "E05" and ids[q] in ["T03","T05","T07"]:
				return false
			elif id == "T02" and ids[q] == "T02":
				return false
			elif not matched and ids[q] in NEEDS[id]:
				matched = true
		if not matched:
			return false
	return true


## Kolejność kandydatów jest ustalana tylko raz, przed cofaniem.
static func assign(ids: Dictionary, positions: Array, choices: Dictionary, adjacent: Dictionary) -> bool:
	if not valid(ids,adjacent):
		return false
	if ids.size() == positions.size():
		return true
	var p: Vector2i = positions[ids.size()]
	for id: String in choices[p]:
		ids[p] = id
		if assign(ids,positions,choices,adjacent):
			return true
		ids.erase(p)
	return false
