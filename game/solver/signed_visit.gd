@tool
extends RefCounted

const Board = preload("map_board.gd")
const Run = preload("res://sim/time/zone_run.gd")
const Single = preload("single_visit.gd")
const Disk = preload("res://core/offline/disk.gd")
const Profiles = Board.Profiles
const World = Profiles.World
const Access = Profiles.Access


## Operacja jest dostępna tylko w wydzielonym katalogu podglądu autora.
static func technical(path: String) -> bool:
	var root := path.get_base_dir().get_base_dir().simplify_path()
	return root.get_base_dir() == "user://ll_levels/offer_preview"


static func request(id: String) -> Dictionary:
	return {"kind":"board/execute-preview","id":id}


static func _identity(a: Dictionary, point: Array) -> String:
	return Disk.hash_of(["signed-1",a.id,a.digest,a.offer.quest_seed,point,a.offer.method])


static func valid_report(a: Dictionary, r: Dictionary, world: Dictionary) -> bool:
	var method: String = a.offer.method
	if r.get("contract") != a.id or r.get("signature") != a.offer.signature or r.get("method") != method \
			or r.get("start") != a.entry or r.get("finish") != a.entry+1440 or r.finish > a.deadline \
			or not r.get("fatigue") is int or r.fatigue not in range(101) \
			or not is_same(r.get("training"),a.offer.storm >= 4) or not r.get("tool") is String \
			or not r.get("hp") is int or r.hp not in range(101) or (r.tool == "") != (r.hp == 0) \
			or not r.get("lures") is int or r.lures not in range(Access.Market.MAX_LURES+1) \
			or (method == "force" and r.hp < 10) or (method == "distract" and r.lures < 1) \
			or not r.get("entry") is Array or r.entry.size() != 2 \
			or not r.entry[0] is int or not r.entry[1] is int:
		return false
	if not world.get("map") is Dictionary or not world.map.get("entries") is Array \
			or Vector2i(r.entry[0],r.entry[1]) not in world.map.entries:
		return false
	return Run.valid(r.get("run"),_identity(a,r.entry),method,
		["TIME_WINDOW","KEY_LATE","NPC_UNAVAILABLE","NO_PLAN"],1800,r.fatigue)


## Dziennik operacji v2 jest dopisywany atomowo. Zmiana wersji generatora
## nie wymaga odtwarzania symulacji dla już zapisanego wyniku.
static func restore(ledger: Dictionary, saved: Dictionary, output: Dictionary, world := {}) -> Error:
	output.clear()
	var key := Disk.hash_of(request(saved.id))
	for op: Dictionary in ledger.ops.values():
		var result: Dictionary = op.result
		if op.hash != key and result.get("signed_visit") != saved.id:
			continue
		if world.is_empty():
			var decoded: Variant = Marshalls.base64_to_variant(saved.world,false)
			if not decoded is Dictionary:
				return ERR_FILE_CORRUPT
			world = decoded
		if not output.is_empty() or op.hash != key or result.get("signed_visit") != saved.id \
				or not result.get("report") is Dictionary or result.report.is_empty() \
				or result.get("checksum") != Disk.hash_of([saved,result.report]) \
				or not valid_report(saved,result.report,world):
			output.clear()
			return ERR_FILE_CORRUPT
		output.merge(result.report.duplicate(true))
	return OK


static func resolve(s: Dictionary, w: Dictionary) -> Dictionary:
	var a: Dictionary = s.board.active
	var offer: Dictionary = a.offer
	# Wersja układu jest zapisana także w identyfikatorze tablicy.
	if not w.map.get("version") is String:
		return {}
	var version: String = w.map.version
	var number := version.trim_prefix("rooms-").to_int()
	var versions := str(s.board.get("version","")).split("/")
	if version != Board.Maps.VERSION and (versions.size() != 4 or versions[2] != version \
			or number <= 0 or version != "rooms-"+str(number) \
			or number >= Board.Maps.VERSION.trim_prefix("rooms-").to_int()):
		return {}
	var seed := Board.Candidate.seed_for_version(offer.quest_seed,version,offer.variant,
		offer.family,offer.k,offer.attempt)
	if s.minute != a.start or a.entry+1440 > a.deadline or a.entry+1440 > Profiles.Solo.World.MAX_MINUTE \
			or w.map.get("seed") != seed \
			or offer.variant != Board.Candidate._variant(offer.family):
		return {}
	var training: bool = offer.storm >= 4
	var p := Profiles.snapshot(Board.visit_state(s,training))
	if p.is_empty():
		return {}
	var clock := Profiles.Solo.new(p.minute,p.fatigue,p.gold)
	if not clock.act("scout") or clock.minute != a.entry:
		return {}
	# Jedynym dowodem gracza jest zachowany fakt o bramie z chwili zwiadu.
	if not w.get("facts") is Array or w.facts.size() != 1 or not w.facts[0] is Dictionary \
			or w.facts[0].get("topic") != "gate":
		return {}
	var gate := World.gate_at(w,a.entry)
	if gate.is_empty() or gate != w.facts[0]:
		return {}
	# Walidator rozdziela źródła dnia wizyty od dowodu gracza.
	# Mapa, obiekty i obsada pochodzą bezpośrednio z podpisanej umowy.
	var visit := w.duplicate()
	visit.facts = World.sources(w.map,w.day)
	var options := {"scout":true,"wait_min":0,"deadline_min":a.deadline,
		"uses":int(p.hp >= 10),"lures":p.lures,"fatigue":clock.fatigue}
	var checked := Access.run(visit,options,gate,a.id,version)
	if checked.code != "PLAN_OK" or checked.start_min != a.entry:
		return {}
	# Taka sama kolejność bram i próg pojedynczego planu jak przy wystawieniu.
	for plan: Dictionary in checked.plans:
		if plan.method != offer.method or not Access.Trials.summary([plan],offer.k,true).threshold.met:
			continue
		var point := [plan.entry.x,plan.entry.y]
		var identity := _identity(a,point)
		var run := Single.execute(w,options,gate,plan,identity)
		if run.is_empty():
			return {}
		return {"contract":a.id,"signature":offer.signature,"entry":point,"method":plan.method,
			"start":a.entry,"finish":a.entry+1440,"fatigue":clock.fatigue,"training":training,
			"tool":p.tool,"hp":p.hp,"lures":p.lures,"run":run}
	return {}
