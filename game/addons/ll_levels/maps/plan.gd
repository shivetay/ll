@tool
extends Control

const Kit = preload("res://sim/maps/catalog.gd")
const GOLD := Color("ffc366")
const GREEN := Color("77e1c6")
const BLUE := Color("94bbff")
var world := {}
signal picked(p: Vector2i)
var scale_px := 0.0
var offset_px := Vector2.ZERO
var selected := Vector2i.ZERO
var door_cells := []
var key_zone: Variant
var people := []
var route_index := -1


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("10191f"))
	if world.is_empty():
		return
	if not world.has("rooms"):
		_sketch()
		return
	var bounds := Rect2i(Vector2i.ZERO,Vector2i.ONE)
	for pos: Vector2i in world.rooms:
		bounds = bounds.merge(Rect2i(pos,Vector2i.ONE))
	var unit := floorf(minf(size.x/(12*bounds.size.x+2),size.y/(12*bounds.size.y+2)))
	if unit < 1:
		return
	var origin := (size - Vector2(bounds.size)*12*unit)*0.5
	scale_px = unit
	offset_px = origin-Vector2(bounds.position)*12*unit
	for pos: Vector2i in world.rooms:
		var base := origin + Vector2(pos-bounds.position)*12*unit
		_room(base,unit,pos,world.rooms[pos])
	draw_rect(Rect2(offset_px+Vector2(selected)*12*unit,Vector2.ONE*12*unit),Color.WHITE,false,1)
	if route_index >= 0:
		var points := PackedVector2Array()
		for p: Vector2i in world.routes[route_index]:
			points.append(origin+(Vector2(p-bounds.position)*12+Vector2(5.5,5.5))*unit)
		draw_polyline(points,GREEN if route_index == 0 else GOLD,maxf(2,unit*0.32))
		draw_circle(points[0],unit*0.55,GREEN)
		draw_circle(points[-1],unit*0.55,GOLD)
	if key_zone != null:
		var source: Vector2i = key_zone*12+world.rooms[key_zone].stations[0]
		draw_arc(offset_px+(Vector2(source)+Vector2.ONE*0.5)*unit,unit*1.1,0,TAU,24,GOLD,maxf(1,unit*0.35))
	for cell: Vector2i in door_cells:
		draw_rect(Rect2(offset_px+Vector2(cell)*unit,Vector2.ONE*unit),Color("ff7847"))
	for cell: Vector2i in people:
		var center := offset_px+(Vector2(cell)+Vector2.ONE*0.5)*unit
		draw_circle(center,unit*0.75,Color.BLACK)
		draw_circle(center,unit*0.55,Color("ff8181"))


func _room(base: Vector2, unit: float, pos: Vector2i, room: Dictionary) -> void:
	var accent := Color("bac6c9")
	var floor_color := Color("35434a")
	if pos == world.target:
		accent = GOLD
		floor_color = Color("654934")
	elif pos in world.entries:
		accent = BLUE if pos == world.hidden else GREEN
		floor_color = Color("273f57") if pos == world.hidden else Color("204c48")
	elif room.id == "P03":
		floor_color = Color("364d3b")
	var tile := Vector2.ONE*unit
	for y in 12:
		for x in 12:
			var point := base+Vector2(x,y)*unit
			if room.rows[y][x] == ".":
				var border := x == 0 or y == 0 or x == 11 or y == 11
				if border and pos == world.target and not door_cells.is_empty() \
						and pos*12+Vector2i(x,y) not in door_cells:
					continue
				draw_rect(Rect2(point,tile),floor_color)
			elif x in range(1,11) and y in range(1,11):
				draw_rect(Rect2(point,tile),Color("826655"))
	for i in 4:
		var center := base+(Vector2(room.stations[i])+Vector2.ONE*0.5)*unit
		if i == 0 and pos == world.target:
			draw_rect(Rect2(center-tile*0.65,tile*1.3),GOLD)
		else:
			draw_circle(center,unit*(0.39 if i == 0 else 0.19),accent)
	if pos in world.entries:
		var side: int = room.ports.find("X")
		for i in [5,6]:
			draw_rect(Rect2(base+Vector2(Kit.rotate(Vector2i(i,0),side))*unit,tile),accent)
	var font_size := mini(20,int(unit*1.45))
	if font_size >= 8:
		draw_string(get_theme_default_font(),base+Vector2(0,7.85 if route_index >= 0 else 6.45)*unit,room.id+" · "+room.variant,
			HORIZONTAL_ALIGNMENT_CENTER,12*unit,font_size,accent)


func _gui_input(event: InputEvent) -> void:
	if not world.has("rooms") or scale_px < 1:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var p := Vector2i(((event.position-offset_px)/(12*scale_px)).floor())
		if world.rooms.has(p):
			picked.emit(p)


func _sketch() -> void:
	var bounds := Rect2i(world.target,Vector2i.ONE)
	for p: Vector2i in world.entries:
		bounds = bounds.merge(Rect2i(p,Vector2i.ONE))
	var step := minf(size.x/(bounds.size.x+1),size.y/(bounds.size.y+1))
	var center := (size-Vector2(bounds.size-Vector2i.ONE)*step)*0.5
	for x in bounds.size.x:
		for y in bounds.size.y:
			var p := Vector2i(x,y)+bounds.position
			var point := center+Vector2(x,y)*step
			var box := Vector2.ONE*step*0.8
			draw_rect(Rect2(point-box*0.5,box),Color("29373b"))
			if p in world.entries:
				draw_circle(point,step*0.18,GREEN)
			elif p == world.target:
				draw_rect(Rect2(point-box*0.2,box*0.4),GOLD)
