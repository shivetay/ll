@tool
extends RefCounted

const Solo = preload("res://sim/time/solo_time.gd")
const Kit = preload("catalog.gd")
const VERSION := 1
const KEY := "a08"
const Timing = preload("res://sim/time/zone_timing.gd")
const SECONDS := Timing.DOOR
const NOISE := {"key":200,"force":700}

var target: Vector2i
var source: Vector2i
var crossing := {}
var method: String
var seconds: int
var uses: int
var discreet: bool
var key_version: int
var due_s: int


func _init(map: Dictionary, options: Dictionary, choice: String) -> void:
	method = choice
	seconds = Solo.new(0,options.get("fatigue",0)).physical(SECONDS.get(method,0))[2]
	target = map.target
	source = map.routes[0][0]
	# Nie zostawiaj klucza w ślepej sieni odciętej po zamknięciu bocznych przejść.
	var entries: Array = map.entries.duplicate()
	entries.sort()
	for p: Vector2i in entries:
		if p == map.hidden:
			continue
		var ports: String = map.rooms[p].ports
		if ports.count("-") != 2 or p.distance_squared_to(target) != 1:
			source = p
			break
	uses = options.get("uses",0)
	discreet = options.get("discreet",false)
	key_version = options.get("key_version",VERSION)
	due_s = options.get("due_s",Timing.KEY_DUE)
	# Jedne drzwi dla wszystkich podejść. Dwa kafle tego samego gniazda.
	var side: int = map.rooms[target].ports.find("I")
	for i in 4:
		if map.rooms[target].ports[i] == "I" and target+Kit.DIR[i] not in map.entries:
			side = i
			break
	if side < 0:
		return
	for x in [5,6]:
		var inside := target*Kit.SIZE+Kit.rotate(Vector2i(x,0),side)
		crossing[inside+Kit.DIR[side]] = inside


func reason() -> String:
	if crossing.is_empty():
		return "NO_DOOR"
	if method == "key":
		return "" if key_version == VERSION else "BAD_KEY"
	if method != "force":
		return "BAD_REQUEST"
	if discreet:
		return "DISCRETION"
	return "" if uses > 0 else "NO_TOOL"


func keys() -> Array:
	if method != "key":
		return []
	return [{"id":KEY,"source":source,"lock":target,"due_s":due_s}]


func contains(cell: Vector2i) -> bool:
	return Rect2i(target*Kit.SIZE,Vector2i.ONE*Kit.SIZE).has_point(cell)


func blocks(a: Vector2i, b: Vector2i) -> bool:
	if contains(a) == contains(b):
		return false
	return crossing.get(a) != b and crossing.get(b) != a
