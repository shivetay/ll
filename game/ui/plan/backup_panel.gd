extends RefCounted

const Backup = preload("res://sim/plan/backup.gd")
const Actions = preload("res://sim/plan/actions.gd")

var opened := false
var _config := {}
var _slot := 0
var _step := 0
var _trigger := ""
var _actions := []
var _choice := 0
var _limit := 1


func open(p: CanvasLayer) -> void:
	opened = true
	_config = p.editor.backup.duplicate(true)
	_limit = p.board.view.rules.get("slots", 1)
	_step = maxi(0, p.editor.selected)
	var found := -1
	for i in _config.rules.size():
		if _config.rules[i].step == _step:
			found = i
			break
	_load(p, found if found >= 0 else _config.rules.size())


func _load(p: CanvasLayer, index: int) -> void:
	_slot = index
	var rule: Dictionary = _config.rules[index] if index < _config.rules.size() else {}
	_step = rule.get("step", maxi(0, p.editor.selected))
	var step: Array = p.editor.steps[_step]
	_trigger = rule.get("when", "TIMEOUT" if step[0] == "A01" else "CARD_FAILED")
	if rule.is_empty() and step[0] in ["move", "run", "A12"]:
		_trigger = "NO_ROUTE"
	_actions = [Backup.EXIT]
	var state: Actions = p.editor.options(_step, p.packing.choice.is_empty()).state
	for id: String in Actions.Catalog.ROWS.keys() + ["move", "run", "use", "wait"]:
		if not state.visible(id):
			continue
		for option: Variant in state.variants(id):
			var action := [id, state.start_min + 1 if option is String and option == "clock" else option]
			if action != step and state.quote(action).error == "":
				_actions.append(action)
	for tries in range(2, p.board.view.rules.get("tries", 1) + 1):
		_actions.append(["retry", tries])
	if not rule.is_empty() and not _actions.has(rule.action):
		_actions.append(rule.action)
	_choice = maxi(0, _actions.find(rule.get("action", ["A08", "force"] if step == ["A08", "pick"] else Backup.EXIT)))


func _save(p: CanvasLayer) -> void:
	var id := 1
	for item: Dictionary in _config.rules:
		id = maxi(id, item.id + 1)
	var rule := {"id": id, "step": _step, "when": _trigger, "action": _actions[_choice]}
	if _slot < _config.rules.size():
		rule.id = _config.rules[_slot].id
		_config.rules[_slot] = rule
	else:
		_config.rules.append(rule)
	p.editor.configure(_config)
	opened = false


func _remove(p: CanvasLayer) -> void:
	_config.rules.remove_at(_slot)
	p.editor.configure(_config)
	opened = false


func _stance(p: CanvasLayer) -> void:
	_config.stance = "bold" if _config.stance == "cautious" else "cautious"
	p.editor.configure(_config)


func _name(p: CanvasLayer, action: Array) -> String:
	if action == Backup.EXIT:
		return p._text("RETREAT")
	if action[0] == "retry":
		return p._text("B_RETRY") % action[1]
	var title: String = p._step_name(action)
	if action == ["A01", "shift"]:
		return p._text("B_SHIFT")
	if action[0] == "A02":
		title += " · " + (p._text("shift") % p.editor.context(0).state.handover if action[1] == "shift" else action[1])
	elif action[0] == "A01" and action[1] is String:
		title += " · " + p._text(action[1])
	return title


func draw(p: CanvasLayer) -> void:
	var shade := ColorRect.new()
	shade.size = p.board.size
	shade.color = p.Board.INK
	p.board.add_child(shade)
	var count: int = _config.rules.size()
	p._label(Rect2(54, 18, 780, 72), "%s   ·   %d / %d" % [p._text("B"), count, _limit], 34, p.GOLD)
	p._button("Stance", Rect2(860, 16, 370, 96), p._text(_config.stance), _stance.bind(p), p.GREEN)
	p._label(Rect2(40, 116, 1200, 52), p._text("B_" + _config.stance), 22)
	var n := count + int(count < _limit or _slot == count)
	p._button("Rule", Rect2(48, 186, 258, 96), p._text("B_RULE") % (_slot + 1),
		_load.bind(p, (_slot + 1) % n))
	p._label(Rect2(320, 186, 900, 96), p._text("STEP") % (_step + 1) + "   ·   " + p._step_name(p.editor.steps[_step]), 27)
	p._label(Rect2(50, 304, 255, 96), p._text("B_IF"), 24, p.GOLD)
	p._button("Trigger", Rect2(326, 304, 900, 96), p._text(_trigger), func() -> void:
		_trigger = Backup.TRIGGERS[(Backup.TRIGGERS.find(_trigger) + 1) % Backup.TRIGGERS.size()])
	p._label(Rect2(50, 422, 255, 96), p._text("B_THEN"), 24, p.GOLD)
	p._button("BPrev", Rect2(326, 422, 104, 96), "‹", func() -> void: _choice = posmod(_choice - 1, _actions.size()))
	p._button("BAction", Rect2(450, 422, 656, 96), _name(p, _actions[_choice]),
		func() -> void: _choice = (_choice + 1) % _actions.size(), p.GREEN, 25)
	p._button("BNext", Rect2(1122, 422, 104, 96), "›", func() -> void: _choice = (_choice + 1) % _actions.size())
	var full := _slot == count and count >= _limit
	var invalid: bool = _actions[_choice][0] == "retry" and _trigger != "CARD_FAILED"
	p._label(Rect2(30, 526, 1220, 54), p._text("B_INVALID" if full or invalid else "B_HINT"), 20, p.GOLD)
	p._button("BClose", Rect2(48, 596, 276, 100), p._text("BACK"), func() -> void: opened = false)
	if _slot < count:
		p._button("BDelete", Rect2(346, 596, 300, 100), p._text("DELETE"), _remove.bind(p), p.RED)
	if not full and not invalid:
		p._button("BSave", Rect2(668, 596, 558, 100), p._text("SAVE_CARD" if _slot < count else "ADD"), _save.bind(p), p.GREEN)
