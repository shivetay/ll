@tool
extends RefCounted

const Profiles = preload("map_profiles.gd")
const World = preload("res://sim/maps/world.gd")
const Maps = preload("res://sim/maps/generator.gd")
const VERSION := "slot-a08-1"
const VARIANT := Profiles.Access.Trials.ACCESS_VERSION
const LIMIT := Maps.ATTEMPTS
const NUMBERS := ["profile_seed","generation","slot","k","deadline_min"]


static func _valid(request: Dictionary) -> bool:
	if request.size() != NUMBERS.size()+2 or not request.get("family") is String \
			or not request.get("allow_scout") is bool:
		return false
	for field in NUMBERS:
		if not request.get(field) is int or request[field] < 0:
			return false
	return request.slot < 6 and request.deadline_min <= Profiles.Solo.World.MAX_MINUTE


## Indeks pozycji i numer próby są liczone od zera. Typ i szablon są stałe w tej wersji.
static func quest_seed(request: Dictionary) -> String:
	return JSON.stringify([VERSION,request.profile_seed,request.generation,request.slot]).sha256_text()


static func map_seed(quest: String, family: String, k: int, attempt: int) -> int:
	var parts := [quest,Maps.VERSION,VARIANT,family,k,attempt]
	return JSON.stringify(parts).sha256_text().left(8).hex_to_int() & 0x7fffffff


static func _reason(pair: Dictionary) -> String:
	if pair.reference.code != "THRESHOLD_MET":
		return pair.reference.code
	return "SELECTED" if pair.available else pair.player.code


## Raport autora. Nie zapisuje stanu gracza ani odrzuconych światów.
static func select(request: Dictionary, state: Dictionary, evidence: Dictionary = {}) -> Dictionary:
	var result := {"code":"BAD_REQUEST","version":VERSION,"map_version":Maps.VERSION,
		"variant":VARIANT,"attempts":[],"reserve":{},"candidate":{}}
	if not _valid(request):
		return result
	var family: String = request.family
	var k: int = request.k
	var spec: Dictionary = Maps.FAMILIES.get(family,{})
	if spec.is_empty() or k < spec.get("min",1) or k > spec.limit:
		result.code = "NO_TEMPLATE"
		return result
	var profile := Profiles.snapshot(state)
	if profile.is_empty():
		result.code = "BAD_PROFILE"
		return result
	var day: int = profile.minute/1440+1
	var generator := Maps.new()
	result.quest_seed = quest_seed(request)
	result.data_id = JSON.stringify([World.CATALOG.data,World.DATA.data],"",true).sha256_text()
	result.trials_version = Profiles.Access.Trials.VERSION
	result.generation = request.generation
	result.slot = request.slot
	result.day = day
	result.family = family
	result.k = k
	for attempt in LIMIT:
		var seed_value := map_seed(result.quest_seed,family,k,attempt)
		var row := {"attempt":attempt,"seed":seed_value,"code":"MAP_FAILED"}
		result.attempts.append(row)
		var map := generator.build(family,k,seed_value,attempt)
		if map.is_empty():
			continue
		row.signature = map.signature
		var world := World.populate(map,day)
		if world.is_empty():
			row.code = "WORLD_FAILED"
			continue
		var pair := Profiles.compare_snapshot(world,profile,request.deadline_min,evidence,request.allow_scout)
		row.code = _reason(pair)
		row.object = pair.reference.get("object","")
		row.reference = pair.reference.code
		row.player = pair.player.code
		row.map_count = pair.reference.get("threshold",{}).get("eligible",0)
		row.player_count = pair.player.get("eligible",0)
		if pair.available:
			result.code = "SELECTED"
			result.candidate = {"world":world,"comparison":pair}
			return result
	result.code = "RESERVE_REQUIRED"
	result.reserve = {"version":VERSION,"map_version":Maps.VERSION,"variant":VARIANT,
		"data_id":result.data_id,"trials_version":result.trials_version,"generation":request.generation,
		"quest_seed":result.quest_seed,"slot":request.slot,"family":family,"k":k,
		"deadline_min":request.deadline_min,"allow_scout":request.allow_scout,"no_purchase":true}
	return result
