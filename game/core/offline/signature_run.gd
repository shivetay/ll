extends RefCounted

const Billing = preload("res://meta/settlement.gd")
const Player = preload("res://meta/player.gd")
const C = Player.Contract
const Castle = preload("res://sim/map/castle.gd")
const Importer = preload("res://sim/input/scenario_import.gd")
const Schema = preload("res://sim/input/scenario_schema.gd")
const Editor = preload("res://sim/plan/plan_editor.gd")
const Session = preload("res://sim/visit/heist_session.gd")
const Clock = preload("countdown.gd")
const Summary = preload("visit_summary.gd")
const Notes = preload("recon_validation.gd")
const World = C.World


static func pending(s: Dictionary) -> bool:
	return not s.get("k4",{}).get("pending",{}).is_empty()


static func choose(s: Dictionary, id: String, yard: bool, owner: String) -> bool:
	if not C.active(s) or s.contract.id != id or s.has("k4") or not s.contract.proofs.is_empty() or C.slack(s) < 0:
		return false
	var source := Importer.new()
	if not source.import_file("res://data/castles/m1.json").is_empty():
		return false
	var data := source.snapshot()
	data.location.patrol_version = 1
	if yard:
		data.location.courtyard = 1
	s.k4 = {"layout_hash":fingerprint([id,data.location,data.seed,owner]),"id":id,"yard":yard,"map":data.location,"seed":data.seed,"gold":data.profile.gold,
		"vigilance":0,"carried":[],"notes":[],"history":[],"draft":{},"pending":{}}
	return true


static func stage(s: Dictionary) -> String:
	return "signature" if s.contract.proofs.is_empty() else "copy"


static func suggested(s: Dictionary) -> int:
	var now: int = s.minute
	var clock: int = World.at(now).clock
	if stage(s) == "copy":
		return now if clock >= 540 and clock <= 550 else now + World.wait_until(now,540)
	if clock >= 780 and clock <= 835:
		return now
	var wait := World.wait_until(now,780)
	## Przy starcie bloku tuż po 13 wejście kilka minut przed dyżurem zostawia czas na wyjście.
	return now + mini(wait,1430)


static func scenario(s: Dictionary, owner: String) -> Dictionary:
	var source := Importer.new()
	if not source.import_file("res://data/castles/m1.json").is_empty():
		return {}
	var data := source.snapshot()
	var run: Dictionary = s.k4
	data.location = run.map.duplicate(true)
	data.seed = run.seed
	data.world.minute = s.minute
	data.profile.gold = run.gold
	data.profile.fatigue = s.fatigue
	data.contract.deadline_min = s.contract.deadline
	data.knowledge.facts[0].expires_min = s.contract.deadline
	var rules := Player.rules(Player.frozen(s,owner))
	rules.merge({"k4":stage(s),"suggested":suggested(s),"vigilance":run.vigilance,
		"inventory":true,"carried":run.carried.duplicate(),"survey":survey(s)})
	if s.contract.scout >= 0:
		rules["survey_at"] = s.contract.scout + 720
	data.k4 = rules
	return data


static func survey(s: Dictionary) -> bool:
	return s.contract.scout >= 0 and s.minute < s.contract.scout + 720 + World.DAY


static func view(s: Dictionary, owner: String) -> Castle.View:
	var data := scenario(s,owner)
	if data.is_empty():
		return null
	var projected := Castle.project(data)
	projected.notes.add_reports(s.k4.notes)
	return projected


static func plan(s: Dictionary, owner: String) -> Dictionary:
	var known := view(s,owner)
	if known == null:
		return {}
	var editor := Editor.new(known)
	var draft := {"entry":editor.entry,"start_min":editor.start,"steps":editor.steps,"selected":-1}
	draft.bag = Editor.Bag.suggest(draft,known.rules.gold,known)
	return draft


static func valid_plan(plan_data: Dictionary) -> bool:
	if plan_data.get("entry") not in ["west","south"] or not plan_data.get("start_min") is int \
			or not plan_data.get("steps") is Array or not plan_data.get("selected") is int \
			or not Editor.Bag.valid(plan_data.get("bag")):
		return false
	if plan_data.selected < -1 or plan_data.selected >= plan_data.steps.size() \
			or not plan_data.get("target","") is String or not plan_data.get("page",0) is int \
			or not plan_data.get("delay",10) is int or not plan_data.get("deck_page",0) is int:
		return false
	for field in ["auto_pack","large","deck_open"]:
		if not plan_data.get(field,false) is bool:
			return false
	var schema := Schema.new()
	schema.cards = true
	schema.check_draft(plan_data.entry,plan_data.start_min,plan_data.steps)
	return schema.errors.is_empty() and Editor.Backup.valid(plan_data.get("backup",Editor.Backup.DEFAULT),plan_data.steps)


