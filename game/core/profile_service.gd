extends Node

const Run = preload("offline/recon_run.gd")
const Slots = preload("offline/slots.gd")
const Journey = preload("offline/journey.gd")
var recon: Run
var _uncertain_recon := false
var slots: Slots
var journey: Journey
var is_ready: bool:
	get:
		return journey != null


func initialize(confirm := false, slot := 0) -> Error:
	journey = null
	recon = null
	_uncertain_recon = false
	slots = Slots.new(SaveService)
	var result := slots.open(slot, confirm)
	if result != OK:
		return result
	var active := Journey.new(slots.store)
	result = active.load_scenario()
	if result == OK:
		result = active.resume()
	if result != OK:
		return result
	journey = active
	EventBus.profile_loaded.emit()
	return OK


func snapshot() -> Dictionary:
	return slots.store.data.state.profile.duplicate(true) if is_ready else {}


func draft() -> Dictionary:
	return slots.store.data.state.draft.duplicate(true) if is_ready else {}


func open_recon(confirm := false) -> Error:
	recon = Run.new()
	var status := recon.open(SaveService, confirm)
	if status == OK:
		_uncertain_recon = false
	return status


func active(practice: bool) -> Journey:
	return recon.journey if practice else journey


func visit(plan: Dictionary, dry: bool, practice := false) -> Error:
	if _uncertain_recon:
		return ERR_BUSY
	if recon != null and recon.journey != null and recon.slots.store.data.visits.phase in ["intent", "committed_hidden"]:
		return ERR_BUSY
	if not practice and not is_ready:
		return ERR_UNCONFIGURED
	var current := active(practice)
	var result := current.prepare(plan, dry)
	if result == OK:
		result = current.resume()
	## Po podmianie manifestu w pamięci może wciąż być szkic.
	if practice and result == ERR_BUSY:
		_uncertain_recon = true
	return result
