extends RefCounted

const City = preload("res://meta/city.gd")
const Recon = preload("res://sim/recon/recon.gd")
const Castle = preload("res://sim/map/castle.gd")
const Importer = preload("res://sim/input/scenario_import.gd")
const Reader = preload("res://sim/input/scenario_json.gd")
const Save = preload("res://core/save_service.gd")
const Slots = preload("slots.gd")
const Journey = preload("journey.gd")
signal restarted

var resumed_visit := false
var journey: Journey
var slots: Slots
var _source: Save


func open(source: Save, confirm := false) -> Error:
	_source = source
	slots = Slots.new(source, true)
	var result := slots.open(0, confirm)
	if result != OK:
		return result
	resumed_visit = slots.store.data.visits.has("duration_s")
	journey = Journey.new(slots.store)
	if not slots.store.data.state.has("recon"):
		return _start() if slots.store.data.ledger.seq == 0 else ERR_FILE_CORRUPT
	result = journey.load_scenario()
	return journey.resume() if result == OK else result


func storm_retry() -> bool:
	var data := slots.store.data
	return data.visits.phase == "draft" and data.state.has("parent_visit") and data.state.has("storm")


## Wybór pogody nie kosztuje i nie kasuje istniejącego szkicu.
func storm_offer(yard: bool, cancel := false) -> Dictionary:
	var request := _request("storm")
	request.yard = yard
	request.cancel = cancel
	var owner := journey.owner
	if owner == null or not owner.data.state.has("hero"):
		request.allowed = false
		return request
	var s: Dictionary = owner.data.state
	var tier := mini(5,s.get("billing",{}).get("losses",0))
	request.owner = owner.token()
	request.tier = tier
	var closed: bool = complete() and slots.store.data.visits.history.back().report.get("contract") in ["DONE","FAILED"]
	var selected: Dictionary = slots.store.data.state.get("storm",{})
	if cancel:
		request.allowed = request.allowed and selected.get("owner") == owner.id and yard == panel().courtyard
	else:
		var ready: bool = variant().allowed and slots.store.data.state.scenario.location.has("patrol_version")
		request.allowed = tier >= 3 and not City.Contract.active(s) and not Slots.Store.BoardRecord.active(s) \
			and journey.can_edit() and (closed or ready)
	return request


func _start(storm: Dictionary = {}) -> Error:
	var importer := Importer.new()
	if not importer.import_file("res://data/castles/m1.json").is_empty():
		return ERR_INVALID_DATA
	var data := importer.snapshot()
	data.location.patrol_version = 1
	if storm.get("yard",false):
		data.location.courtyard = 1
	var config: Variant = Reader.new().read(FileAccess.get_file_as_string("res://data/castles/observations.json"))
	if not Recon.valid_config(config, data):
		return ERR_INVALID_DATA
	var next := slots.store.snapshot()
	var state: Dictionary = next.state
	if (complete() or storm_retry()) and next.visits.history.back().report.get("contract") == "ACTIVE":
		next.visits.history.back()["abandoned"] = true
	state.erase("storm")
	if not storm.is_empty():
		state.storm = {"owner":journey.owner.id,"tier":storm.tier}
	state.scenario = data
	state.knowledge = Castle.project(data).snapshot()
	state.profile.gold = data.profile.gold
	state.minute = data.world.minute
	state.fatigue = data.profile.fatigue
	state.recon = Recon.initial(state.minute, data.contract.deadline_min)
	state.config = config
	state.draft = {}
	if journey.owner != null and journey.owner.data.state.has("hero"):
		state.profile_slots = true
	state.erase("parent_visit")
	next.visits.phase = "draft"
	var request := {"practice": data.contract.id} if storm.is_empty() else storm
	var result := slots.store.commit(next.ledger.seq + 1, request, next, {})
	return journey.load_scenario() if result == OK else result


func unread() -> int:
	var count := 0
	for entry: Dictionary in slots.store.data.visits.history:
		if not entry.report.dry and not journey.was_read(entry):
			count += 1
	return count


func complete() -> bool:
	var visits: Dictionary = slots.store.data.visits
	return visits.phase == "revealed" and not visits.dry


