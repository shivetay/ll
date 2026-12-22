extends RefCounted

const Player = preload("res://meta/player.gd")
const Summary = preload("visit_summary.gd")
const Clock = preload("countdown.gd")
const Bag = preload("res://sim/plan/loadout.gd")
const ReconSave = preload("recon_validation.gd")
const Store = preload("store.gd")
const Importer = preload("res://sim/input/scenario_import.gd")
const Schema = preload("res://sim/input/scenario_schema.gd")
const View = preload("res://sim/recon/knowledge_view.gd")
const Backup = preload("res://sim/plan/backup.gd")
const Preview = preload("res://sim/plan/plan_preview.gd")
const Session = preload("res://sim/visit/heist_session.gd")
var owner: Store
var store: Store
var scenario := {}
var view: View


func _init(active: Store) -> void:
	store = active


func load_scenario() -> Error:
	var importer := Importer.new()
	var state: Dictionary = store.data.state
	if state.has("scenario"):
		if not importer.import_text(JSON.stringify(state.scenario), "save").is_empty():
			return ERR_FILE_CORRUPT
	elif not importer.import_file("res://data/castles/m0.json").is_empty():
		return ERR_INVALID_DATA
	scenario = importer.snapshot()
	view = importer.knowledge_view()
	if not state.knowledge.is_empty():
		## Weryfikuj każdą obserwację z jej pierwotnym terminem lub premią Czytelni.
		var expected := view.snapshot()
		var extended := importer.knowledge_view(3).notes.snapshot()
		view.notes.extend_library(view.minute,view.deadline,5)
		var archive := view.notes.snapshot()
		if not state.knowledge.get("facts") is Dictionary:
			return ERR_FILE_CORRUPT
		for id: String in expected.facts:
			if state.knowledge.facts.get(id) == extended[id]:
				expected.facts[id] = extended[id]
			elif state.knowledge.facts.get(id) == archive[id]:
				expected.facts[id] = archive[id]
		if expected != state.knowledge:
			return ERR_FILE_CORRUPT
		view.resume(expected)
	if state.has("recon"):
		if not ReconSave.valid(state, scenario, store.data.visits):
			return ERR_FILE_CORRUPT
		view.notes.add_reports(state.recon.notes)
		if state.has("parent_visit"):
			var history: Array = store.data.visits.history
			var first: Dictionary = history[-2 if store.data.visits.phase == "revealed" else -1].report
			view.minute = first.return_min
			view.rules.gold = first.kit.gold
			view.rules.fatigue = first.fatigue
		if view.rules.has("cards"):
			view.rules.merge(_limits())
			if view.rules.has("patrol"):
				view.rules["inventory"] = true
				view.rules["heat_band"] = int(state.profile.heat / 25)
	if not state.draft.is_empty() and not _valid_draft(state.draft):
		return ERR_FILE_CORRUPT
	return OK


## Parametry postaci są niezależne od pieniędzy i zapasu sprzętu scenariusza M1.
func attach(player: Store) -> void:
	owner = player
	view.rules.erase("storm")
	view.rules.erase("training_kit")
	if view.rules.has("cards"):
		view.rules.merge(_limits(), true)


func _gear(frozen: Dictionary) -> void:
	frozen.gear = Player.Economy.freeze(owner.data.state)
	var storm: Dictionary = store.data.state.get("storm",{})
	if storm.get("owner") == owner.id and can_edit():
		frozen.storm = storm.tier
		if storm.tier >= 4:
			frozen.gear.pick = ""
			frozen.gear.bonus = 0


func _limits() -> Dictionary:
	if owner == null or not owner.data.state.has("hero"):
		return Player.limits(store.data.state.ranks)
	var frozen := Player.frozen(owner.data.state, owner.id)
	if view.rules.has("patrol"):
		_gear(frozen)
		if store.data.state.has("parent_visit"):
			frozen.vigilance = Player.Echo.alert(owner.data.state,store.data.state.parent_visit,owner.data.state.minute)
	return _player_rules(frozen, store.data.state)


## Zachowaj limit starszego zlecenia również przy wznowieniu zamiaru.
func _player_rules(player: Dictionary, state: Dictionary) -> Dictionary:
	var rules := Player.rules(player)
	if player.has("vigilance"):
		rules.vigilance = player.vigilance
	if not state.has("profile_slots"):
		rules.slots = maxi(rules.slots, Player.limits(state.ranks).slots)
		rules.hero.slots = rules.slots
	return rules


