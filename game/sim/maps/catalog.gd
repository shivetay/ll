@tool
extends RefCounted

const DIR := [Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]
const SIZE := 12
var cards: Dictionary = preload("res://data/maps/catalog.json").data


static func rotate_mask(mask: String, turns: int) -> String:
	return mask.substr(4-turns) + mask.left(4-turns)


static func rotate(p: Vector2i, turns: int) -> Vector2i:
	for i in turns:
		p = Vector2i(11-p.y,p.x)
	return p


func fits(id: String, variant: String, turns: int, ports: String) -> bool:
	return cards.has(id) and variant in ["A","B"] and turns in range(4) and ports.length() == 4 \
		and rotate_mask(ports,(4-turns)%4) in cards[id]["masks"+variant]


## Obracamy cały moduł, łącznie z polami obsługi i przeszkodami.
func room(id: String, variant: String, turns: int, ports: String) -> Dictionary:
	if not fits(id,variant,turns,ports):
		return {}
	var rows := ["#".repeat(SIZE)]
	for y in 10:
		rows.append("#..........#")
	rows.append(rows[0])
	for side in 4:
		if ports[side] == "-":
			continue
		var margin := 4 if ports[side] in ["A","R"] else 5
		for i in range(margin,SIZE-margin):
			var cell := rotate(Vector2i(i,0),side)
			rows[cell.y][cell.x] = "."
	for corner in 4:
		var code: String = cards[id].props[corner]
		if code == ".":
			continue
		var width := {"H":3,"V":1,"C":1,"B":2}
		var height := {"H":1,"V":3,"C":1,"B":2}
		for x in width[code]:
			for y in height[code]:
				var p := Vector2i(x+1,y+1)
				if code == "C":
					p += Vector2i.ONE
				if corner % 2:
					p.x = 11-p.x
				if corner >= 2:
					p.y = 11-p.y
				p = rotate(p,turns)
				rows[p.y][p.x] = "#"
	var stations := [Vector2i(3,3),Vector2i(8,3),Vector2i(3,8),Vector2i(8,8)]
	if variant == "B" and id not in ["D01","D02"]:
		stations = [stations[1],stations[0],stations[2],stations[3]]
	for i in 4:
		stations[i] = rotate(stations[i],turns)
	return {"id":id,"variant":variant,"turns":turns,"ports":ports,"rows":rows,"stations":stations}