## Wyłącznie bieżący, otwarty kontrakt może utworzyć kolejny szkic.
func revise(id: String, step: int) -> Error:
	var store := slots.store
	var next := store.snapshot()
	var state: Dictionary = next.state
	if not complete() or next.visits.id != id or state.has("parent_visit"):
		return ERR_BUSY
	var first: Dictionary = next.visits.history.back().report
	if not journey.owns_report(first):
		return ERR_UNAUTHORIZED
	if first.get("contract") != "ACTIVE" or first.get("number") != 1 \
			or state.minute + 1440 > state.scenario.contract.deadline_min:
		return ERR_BUSY
	state["parent_visit"] = id
	## A01 przechowuje minutę kalendarza, a nie odległość od wejścia.
	var offset: int = state.minute - state.draft.start_min
	for action: Array in state.draft.steps:
		_shift_wait(action, offset)
	for rule: Dictionary in state.draft.get("backup", {}).get("rules", []):
		_shift_wait(rule.action, offset)
	state.draft.start_min = state.minute
	state.draft.selected = clampi(step, 0, state.draft.steps.size() - 1)
	state.draft.page = state.draft.selected / 6
	state.draft.deck_open = false
	next.visits.phase = "draft"
	## Potwierdzenie odczytu należy do profilu zamykającego raport.
	var seq: int = next.ledger.seq + 1
	var request := {"revise": id, "step": step}
	var result := store.commit(seq, request, next, {})
	if result == ERR_BUSY:
		var published := slots.committed_store(0, seq, request)
		if published == null or published.data.state.get("parent_visit") != id \
				or published.data.visits.phase != "draft" or published.data.state.draft != state.draft:
			return ERR_BUSY
		var resumed := Journey.new(published)
		if resumed.load_scenario() != OK:
			return ERR_FILE_CORRUPT
		if journey.owner != null:
			resumed.attach(journey.owner)
		slots.store = published
		journey = resumed
		return OK
	return journey.load_scenario() if result == OK else result


static func _shift_wait(action: Array, offset: int) -> void:
	if action[0] == "A01" and action[1] is int:
		action[1] += offset


func restart() -> Error:
	if slots.store.data.state.has("storm") and not journey.can_edit():
		return ERR_UNAUTHORIZED
	if not complete() and not storm_retry():
		return ERR_BUSY
	var result := _start()
	if result == OK:
		restarted.emit()
	return result


## Ten widok nie zawiera seeda, siatki wykonania ani nieodkrytych zdarzeń.
func panel() -> Dictionary:
	var state: Dictionary = slots.store.data.state
	var book: Dictionary = state.recon
	var reserved: int = state.draft.bag.gold if journey.counting() else 0
	return {"start": maxi(state.minute, state.draft.get("start_min", state.minute)),
		"gold": state.profile.gold - reserved, "now": state.minute, "fatigue": state.fatigue,
		"deadline": state.scenario.contract.deadline_min, "rows": state.knowledge.rows.duplicate(),
		"notes": book.notes.duplicate(true), "trace": book.trace.duplicate(true),
		"courtyard": state.scenario.location.has("courtyard"),
		"wire": Recon.status(book, "wire", state.minute), "complete": complete(),
		"report": slots.store.data.visits.phase == "revealed"}


func _request(kind: String) -> Dictionary:
	return {"kind": kind, "profile": slots.store.id, "seq": slots.store.data.ledger.seq + 1,
		"allowed": slots.store.data.visits.phase == "draft" and not slots.store.data.state.has("parent_visit")}


func variant() -> Dictionary:
	var request := _request("variant")
	var data: Dictionary = slots.store.data.state.scenario
	request.enable = not data.location.has("courtyard")
	request.allowed = request.allowed and not slots.store.data.state.has("storm") and data.location.has("security_version") and data.contract.window_s == [0, 1800]
	return request


func _wit() -> int:
	if journey.owner != null and journey.owner.data.state.has("hero"):
		return journey.owner.data.state.ranks[1]
	return slots.store.data.state.ranks[0]


func current_echo(id: String) -> bool:
	var data := slots.store.data
	if data.visits.phase == "draft":
		return data.state.get("parent_visit") == id and journey.can_edit()
	if not complete() or data.visits.id != id:
		return false
	var report: Dictionary = data.visits.history.back().report
	return report.get("contract") == "ACTIVE" and journey.owns_report(report)


func map_after_study() -> int:
	return _quote("MAP","",10).price


func offer(product: String, echo_id := "") -> Dictionary:
	return _quote(product,echo_id,0)


func _library_level() -> int:
	return City.Economy.Study.stock(journey.owner.data.state).level if journey.owner != null else 0


func _quote(product: String, echo_id: String, preview: int) -> Dictionary:
	var state: Dictionary = slots.store.data.state
	var request := _request("buy")
	request.product = product
	if product == "RUMOUR":
		var until := Recon.rumour_until(state.minute,state.scenario.contract.deadline_min,Recon.library_bonus(_library_level()))
		request.hours = (until-state.minute)/60
	if not echo_id.is_empty():
		request.echo_id = echo_id
		request.allowed = request.allowed and current_echo(echo_id)
	var discount := 0
	if journey.owner != null and journey.owner.data.state.has("hero") and journey.owner.data.state.ranks[6] > 0:
		discount = 10
	var heat: int = state.profile.heat
	if journey.owner != null and City.allowed(journey.owner.data.state):
		var player: Dictionary = journey.owner.data.state
		heat = player.profile.heat
		discount += City.Economy.Study.discount(player,product == "MAP")
		if City.Data.CONTACTS.has(product):
			discount += City.discount(player,City.Data.CONTACTS[product])
		request.owner = journey.owner.token()
	request.price = Recon.quote(state.recon, product, state.config.level, heat,
		_wit(), state.minute, discount + preview)
	request.allowed = request.allowed and request.price > 0 and state.profile.gold >= request.price
	return request


