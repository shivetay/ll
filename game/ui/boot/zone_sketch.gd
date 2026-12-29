extends Control

## Stała siatka A–H, 1–3. Bez dopasowania kadru do nieznanych pól.
const PAPER := Color("ceb17a")
const INK := Color("503723")
const ENTRY := Color("175351")
const GOAL := Color("832e22")
const NEW := Color("2f3759")
var points: Dictionary
var chosen := []
var via := []
var show_route := false


static func cell_name(p: Array) -> String:
	return "ABCDEFGH"[int(p[0])+1]+str(int(p[1])+1)


func _center(p: Array) -> Vector2:
	return Vector2(89+86*(p[0]+1),101+86*p[1])


func _pin(pos: Vector2, color: Color, target: bool) -> void:
	draw_circle(pos+Vector2(2,3),29,Color("50372366"))
	draw_circle(pos,29,INK)
	draw_circle(pos,27,PAPER)
	draw_circle(pos,24,color)
	if target:
		var star := PackedVector2Array()
		for i in 8:
			star.append(pos+Vector2.UP.rotated(i*PI/4)*(19 if i%2 == 0 else 7))
		draw_colored_polygon(star,Color("ffe3a2"))
	else:
		draw_arc(pos,10,PI,TAU,20,PAPER,4)
		for x in [-10,10]:
			draw_line(pos+Vector2(x,0),pos+Vector2(x,13),PAPER,4)
		draw_line(pos+Vector2(-16,13),pos+Vector2(16,13),PAPER,3)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),PAPER)
	for i in 650:
		var dot := Vector2((i*157)%780,(i*89+i*i)%358)
		draw_line(dot,dot+Vector2(1+i%6,0),Color("62432024"))
	for inset in [6,10]:
		draw_rect(Rect2(Vector2.ZERO,size).grow(-inset),INK,false,1)
	var font := get_theme_default_font()
	for i in 9:
		var x := 46+86*i
		draw_line(Vector2(x,58),Vector2(x,316),Color("73512e88"),1)
		if i < 8:
			draw_string(font,Vector2(x,45),"ABCDEFGH"[i],HORIZONTAL_ALIGNMENT_CENTER,86,20,INK)
	for i in 4:
		var y := 58+86*i
		draw_line(Vector2(46,y),Vector2(734,y),Color("73512e88"),1)
		if i < 3:
			draw_string(font,Vector2(12,y+50),str(i+1),HORIZONTAL_ALIGNMENT_CENTER,32,20,INK)
	if show_route and not chosen.is_empty():
		var origin := _center(chosen)
		if not via.is_empty():
			draw_dashed_line(origin,_center(via),INK,4,10)
			origin = _center(via)
			draw_arc(origin,36,0,TAU,48,NEW,4)
		draw_dashed_line(origin,_center(points.target),INK,4,10)
	for entry: Array in points.entries:
		_pin(_center(entry),ENTRY,false)
	if points.has("gate"):
		var pos := _center(points.gate)
		draw_arc(pos,35,0,TAU,48,NEW,3)
		_pin(pos,NEW,false)
	_pin(_center(points.target),GOAL,true)
	if not chosen.is_empty():
		var center := _center(chosen)
		draw_arc(center,39,0,TAU,48,GOAL,4)
		for dir in [Vector2.LEFT,Vector2.RIGHT]:
			draw_circle(center+dir*39,5,GOAL)