func _valid_draft(draft: Dictionary) -> bool:
	if draft.get("entry") not in view.entries or not draft.get("steps") is Array \
			or not draft.get("start_min") is int or not draft.get("selected") is int \
			or draft.selected < -1 or draft.selected >= draft.steps.size() \
			or not draft.get("page", 0) is int or not draft.get("delay", 10) is int \
			or not draft.get("deck_page", 0) is int or not draft.get("deck_open", false) is bool \
			or not draft.get("large", false) is bool or not draft.get("target", "") is String:
		return false
	if not draft.get("auto_pack", false) is bool:
		return false
	if draft.has("bag") and (not view.rules.has("patrol") or not Bag.valid(draft.bag)):
		return false
	var schema := Schema.new()
	schema.cards = view.rules.has("cards")
	schema.check_draft(draft.entry, draft.start_min, draft.steps)
	return schema.errors.is_empty() and (not draft.has("backup") or (schema.cards and Backup.valid(draft.backup, draft.steps)))


func _freeze(draft: Dictionary) -> Dictionary:
	var next := store.snapshot()
	next.state.draft = draft.duplicate(true)
	next.state.scenario = scenario.duplicate(true)
	## W M1 źródłem dodatkowych faktów jest notatnik. Odtwarzaj je raz po walidacji.
	if not next.state.has("recon"):
		next.state.knowledge = view.snapshot()
	return next


func owns_report(report: Dictionary) -> bool:
	return not report.has("player") or (owner != null and owner.id == report.player.id)


func can_edit() -> bool:
	if store.data.state.has("storm"):
		var visits: Dictionary = store.data.visits
		## Zakończona umowa nie rezerwuje wspólnego slotu kolejnej postaci.
		if visits.phase == "revealed" and not visits.dry and visits.history.back().report.get("contract") in ["DONE","FAILED"]:
			return true
		var storm: Dictionary = store.data.state.storm
		if owner == null or owner.id != storm.owner:
			return false
		if not store.data.state.has("parent_visit") and visits.phase == "draft":
			return storm.tier == mini(5,owner.data.state.get("billing",{}).get("losses",0))
	return not store.data.state.has("parent_visit") or owns_report(store.data.visits.history.back().report)


func save_draft(draft: Dictionary) -> Error:
	if store.data.visits.phase == "revealed" and store.data.state.has("recon") and not store.data.visits.dry:
		return ERR_BUSY
	if store.data.visits.phase in ["intent", "committed_hidden"]:
		return ERR_BUSY
	if not can_edit():
		return ERR_UNAUTHORIZED
	if not _valid_draft(draft):
		return ERR_INVALID_DATA
	if store.data.visits.phase == "draft" and store.data.state.draft == draft \
			and store.data.state.knowledge == view.snapshot():
		return OK
	var next := _freeze(draft)
	if next.visits.phase == "revealed":
		next.visits.history.back().read = true
	next.visits.phase = "draft"
	return store.commit(next.ledger.seq + 1, {"draft": draft}, next, {})


