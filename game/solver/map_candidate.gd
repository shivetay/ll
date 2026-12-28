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
	if not request.get("replacement",0) is int or request.get("replacement",0) < 0 \
			or request.get("replacement",0) > 2147483647 or not request.get("origin",0) is int \
			or request.get("origin",0) not in range(6):
		return false
	var expected := NUMBERS.size()+2+int(request.has("replacement"))+int(request.has("origin"))
	if request.size() != expected or not request.get("family") is String \
			or not request.get("allow_scout") is bool:
		return false
	for field in NUMBERS:
		if not request.get(field) is int or request[field] < 0:
			return false
	return request.slot < 6 and request.deadline_min <= Profiles.Solo.World.MAX_MINUTE


## Indeks pozycji i numer próby są liczone od zera. Typ i szablon są stałe w tej wersji.
static func quest_seed(request: Dictionary) -> String:
	var parts := [VERSION,request.profile_seed,request.generation,request.get("origin",request.slot)]
	## Zerowy licznik zachowuje ziarna profili sprzed LL-041/13.
	if request.get("replacement",0) > 0:
		parts.append(request.replacement)
	return JSON.stringify(parts).sha256_text()


static func catalog_id() -> String:
	return JSON.stringify([World.CATALOG.data,World.DATA.data],"",true).sha256_text()


static func _variant(id: String) -> String:
	return Profiles.Access.Market.VERSION if id == "market" else VARIANT


static func map_seed(quest: String, family: String, k: int, attempt: int) -> int:
	return seed_for_version(quest,Maps.VERSION,_variant(family),family,k,attempt)


static func seed_for_version(quest: String, version: String, variant: String,
		family: String, k: int, attempt: int) -> int:
	var parts := [quest,version,variant,family,k,attempt]
	return JSON.stringify(parts).sha256_text().left(8).hex_to_int() & 0x7fffffff


static func _reason(pair: Dictionary) -> String:
	if pair.reference.code != "THRESHOLD_MET":
		return pair.reference.code
	return "SELECTED" if pair.available else pair.player.code


var result: Dictionary
var request: Dictionary
var profile: Dictionary
var evidence: Dictionary
var family: String
var k: int
var day: int
var generator := Maps.new()


## CI i panel korzystają z tego samego licznika. Edytor wywołuje advance raz na klatkę.
static func select(input: Dictionary, state: Dictionary, proof: Dictionary = {}) -> Dictionary:
	var job := new(input,state,proof)
	while job.result.code == "SEARCHING":
		job.advance()
	return job.result


func _init(input: Dictionary, state: Dictionary, proof: Dictionary = {}) -> void:
	result = {"code":"BAD_REQUEST","version":VERSION,"map_version":Maps.VERSION,
		"variant":VARIANT,"attempts":[],"reserve":{},"candidate":{}}
	if not _valid(input):
		return
	request = input.duplicate()
	family = request.family
	result.variant = _variant(family)
	k = request.k
	var spec: Dictionary = Maps.FAMILIES.get(family,{})
	if spec.is_empty() or k < spec.get("min",1) or k > spec.limit:
		result.code = "NO_TEMPLATE"
		return
	profile = Profiles.snapshot(state)
	if profile.is_empty():
		result.code = "BAD_PROFILE"
		return
	day = profile.minute/1440+1
	evidence = proof.duplicate(true)
	result.quest_seed = quest_seed(request)
	result.data_id = catalog_id()
	result.trials_version = Profiles.Access.Trials.VERSION
	result.generation = request.generation
	result.slot = request.slot
	result.day = day
	result.family = family
	result.k = k
	result.code = "SEARCHING"


func advance() -> void:
	if result.code != "SEARCHING":
		return
	_attempt(result.attempts.size())
	if result.code == "SEARCHING" and result.attempts.size() == LIMIT:
		_reserve()


## Zachowanie karty nie pozwala zastąpić wskazanego układu inną próbą.
func verify_layout(attempt: int, signature: String) -> void:
	if result.code != "SEARCHING" or not result.attempts.is_empty():
		return
	_attempt(attempt)
	if result.code != "SELECTED" or result.candidate.world.map.signature != signature:
		result.candidate = {}
		result.code = "INVALID_KEEP"


func _attempt(attempt: int) -> void:
	var seed_value := map_seed(result.quest_seed,family,k,attempt)
	var row := {"attempt":attempt,"seed":seed_value,"code":"MAP_FAILED"}
	result.attempts.append(row)
	var map := generator.build(family,k,seed_value,attempt)
	if map.is_empty():
		return
	row.signature = map.signature
	var world := World.populate(map,day)
	if world.is_empty():
		row.code = "WORLD_FAILED"
		return
	var pair := Profiles.compare_snapshot(world,profile,request.deadline_min,evidence,request.allow_scout)
	row.code = _reason(pair)
	row.object = pair.reference.get("object","")
	row.reference = pair.reference.code
	row.player = pair.player.code
	row.map_count = pair.reference.get("threshold",{}).get("eligible",0)
	row.player_count = pair.player.get("eligible",0)
	if pair.available:
		result.code = "SELECTED"
		result.candidate = {"world":pair.player.visit_world,"comparison":pair}
		pair.player.erase("visit_world")
		pair.reference.erase("visit_world")


func _reserve() -> void:
	result.code = "RESERVE_REQUIRED"
	result.reserve = {"version":VERSION,"map_version":Maps.VERSION,"variant":result.variant,
		"data_id":result.data_id,"trials_version":result.trials_version,"generation":request.generation,
		"quest_seed":result.quest_seed,"slot":request.slot,"family":family,"k":k,
		"deadline_min":request.deadline_min,"allow_scout":request.allow_scout,"no_purchase":true}
