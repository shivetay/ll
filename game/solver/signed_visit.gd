@tool
extends RefCounted

const Board = preload("map_board.gd")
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


## Dziennik operacji v2 jest dopisywany atomowo. Zmiana wersji generatora
## nie wymaga odtwarzania symulacji dla już zapisanego wyniku.
static func restore(ledger: Dictionary, saved: Dictionary, output: Dictionary) -> Error:
	output.clear()
	var key := Disk.hash_of(request(saved.id))
	for op: Dictionary in ledger.ops.values():
		var result: Dictionary = op.result
		if op.hash != key and result.get("signed_visit") != saved.id:
			continue
		if not output.is_empty() or op.hash != key or result.get("signed_visit") != saved.id \
				or not result.get("report") is Dictionary or result.report.is_empty() \
				or result.get("checksum") != Disk.hash_of([saved,result.report]):
			output.clear()
			return ERR_FILE_CORRUPT
		output.merge(result.report.duplicate(true))
	return OK


static func resolve(s: Dictionary, w: Dictionary) -> Dictionary:
	var a: Dictionary = s.board.active
	var offer: Dictionary = a.offer
	if s.minute != a.start or a.entry+1440 > a.deadline or a.entry+1440 > Profiles.Solo.World.MAX_MINUTE \
			or w.map.get("seed") != Board.Candidate.map_seed(offer.quest_seed,offer.family,offer.k,offer.attempt) \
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
	var checked := Access.run(visit,options,gate,a.id)
	if checked.code != "PLAN_OK" or checked.start_min != a.entry:
		return {}
	# Taka sama kolejność bram i próg pojedynczego planu jak przy wystawieniu.
	for plan: Dictionary in checked.plans:
		if plan.method != offer.method or not Access.Trials.summary([plan],offer.k,true).threshold.met:
			continue
		var point := [plan.entry.x,plan.entry.y]
		var identity := Disk.hash_of(["signed-1",a.id,a.digest,offer.quest_seed,point,plan.method])
		var run := Single.execute(w,options,gate,plan,identity)
		if run.is_empty():
			return {}
		return {"contract":a.id,"signature":offer.signature,"entry":point,"method":plan.method,
			"start":a.entry,"finish":a.entry+1440,"fatigue":clock.fatigue,"training":training,
			"tool":p.tool,"hp":p.hp,"lures":p.lures,"run":run}
	return {}
