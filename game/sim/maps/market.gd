@tool
extends RefCounted

const World = preload("world.gd")
const Route = preload("check_route.gd")
const Solo = preload("res://sim/time/solo_time.gd")
const A04 = preload("res://data/actions.gd").ROWS.A04
const MAX_LURES = preload("res://data/loadout.gd").STOCK.lure
const VERSION := "market-a04-1"
const METHODS := ["quiet","distract"]
const Timing = preload("res://sim/time/zone_timing.gd")
const EFFECT_S := Timing.EFFECT

var k: int
var gates := {}
var grid: Route
var lead: Dictionary
var target: Vector2i
var rear: Vector2i
var side: Vector2i
var lures: int
var discreet: bool
var seconds: int


func _init(w: Dictionary, options: Dictionary) -> void:
	k = w.map.k
	grid = Route.new(w,[])
	for entry: Vector2i in w.map.entries:
		var direction: int = w.map.rooms[entry].ports.find("X")
		for x in [5,6]:
			gates[entry*12+World.Maps.Kit.rotate(Vector2i(x,0),direction)] = entry
	lead = w.staff.front()
	target = w.map.target*12+w.map.rooms[w.map.target].stations[0]
	var away: Vector2i = target-lead.post
	rear = target+away
	# Podejście boczne od środka stoiska, z dala od mebli w narożniku.
	var center: Vector2i = w.map.target*12+Vector2i(6,6)
	side = target+Vector2i(away.y*away.y,away.x*away.x)*(center-target).sign()
	lures = options.get("lures",0)
	discreet = options.get("discreet",false)
	seconds = Solo.new(0,options.get("fatigue",0)).physical(A04[2])[2]


func reason(method: String) -> String:
	if target.distance_squared_to(lead.post) != 1:
		return "NPC_UNAVAILABLE"
	if method == "quiet":
		return ""
	if method != "distract":
		return "NO_PLAN"
	if discreet:
		return "DISCRETION"
	return "" if lures > 0 else "NO_LURE"


## Wariant jednej wizyty wymaga jednego dojścia i dokładnie odwrotnej drogi powrotnej.
func valid_route(plan: Dictionary) -> bool:
	var path: Array = plan.path
	if not plan.get("entry") is Vector2i or gates.get(path.front()) != plan.entry:
		return false
	var at := path.size()/2
	if at < 1 or path.size()%2 == 0 or path[at] != target:
		return false
	for i in at:
		if path[i] != path[-1-i] or grid.stations.has(path[i]):
			return false
	return true


## Dyżur w próbie zastępuje odchylenie autora, również po przerwie.
func _work_left(start_s: int, sample: Dictionary) -> int:
	var nominal := (start_s/86400)*86400+int(World.DATA.data.shifts[lead.shift])*60
	var shift: int = nominal+sample.offsets[lead.id]-lead.blocks[1].start
	var now: int = start_s+sample.tick-shift
	var state := World.at(lead,now)
	if state.get("kind") != "work" or state.cell != lead.post:
		return 0
	return state.until-now


func react(start_s: int, sample: Dictionary) -> String:
	if _work_left(start_s,sample) <= 0:
		return "NPC_UNAVAILABLE"
	sample.distracted = lead.id
	sample.until_s = sample.tick+EFFECT_S
	return ""


func take(start_s: int, sample: Dictionary) -> String:
	if sample.method == "quiet":
		return "" if sample.previous == rear else "NO_PLAN"
	if sample.previous != side or sample.distracted != lead.id or sample.tick >= sample.until_s:
		return "NO_PLAN"
	var left := _work_left(start_s,sample)
	if left <= 0:
		return "NPC_UNAVAILABLE"
	sample.margin_s = mini(sample.margin_s,left)
	return ""
