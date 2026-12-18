extends Node

const Run = preload("offline/recon_run.gd")
const Slots = preload("offline/slots.gd")
const Journey = preload("offline/journey.gd")
var recon: Run
var slots: Slots
var journey: Journey
var is_ready: bool:
	get:
		return journey != null


func initialize(confirm := false, slot := 0) -> Error:
	journey = null
	recon = null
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
	return recon.open(SaveService, confirm)


func active(practice: bool) -> Journey:
	return recon.journey if practice else journey


func visit(plan: Dictionary, dry: bool, practice := false) -> Error:
	if recon != null and recon.journey != null and recon.journey.counting():
		return ERR_BUSY
	if not practice and not is_ready:
		return ERR_UNCONFIGURED
	var current := active(practice)
	var result := current.prepare(plan, dry)
	if result != OK:
		return result
	return current.resume()