static func change(s: Dictionary, owner: String, id: String, op: String, draft: Dictionary) -> bool:
	if not C.active(s) or s.contract.id != id or not s.has("k4"):
		return false
	if op == "reveal":
		return pending(s) and Clock.left(s.k4.pending) == 0 and _reveal(s)
	if pending(s) or C.slack(s) < 0 or not valid_plan(draft):
		return false
	if op == "draft":
		s.k4.draft = draft.duplicate(true)
		return true
	if op != "launch":
		return false
	var data := scenario(s,owner)
	if data.is_empty():
		return false
	var session := Session.new(data)
	session.reports = s.k4.notes
	var number: int = s.k4.history.size()+1
	var r := session.play(draft,false,number)
	if r.is_empty():
		return false
	var visit := id+"/visit/"+str(number)
	var state := {"profile":data.profile,"fatigue":s.fatigue,"scenario":data,"draft":draft,
		"knowledge":{"rows":data.knowledge.visible_rows},"recon":{"notes":s.k4.notes}}
	if number == 2:
		state.parent_visit = s.k4.history[0].visit_id
	Summary.record(r,state,visit)
	for row: Dictionary in r.timeline:
		if row.action == "use" and row.get("outcome","") == "":
			r["conversation"] = [row.start_s,row.end_s]
			break
	r["projection"] = view(s,owner).snapshot()
	r["owner"] = owner
	r["stage"] = stage(s)
	r["entry_min"] = draft.start_min
	r["digest"] = session.archive_trace().sha256_text()
	## Tylko jawny przebieg z planera. Czas wyniku zdradzałby wcześniejszy odwrót.
	r["plan_s"] = r.planned.back().end_s
	r["checksum"] = fingerprint(r)
	s.k4.pending = {"id":visit,"phase":"committed_hidden","duration_s":Clock.duration(r.plan_s),"report":r}
	s.k4.draft = draft.duplicate(true)
	return true


## Wynik i licznik są zapisane razem. Odsłonięcie zużywa wynik dokładnie raz.
static func _reveal(s: Dictionary) -> bool:
	var run: Dictionary = s.k4
	var r: Dictionary = run.pending.report
	if not resolve(s,r):
		return false
	run.notes.append_array(Notes.discoveries(r,run.notes.size()))
	run.gold = r.kit.gold
	s.fatigue = r.fatigue
	r.erase("checksum")
	r["checksum"] = fingerprint(r)
	run.history.append(r)
	if not Billing.visit(s,r):
		return false
	run.pending = {}
	run.draft = {}
	if r.contract != "ACTIVE":
		Player.Study.advance(s,r.contract)
	return true


## Schwytanie liczymy raz. W pozostałych przypadkach obowiązuje próg alarmu z Ech.
static func vigilance(previous: int, report: Dictionary) -> int:
	var gain := 40 if report.code == "CAUGHT" else (25 if report.peak_alarm >= 2 else 0)
	return mini(100,previous+gain)


static func resolve(s: Dictionary, r: Dictionary) -> bool:
	var c: Dictionary = s.contract
	var run: Dictionary = s.k4
	if not C.active(s) or r.stage != stage(s) or r.return_min != s.minute + World.DAY \
			or r.return_min > c.deadline or C.slack(s) < 0:
		return false
	var proof: bool = r.effects.has("signature") if r.stage == "signature" else r.code == "SUCCESS" and r.effects.has("ledger")
	if proof:
		var key: String = "" if r.stage == "signature" else c.key
		if r.stage == "signature" and not r.has("conversation"):
			return false
		## Dowód rozmowy powstaje w chwili skutku, także przy późniejszym schwytaniu.
		var at: int = r.conversation[1] if r.stage == "signature" else r.tick
		if not C.record(s,c.id,r.visit_id,r.stage,r.entry_min,at,key,r.get("conversation",[])):
			return false
	else:
		s.minute = r.return_min
		C._close(c,"failed",s.minute)
	for flag in ["door","dark","safe","trace"]:
		if r.effects.has(flag) and flag not in run.carried:
			run.carried.append(flag)
	run.vigilance = vigilance(run.vigilance,r)
	r["vigilance"] = run.vigilance
	r["seal"] = "trace" not in run.carried
	r["weight"] = C.weight(c)
	r.contract = c.status.to_upper()
	return true


