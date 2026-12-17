extends RefCounted

const View = preload("res://sim/recon/knowledge_view.gd")
const Preview = preload("plan_preview.gd")

var entry: String
var start: int
var steps := []
var result: Dictionary
var selected := -1
var _history: Array[Dictionary] = []
var _preview: Preview
var _view: View


func _init(view: View) -> void:
	_view = view
	_preview = Preview.new(view)
	entry = view.entries[0]
	start = view.minute
	_auto()
	_refresh()


func _auto() -> void:
	steps = []
	var position := entry
	for action: Array in [["use", "desk"], ["take", "ledger"], ["exit", _view.exit_id]]:
		var point: String = _view.objects.get(action[1], action[1])
		if point != position:
			steps.append(["move", point])
			position = point
		if _view.rules.has("cards") and action[0] != "use":
			steps.append(["A13", "ledger"] if action[0] == "take" else ["A14", "gate"])
		else:
			steps.append(action)
	selected = -1


func _save() -> void:
	if _history.size() >= 64:
		_history.pop_front()
	_history.append({"entry": entry, "start": start, "steps": steps.duplicate(true),
		"selected": selected})


func _refresh() -> void:
	result = _preview.evaluate(entry, start, steps)


func choose(new_entry: String, time: int) -> void:
	if new_entry not in _view.entries or (entry == new_entry and time == start):
		return
	_save()
	entry = new_entry
	start = time
	_refresh()


func undo() -> void:
	if _history.is_empty():
		return
	var last: Dictionary = _history.pop_back()
	entry = last.entry
	start = last.start
	steps = last.steps
	selected = last.selected
	_refresh()


func insert_step(step: Array) -> void:
	_save()
	selected += 1
	steps.insert(selected, step.duplicate())
	_refresh()


func replace_step(step: Array) -> void:
	if selected < 0:
		return
	_save()
	steps[selected] = step.duplicate()
	_refresh()


func remove_step() -> void:
	if selected < 0:
		return
	_save()
	steps.remove_at(selected)
	selected -= 1
	_refresh()


func shift(delta: int) -> void:
	var target := selected + delta
	if selected < 0 or target < 0 or target >= steps.size():
		return
	_save()
	var step: Array = steps.pop_at(selected)
	steps.insert(target, step)
	selected = target
	_refresh()


func auto_route() -> void:
	_save()
	_auto()
	_refresh()


func clear_steps() -> void:
	_save()
	steps = []
	selected = -1
	_refresh()


## Nowy szkic nie dzieli kroków ani historii z zakończoną wizytą.
func edit_copy(plan: Dictionary) -> void:
	entry = plan.entry
	start = plan.start_min
	steps = plan.steps.duplicate(true)
	selected = -1
	_history.clear()
	_refresh()
