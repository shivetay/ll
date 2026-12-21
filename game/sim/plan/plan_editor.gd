extends RefCounted

const View = preload("res://sim/recon/knowledge_view.gd")
const Backup = preload("backup.gd")
var backup := Backup.DEFAULT.duplicate(true)
const Patrol = preload("res://data/patrol_clock.gd")
const Bag = preload("loadout.gd")
const Actions = preload("actions.gd")
const Preview = preload("plan_preview.gd")

var entry: String
var start: int
var steps := []
var result: Dictionary
var selected := -1
var conflicts := {}
var _future: Array[Dictionary] = []
var _history: Array[Dictionary] = []
var _preview: Preview
var _view: View
var _packed: View
var bag_valid := false


func _init(view: View) -> void:
	_view = view
	_preview = Preview.new(view)
	entry = view.entries[0]
	start = view.rules.get("suggested",view.minute)
	_auto()
	_refresh()


func sync_knowledge() -> bool:
	if _preview.is_current(_view):
		return false
	_preview = Preview.new(_view)
	_refresh()
	return true


func _auto() -> void:
	backup.rules.clear()
	steps = []
	var position := entry
	var route := [["use", "desk"], ["take", "ledger"], ["exit", _view.exit_id]]
	match _view.rules.get("k4",""):
		"signature": route.remove_at(1)
		"copy":
			route.remove_at(0)
			if _view.rules.has("courtyard"):
				route = [["move","bell"],["A05","sleep"],["wait",30]] + route
	for action: Array in route:
		if action[0] in ["A05","wait"]:
			steps.append(action)
			continue
		var point: String = _view.objects.get(action[1], action[1])
		if point != position:
			steps.append(["move", point])
			position = point
		if action[0] == "move":
			continue
		if _view.rules.has("cards") and action[0] in ["take","exit"]:
			steps.append(["A13", "ledger"] if action[0] == "take" else ["A14", "gate"])
		else:
			steps.append(action)
	selected = -1


func _save() -> void:
	if _history.size() >= 64:
		_history.pop_front()
	_future.clear()
	_history.append(_snapshot())


func _snapshot() -> Dictionary:
	return {"entry": entry, "start": start, "steps": steps.duplicate(true),
		"selected": selected, "backup": backup.duplicate(true)}


## Zestaw jest lokalny dla szkicu. Nie zmieniaj migawki wiedzy ani przypiętego A.
func preview_bag(plan: Dictionary) -> void:
	var local := View.new()
	local.resume(_view.snapshot())
	bag_valid = Bag.equip(local, plan)
	if not bag_valid:
		if _packed != null:
			_refresh()
		return
	if _packed != null and _packed.rules == local.rules:
		return
	_refresh(local)


func _refresh(packed: View = null) -> void:
	_packed = packed
	var preview := Preview.new(packed) if packed != null else _preview
	result = preview.evaluate(entry, start, steps, backup)
	conflicts.clear()
	if _view.rules.has("observed"):
		var cell: Array = _view.points[entry]
		for i in result.trial.size():
			var q: Dictionary = result.trial[i]
			if q.get("retreat", false):
				break
			for tick in range(q.start_s + 1, q.end_s + 1):
				var point := patrol_at(tick)
				var previous := cell
				var occupied := [cell]
				if not q.cells.is_empty():
					var first := Actions.edge_at(q, tick - 1)
					var last := Actions.edge_at(q, tick)
					cell = q.cells[last]
					## Bieg może przeciąć kilka pól w jednym tiku.
					occupied = q.cells.slice(mini(first + 1, last), last + 1)
				if point == "" or conflicts.has(i):
					continue
				if _view.points[point] in occupied or _crossed(tick, previous, occupied, point):
					conflicts[i] = {"point": point, "tick": tick}


## Zmiana warty nie jest przejściem między pozycjami dwóch strażników.
func _crossed(tick: int, from: Array, path: Array, point: String) -> bool:
	var before := patrol_at(tick - 1)
	if before == "" or before == point or tick == _view.rules.get("handover", Patrol.boundary(start)):
		return false
	for cell: Array in path:
		if from == _view.points[point] and cell == _view.points[before]:
			return true
		from = cell
	return false