func prepare(draft: Dictionary, dry: bool) -> Error:
	if dry and store.data.state.has("parent_visit"):
		return ERR_BUSY
	if store.data.visits.phase != "draft":
		return ERR_BUSY
	if not can_edit():
		return ERR_UNAUTHORIZED
	if not _valid_draft(draft):
		return ERR_INVALID_DATA
	if view.rules.has("cards"):
		view.rules.merge(_limits(), true)
	var prepared := View.new()
	prepared.resume(view.snapshot())
	if view.rules.has("patrol") and not draft.has("bag"):
		draft = draft.duplicate(true)
		draft.bag = Bag.suggest(draft, view.rules.gold, view)
	if not Bag.equip(prepared, draft):
		return ERR_INVALID_DATA
	var check := Preview.new(prepared).evaluate(draft.entry, draft.start_min, draft.steps, draft.get("backup", Backup.DEFAULT))
	if not check.errors.is_empty() or (not dry and check.forecast.get("failure_step", 0) > 0):
		return ERR_INVALID_DATA
	var next := _freeze(draft)
	var seq: int = next.ledger.seq + 1
	var id := "%s-%d-%d" % [store.id, store.generation, seq]
	next.visits.merge({"phase": "intent", "id": id, "dry": dry, "op_id": seq,
		"seed": scenario.seed, "reserved": [draft.bag.duplicate()] if draft.has("bag") and not dry else [], "versions": Store.VERSION}, true)
	next.visits.erase("player")
	if view.rules.has("cards") and owner != null and owner.data.state.has("hero"):
		next.visits.player = Player.frozen(owner.data.state, owner.id)
		if view.rules.has("patrol"):
			_gear(next.visits.player)
			var gear: Dictionary = next.visits.player.gear
			if draft.bag.tool == 0:
				gear.pick = ""
				gear.bonus = 0
			var level: int = next.visits.player.level
			if next.state.has("parent_visit"):
				var initial: Dictionary = next.visits.history.back().report.get("player",next.visits.player)
				level = initial.get("billing",initial).level
				next.visits.player.vigilance = view.rules.get("vigilance",0)
			var minutes: int = next.state.scenario.world.minute - ReconSave.START
			next.visits.player.billing = {"version":2,"level":level,"scouted":minutes > 0,"scout_minutes":minutes}
	if not dry and view.rules.has("patrol"):
		next.visits.duration_s = Clock.duration(check.forecast.end_s)
		next.visits["summary_version"] = 1
	return store.commit(seq, {"start": id, "dry": dry, "draft": draft}, next, {"visit": id})


## M0 rozgrywa niezależne próby zamku. Tylko intent może uruchomić symulację.
func resume() -> Error:
	var status := store.reload_current()
	if status != OK:
		return status
	var next := store.snapshot()
	var visit: Dictionary = next.visits
	if visit.phase == "committed_hidden":
		if Clock.left(visit) > 0:
			return OK
		if visit.get("reserved") != [next.state.draft.get("bag")] or visit.get("seed") != next.state.scenario.seed:
			return ERR_FILE_CORRUPT
		return _reveal(next, visit.pending, "")
	if visit.phase != "intent":
		return OK
	## Również bez restartu wykonuj wyłącznie migawkę opublikowaną z zamiarem.
	var frozen: Variant = next.state.get("scenario")
	if not frozen is Dictionary or not frozen.has("seed"):
		return ERR_FILE_CORRUPT
	if visit.get("versions") != Store.VERSION or visit.get("seed") != frozen.seed:
		return ERR_UNAVAILABLE
	if visit.get("op_id") != next.ledger.seq or not visit.get("dry") is bool \
			or not visit.get("id") is String or next.state.draft.is_empty():
		return ERR_FILE_CORRUPT
	var expected := [next.state.draft.bag] if not visit.dry and next.state.draft.has("bag") else []
	if visit.get("reserved", []) != expected:
		return ERR_FILE_CORRUPT
	## Zachowaj godzinę rozpoznania. Późniejszy powrót nie oznacza wykonanego zwiadu.
	var baseline: Dictionary = frozen.duplicate(true)
	if next.state.has("parent_visit"):
		baseline.profile.gold = next.state.profile.gold
		baseline.profile.fatigue = next.state.fatigue
		if next.state.draft.start_min < next.state.minute:
			return ERR_INVALID_DATA
	var session := Session.new(baseline)
	if next.state.has("recon"):
		if not ReconSave.valid(next.state, frozen, visit):
			return ERR_FILE_CORRUPT
		session.reports = next.state.recon.notes.duplicate(true)
		session.limits = _player_rules(visit.player, next.state) if visit.has("player") else Player.limits(next.state.ranks)
	var result := session.play(next.state.draft, visit.dry, visit.op_id)
	if result.is_empty():
		return ERR_INVALID_DATA
	result.attempt = visit.attempt + 1
	if visit.get("summary_version") == 1:
		Summary.record(result, next.state, visit.id)
		if visit.has("player"):
			result.player = visit.player.duplicate(true)
	var trace := session.archive_trace()
	var entry := {"id": visit.id, "report": result, "trace": trace.sha256_text(),
		"read": false, "remaining_s": 0}
	## Zamiary sprzed LL-024 nie mają czasu prezentacji.
	if not visit.has("duration_s"):
		return _reveal(next, entry, trace)
	visit.phase = "committed_hidden"
	visit.pending = entry
	var saved := store.commit(next.ledger.seq + 1, {"resolve": visit.id}, next, {"visit": visit.id}, trace)
	if saved == OK:
		Clock.start(visit.id)
	return saved