## Łączymy dowody, historię i oczekujący wynik wyłącznie w obrębie jednego profilu.
static func valid(s: Dictionary, owner: String) -> bool:
	if not s.has("k4"):
		return s.get("contract",{}).get("status") != "failed"
	var k: Variant = s.k4
	if not s.has("contract") or not k is Dictionary or k.get("id") != s.contract.id \
			or not k.get("yard") is bool or not k.get("map") is Dictionary or not k.get("seed") is String \
			or k.map.has("courtyard") != k.yard or not k.get("history") is Array or k.history.size() > 2 \
			or not k.get("draft") is Dictionary or not k.get("pending") is Dictionary \
			or not k.get("gold") is int or not k.get("vigilance") is int or not k.get("notes") is Array or not k.get("carried") is Array:
		return false
	if not k.draft.is_empty() and not valid_plan(k.draft):
		return false
	if k.get("layout_hash") != fingerprint([k.id,k.map,k.seed,owner]):
		return false
	var history: Array = k.history.duplicate()
	if not k.pending.is_empty():
		if not C.active(s) or k.draft.is_empty() or history.size() >= 2 or k.pending.get("phase") != "committed_hidden" \
				or k.pending.get("id") != k.id+"/visit/"+str(history.size()+1):
			return false
		history.append(k.pending.get("report"))
	var proofs := 0
	var alert := 0
	var flags := []
	var notes := []
	var gold := 120
	var end: int = s.contract.start
	for i in history.size():
		var r: Variant = history[i]
		var visit: String = k.id+"/visit/"+str(i+1)
		if not r is Dictionary or r.get("owner") != owner or r.get("visit_id") != visit \
				or r.get("number") != i+1 or r.get("courtyard") != k.yard or r.get("gold_before") != gold \
				or r.get("stage") != ("signature" if i == 0 else "copy") or r.get("deadline") != s.contract.deadline \
				or not r.get("tick") is int or not r.get("return_min") is int or r.return_min < end+World.DAY \
				or r.return_min > s.contract.deadline or not r.get("projection") is Dictionary \
				or not r.get("kit") is Dictionary or not r.kit.get("gold") is int or not r.get("effects") is Dictionary:
			return false
		var copy: Dictionary = r.duplicate()
		copy.erase("checksum")
		if r.get("checksum") != fingerprint(copy):
			return false
		if i == k.history.size():
			## Starsze odliczanie K4 zapisano przed wprowadzeniem pola plan_s.
			if r.has("plan_s") and (not r.plan_s is int or not r.get("planned") is Array or r.planned.is_empty() \
					or not r.planned.back() is Dictionary or r.planned.back().get("end_s") != r.plan_s):
				return false
			return r.return_min == s.minute+World.DAY and k.pending.get("duration_s") == Clock.duration(r.get("plan_s",r.tick)) \
				and r.steps == k.draft.steps and r.entry_min == k.draft.start_min and k.history.size() == s.contract.proofs.size() \
				and k.notes == notes and k.carried == flags and k.vigilance == alert and k.gold == gold
		end = r.return_min
		if end > s.minute or r.contract not in ["ACTIVE","DONE","FAILED"]:
			return false
		if r.contract != "FAILED":
			if proofs >= s.contract.proofs.size() or s.contract.proofs[proofs].visit != visit \
					or s.contract.proofs[proofs].start + World.DAY != end:
				return false
			proofs += 1
		if r.contract != "ACTIVE" and (i+1 != history.size() or s.contract.status.to_upper() != r.contract):
			return false
		gold = r.kit.gold
		alert = vigilance(alert,r)
		for flag in ["door","dark","safe","trace"]:
			if r.effects.has(flag) and flag not in flags:
				flags.append(flag)
		notes.append_array(Notes.discoveries(r,notes.size()))
	if s.contract.status == "failed" and (history.is_empty() or history.back().contract != "FAILED"):
		return false
	return proofs == s.contract.proofs.size() and k.notes == notes and k.get("carried") == flags \
		and k.vigilance == alert and k.gold == gold


static func fingerprint(value: Variant) -> String:
	return JSON.stringify(value).sha256_text()