func trip(sites: Array, wait: int, duration: int) -> Dictionary:
	var state: Dictionary = slots.store.data.state
	var request := _request("scout")
	request.sites = sites.duplicate()
	request.wait = wait
	request.duration = duration
	request.route = Recon.itinerary(sites, wait, duration)
	request.allowed = request.allowed and not request.route.is_empty() \
		and Recon.fits(state.minute, state.scenario.contract.deadline_min)
	return request


## Po utracie odpowiedzi odczytaj dziennik bez powtarzania operacji.
func confirm(request: Dictionary) -> Error:
	var reset: bool = request.get("kind") == "reset"
	if not reset and not request.get("seq") is int:
		return ERR_INVALID_PARAMETER
	var seq: int = slots.store.data.ledger.seq + 1 if reset else request.seq
	var expected := {"practice": slots.store.data.state.scenario.contract.id} if reset else request
	var result := restart() if reset else apply(request)
	if result != ERR_BUSY:
		return result
	var fresh := new()
	if fresh.open(_source) != OK or fresh.slots.store.id != slots.store.id:
		return ERR_BUSY
	var store := fresh.slots.store
	if not store.data.ledger.ops.has(str(seq)) or store.commit(seq, expected, {}, {}) != OK:
		return ERR_BUSY
	if journey.owner != null:
		fresh.journey.attach(journey.owner)
	slots = fresh.slots
	journey = fresh.journey
	if reset:
		restarted.emit()
	return OK


func apply(request: Dictionary) -> Error:
	var store := slots.store
	if request.get("profile") != store.id or not request.get("seq") is int:
		return ERR_INVALID_PARAMETER
	if request.seq <= store.data.ledger.seq:
		return store.commit(request.seq, request, {}, {})
	var check: Dictionary
	var cancel: bool = request.get("kind") == "storm" and is_same(request.get("cancel"),true)
	## storm_offer ponownie sprawdza właściciela także przy wycofaniu nieaktualnego szkicu.
	if not cancel and slots.store.data.state.has("storm") and not journey.can_edit():
		return ERR_UNAUTHORIZED
	match request.get("kind"):
		"storm":
			if not request.get("yard") is bool or not request.get("cancel") is bool:
				return ERR_INVALID_PARAMETER
			check = storm_offer(request.yard,request.cancel)
		"variant":
			check = variant()
		"buy":
			if not request.get("product") is String or not request.get("echo_id","") is String:
				return ERR_INVALID_PARAMETER
			check = offer(request.product,request.get("echo_id",""))
		"scout":
			if not request.get("sites") is Array or not request.get("wait") is int or not request.get("duration") is int:
				return ERR_INVALID_PARAMETER
			check = trip(request.sites, request.wait, request.duration)
		_:
			return ERR_INVALID_PARAMETER
	if check != request or not check.allowed:
		return ERR_INVALID_DATA
	if request.kind == "storm" and complete():
		return _start(request)
	var next := store.snapshot()
	var state: Dictionary = next.state
	var data: Dictionary = state.scenario
	var book: Dictionary = state.recon
	if request.kind == "storm":
		if request.cancel:
			state.erase("storm")
		else:
			state.storm = {"owner":journey.owner.id,"tier":request.tier}
			if request.yard:
				data.location.courtyard = 1
			else:
				data.location.erase("courtyard")
	elif request.kind == "variant":
		if request.enable:
			data.location.courtyard = 1
		else:
			data.location.erase("courtyard")
	elif request.kind == "buy":
		data.profile.heat = state.profile.heat
		data.profile.gold = state.profile.gold
		Recon.purchase(data, book, state.config, request.product, _wit(), _library_level())
		if request.product not in book.owned:
			return ERR_INVALID_DATA
		data.profile.gold -= request.price
	else:
		Recon.scout(data, book, state.config, request.route)
		if not state.draft.is_empty():
			state.draft.start_min = maxi(state.draft.start_min, data.world.minute)
	data.knowledge.rev += 1
	state.profile.gold = data.profile.gold
	state.fatigue = data.profile.fatigue
	state.minute = data.world.minute
	state.knowledge = Castle.project(data).snapshot()
	var receipt := {"gold": state.profile.gold, "minute": state.minute, "fatigue": state.fatigue,
		"revision": data.knowledge.rev}
	var result := store.commit(request.seq, request, next, receipt)
	return journey.load_scenario() if result == OK else result