func counting() -> bool:
	return store.data.visits.phase == "committed_hidden"


func remaining() -> int:
	return Clock.left(store.data.visits)


func _reveal(next: Dictionary, entry: Dictionary, trace: String) -> Error:
	var visit: Dictionary = next.visits
	var result: Dictionary = entry.report
	var timed: bool = visit.phase == "committed_hidden"
	visit.erase("pending")
	visit.erase("duration_s")
	visit.erase("summary_version")
	visit.attempt += 1
	visit.phase = "revealed"
	visit.reserved = []
	visit.history.append(entry)
	if visit.history.size() > 10:
		visit.history[-11].report.erase("track")
	if not visit.dry:
		if result.has("kit"):
			next.state.profile.gold = result.kit.gold
		if next.state.has("recon") and result.has("discoveries"):
			var notes: Array = next.state.recon.notes
			notes.append_array(ReconSave.discoveries(result, notes.size()))
		## Powrót z niezależnego M0 nie może cofnąć kalendarza profilu.
		next.state.minute = result.return_min if next.state.has("recon") else maxi(next.state.minute,result.return_min)
		if Player.Contract.active(next.state):
			Player.Contract.expire(next.state)
			Store.Billing.close(next.state)
		next.state.fatigue = result.fatigue
	if timed and not ReconSave.valid(next.state, next.state.scenario, visit):
		return ERR_FILE_CORRUPT
	var request := {"reveal": visit.id} if timed else {"resolve": visit.id}
	var saved := store.commit(next.ledger.seq + 1, request, next,
		{"visit": visit.id, "attempt": visit.attempt}, trace)
	if saved == OK and timed:
		Clock.finish(visit.id)
	if saved == OK and next.state.has("recon") and not visit.dry and view != null:
		view.notes.add_reports(next.state.recon.notes)
	return saved


func report() -> Dictionary:
	var visit: Dictionary = store.data.visits
	if visit.phase != "revealed" or visit.history.is_empty():
		return {}
	return archived(visit.id)


func was_read(entry: Dictionary) -> bool:
	if entry.get("read") == true:
		return true
	return owner != null and owner.data.state.get("read_reports", {}).get(entry.id) == true


func archive() -> Array:
	var entries := []
	var history: Array = store.data.visits.history
	for i in range(history.size() - 1, -1, -1):
		var entry: Dictionary = history[i]
		var r: Dictionary = entry.report
		if not r.dry:
			entries.append({"id": entry.id, "attempt": r.attempt, "back": r.return_min,
				"read": was_read(entry),
				"outcome": r.get("outcome", r.code), "yard": _archive_yard(entry)})
	return entries


## Wariant bieżącego scenariusza nie opisuje poprzednich umów.
func _archive_yard(entry: Dictionary) -> Variant:
	var report: Dictionary = entry.report
	if report.has("courtyard"):
		return report.courtyard
	var visits: Dictionary = store.data.visits
	if visits.phase == "revealed" and visits.id == entry.id:
		return store.data.state.scenario.location.has("courtyard")
	for event: Dictionary in report.get("security", []):
		if event.kind in ["BARK", "WITNESS"]:
			return true
	return null


func archived(id: String) -> Dictionary:
	var visits: Dictionary = store.data.visits
	for i in range(visits.history.size() - 1, -1, -1):
		var entry: Dictionary = visits.history[i]
		if entry.id == id:
			var result: Dictionary = entry.report.duplicate(true)
			if i < visits.history.size() - 10 or entry.trace not in visits.traces:
				result.erase("track")
			else:
				_verify_track(result, entry.trace)
			return result
	return {}


func _verify_track(result: Dictionary, hash_id: String) -> void:
	var file: String = store.path + "/traces/" + hash_id + ".json"
	var trace := store.disk.text(file)
	if trace.is_empty() or trace.sha256_text() != hash_id:
		result.erase("track")
	elif result.has("rows"):
		result.track = Session.player_track(trace, result.rows)
