extends RefCounted

const Recon = preload("res://sim/recon/recon.gd")
const Castle = preload("res://sim/map/castle.gd")
const Importer = preload("res://sim/input/scenario_import.gd")
const Reader = preload("res://sim/input/scenario_json.gd")
const Save = preload("res://core/save_service.gd")
const Slots = preload("slots.gd")
const Journey = preload("journey.gd")
var journey: Journey
var slots: Slots


func open(source: Save, confirm := false) -> Error:
	slots = Slots.new(source, true)
	var result := slots.open(0, confirm)
	if result != OK:
		return result
	journey = Journey.new(slots.store)
	if not slots.store.data.state.has("recon"):
		return _start()
	result = journey.load_scenario()
	return journey.resume() if result == OK else result


func _start() -> Error:
	var importer := Importer.new()
	if not importer.import_file("res://data/castles/m1.json").is_empty():
		return ERR_INVALID_DATA
	var data := importer.snapshot()
	var config: Variant = Reader.new().read(FileAccess.get_file_as_string("res://data/castles/observations.json"))
	if not Recon.valid_config(config, data):
		return ERR_INVALID_DATA
	var next := slots.store.snapshot()
	var state: Dictionary = next.state
	state.scenario = data
	state.knowledge = importer.knowledge_view().snapshot()
	state.profile.gold = data.profile.gold
	state.minute = data.world.minute
	state.fatigue = data.profile.fatigue
	state.recon = Recon.initial(state.minute, data.contract.deadline_min)
	state.config = config
	state.draft = {}
	next.visits.phase = "draft"
	var result := slots.store.commit(next.ledger.seq + 1, {"practice": data.contract.id}, next, {})
	return journey.load_scenario() if result == OK else result


func complete() -> bool:
	var visits: Dictionary = slots.store.data.visits
	return visits.phase == "revealed" and not visits.dry


func restart() -> Error:
	if not complete():
		return ERR_BUSY
	return _start()


## Ten widok nie zawiera seeda, siatki wykonania ani nieodkrytych zdarzeń.
func panel() -> Dictionary:
	var state: Dictionary = slots.store.data.state
	var book: Dictionary = state.recon
	return {"start": maxi(state.minute, state.draft.get("start_min", state.minute)),
		"gold": state.profile.gold, "now": state.minute, "fatigue": state.fatigue,
		"deadline": state.scenario.contract.deadline_min, "rows": state.knowledge.rows.duplicate(),
		"notes": book.notes.duplicate(true), "trace": book.trace.duplicate(true),
		"wire": Recon.status(book, "wire", state.minute), "complete": complete(),
		"report": slots.store.data.visits.phase == "revealed"}


func _request(kind: String) -> Dictionary:
	return {"kind": kind, "profile": slots.store.id, "seq": slots.store.data.ledger.seq + 1,
		"allowed": slots.store.data.visits.phase == "draft"}


func offer(product: String) -> Dictionary:
	var state: Dictionary = slots.store.data.state
	var request := _request("buy")
	request.product = product
	request.price = Recon.quote(state.recon, product, state.config.level, state.profile.heat,
		state.ranks[0], state.minute)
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


func apply(request: Dictionary) -> Error:
	var store := slots.store
	if request.get("profile") != store.id or not request.get("seq") is int:
		return ERR_INVALID_PARAMETER
	if request.seq <= store.data.ledger.seq:
		return store.commit(request.seq, request, {}, {})
	var check: Dictionary
	match request.get("kind"):
		"buy":
			if not request.get("product") is String:
				return ERR_INVALID_PARAMETER
			check = offer(request.product)
		"scout":
			if not request.get("sites") is Array or not request.get("wait") is int or not request.get("duration") is int:
				return ERR_INVALID_PARAMETER
			check = trip(request.sites, request.wait, request.duration)
		_:
			return ERR_INVALID_PARAMETER
	if check != request or not check.allowed:
		return ERR_INVALID_DATA
	var next := store.snapshot()
	var state: Dictionary = next.state
	var data: Dictionary = state.scenario
	var book: Dictionary = state.recon
	if request.kind == "buy":
		data.profile.heat = state.profile.heat
		data.profile.gold = state.profile.gold
		Recon.purchase(data, book, state.config, request.product, state.ranks[0])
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
