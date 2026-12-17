extends Node

const Slots = preload("offline/slots.gd")
const Journey = preload("offline/journey.gd")
var slots: Slots
var journey: Journey
var is_ready: bool:
	get:
		return journey != null


func initialize(confirm := false, slot := 0) -> Error:
	journey = null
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


func visit(plan: Dictionary, dry: bool) -> Error:
	if not is_ready:
		return ERR_UNCONFIGURED
	var result := journey.prepare(plan, dry)
	if result != OK:
		return result
	return journey.resume()