func patrol_at(tick: int) -> String:
	if not _view.rules.has("observed"):
		return ""
	if _view.rules.has("routes"):
		return Patrol.stop(_view.rules.routes[int(tick >= _view.rules.handover)], tick).point
	return Patrol.known(_view.points, start, tick)


## Stan dla obu talii po uwzględnieniu przewidywalnych odnóg planu B.
func context(count: int) -> Dictionary:
	var state := Actions.new(_packed if _packed != null else _view, entry, start)
	var control := Backup.new()
	for i in count:
		var q := state.quote(steps[i])
		var cause: String = q.error
		if cause == "":
			if q.action == "A14":
				return {"state": state, "blocked": true}
			cause = _preview.advance_card(state, q)
		if cause == "":
			continue
		var rule := control.first(backup, i, ["RESOURCE" if cause.begins_with("NEED_") else cause])
		if rule.is_empty() or rule.action == Backup.EXIT:
			return {"state": state, "blocked": true}
		q = state.quote(rule.action)
		if q.error != "":
			return {"state": state, "blocked": true}
		if _preview.advance_card(state, q) != "":
			return {"state": state, "blocked": true}
	return {"state": state, "blocked": false}


## Tylko przy dodawaniu kart w trybie automatycznym można dobrać rzeczy
## z magazynu. Dotychczasowe kroki rozliczaj z rzeczywistej torby.
func options(count: int, auto_pack: bool) -> Dictionary:
	var result_at_step := context(count)
	if auto_pack and _packed != null and not result_at_step.blocked:
		var kit: Dictionary = result_at_step.state.kit
		var initial: Dictionary = _packed.rules.packed
		for id: String in Bag.Items.STOCK:
			kit[id] += Bag.Items.STOCK[id] - initial[id]
		kit.gold += _packed.rules.gold - initial.gold
	return result_at_step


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
	_future.append(_snapshot())
	_restore(_history.pop_back())


func redo() -> void:
	if not _future.is_empty():
		_history.append(_snapshot())
		_restore(_future.pop_back())


func _restore(last: Dictionary) -> void:
	entry = last.entry
	start = last.start
	steps = last.steps
	selected = last.selected
	backup = last.backup
	_refresh()


func insert_step(step: Array) -> void:
	_save()
	selected += 1
	for rule: Dictionary in backup.rules:
		if rule.step >= selected:
			rule.step += 1
	steps.insert(selected, step.duplicate())
	_refresh()


func replace_step(step: Array) -> void:
	if selected < 0:
		return
	_save()
	steps[selected] = step.duplicate()
	backup.rules = backup.rules.filter(func(rule: Dictionary) -> bool:
		return rule.step != selected or rule.action != step)
	_refresh()


func remove_step() -> void:
	if selected < 0:
		return
	_save()
	steps.remove_at(selected)
	for i in range(backup.rules.size() - 1, -1, -1):
		var rule: Dictionary = backup.rules[i]
		if rule.step == selected:
			backup.rules.remove_at(i)
		elif rule.step > selected:
			rule.step -= 1
	selected -= 1
	_refresh()


func shift(delta: int) -> void:
	var target := selected + delta
	if selected < 0 or target < 0 or target >= steps.size():
		return
	_save()
	var step: Array = steps.pop_at(selected)
	steps.insert(target, step)
	for rule: Dictionary in backup.rules:
		if rule.step == selected:
			rule.step = target
		elif rule.step == target:
			rule.step = selected
	selected = target
	_refresh()


func auto_route() -> void:
	_save()
	_auto()
	_refresh()


func configure(config: Dictionary) -> void:
	if not Backup.valid(config, steps) or config == backup:
		return
	_save()
	backup = config.duplicate(true)
	_refresh()


func clear_steps() -> void:
	_save()
	backup.rules.clear()
	steps = []
	selected = -1
	_refresh()


## Nowy szkic nie dzieli kroków ani historii z zakończoną wizytą.
func edit_copy(plan: Dictionary) -> void:
	backup = plan.get("backup", Backup.DEFAULT).duplicate(true)
	entry = plan.entry
	start = plan.start_min
	steps = plan.steps.duplicate(true)
	selected = -1
	_history.clear()
	_future.clear()
	_refresh()
