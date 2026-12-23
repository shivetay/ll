@tool
extends RefCounted

const World = preload("world.gd")
const Route = preload("check_route.gd")
const Solo = preload("res://sim/time/solo_time.gd")
const A04 = preload("res://data/actions.gd").ROWS.A04
const MAX_LURES = preload("res://data/loadout.gd").STOCK.lure
const VERSION := "market-a04-1"
const METHODS := ["quiet","distract"]
const EFFECT_S := 60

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


## Dyżur w próbie zastępuje odchylenie autora, również po przerwie.
func working(start_s: int, sample: Dictionary) -> bool:
	var nominal := (start_s/86400)*86400+int(World.DATA.data.shifts[lead.shift])*60
	var shift: int = nominal+sample.offsets[lead.id]-lead.blocks[1].start
	var state := World.at(lead,start_s+sample.tick-shift)
	return state.get("kind") == "work" and state.cell == lead.post


func react(start_s: int, sample: Dictionary) -> String:
	if not working(start_s,sample):
		return "NPC_UNAVAILABLE"
	sample.distracted = lead.id
	sample.until_s = sample.tick+EFFECT_S
	return ""


func take(start_s: int, sample: Dictionary) -> String:
	if sample.method == "quiet":
		return "" if sample.previous == rear else "NO_PLAN"
	if sample.previous != side or sample.distracted != lead.id or sample.tick >= sample.until_s:
		return "NO_PLAN"
	return "" if working(start_s,sample) else "NPC_UNAVAILABLE"
