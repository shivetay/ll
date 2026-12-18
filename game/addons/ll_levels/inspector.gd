@tool
extends RefCounted

const TABS := ["ZONES","POINTS","OBJECTS","FACTS","PATROL","WINDOWS","SOURCES"]
var host: VBoxContainer
var fields := {}


func _text(key: String, value: String) -> void:
	host.label(host.right, host.title(key))
	var line := LineEdit.new()
	line.text = value
	line.max_length = 64
	host.right.add_child(line)
	fields[key] = line


func _number(key: String, value: int, maximum := 99999, step := 1) -> void:
	host.label(host.right, host.title(key))
	var number := SpinBox.new()
	number.max_value = maximum
	number.step = step
	number.value = value
	host.right.add_child(number)
	fields[key] = number


func _choice(key: String, values: Array, current: String) -> void:
	host.label(host.right, host.title(key))
	var menu := OptionButton.new()
	for option: String in values:
		menu.add_item(option)
	menu.select(values.find(current))
	host.right.add_child(menu)
	fields[key] = menu


func _get_value(key: String) -> Variant:
	var field: Control = fields[key]
	if field is OptionButton:
		return field.get_item_text(field.selected) if field.selected >= 0 else ""
	if field is SpinBox:
		field.apply()
		return int(field.value)
	return field.text.strip_edges()


func _button(key: String, action: Callable) -> void:
	host.button(host.right, key, action)


func _records(data: Dictionary, s: Dictionary) -> Array:
	match s.tab:
		0: return data.design.zones
		1: return data.location.points.keys()
		2: return data.location.objects
		3: return data.knowledge.facts
		4: return data.design.routes[s.guard]
		5: return ["M1"]
		_: return data.design.sites


func draw() -> void:
	fields.clear()
	var data: Dictionary = host.doc.data
	var s: Dictionary = host.doc.selection
	var loc: Dictionary = data.location
	var records := _records(data, s)
	var points: Array = loc.points.keys()
	host.label(host.right, "%s    ·    [%d, %d]" % [host.title(TABS[s.tab]), s.cell[0], s.cell[1]]).modulate = Color("ffc47a")
	if s.tab == 4:
		_button("SWITCH", _switch)
		host.label(host.right, str(loc.guards[s.guard].id))
	for item: Variant in records:
		if item is String:
			host.listing.add_item(item)
		elif s.tab == 4:
			host.listing.add_item("%s   %d s   %s" % [item.point, item.duration_s, item.face])
		else:
			host.listing.add_item(item.id)
	s.row = clampi(s.row, 0, maxi(0, records.size() - 1))
	if not records.is_empty():
		host.listing.select(s.row)
		var value: Variant = records[s.row]
		match s.tab:
			0:
				_text("ID", value.id)
				host.label(host.right, "%s   %d" % [host.title("CELLS"), value.cells.size()])
			1:
				host.label(host.right, "%s   %s" % [value, str(loc.points[value])])
				_button("MOVE", _place)
				if value in ["west", "south"]:
					_button("DISABLE" if value in loc.entries else "ENABLE", _entry)
				if value == "east":
					host.label(host.right, host.title("EXIT"))
				return
			2:
				_text("ID", value.id)
				_choice("POINT", points, value.point)
				_choice("KIND", host.Level.Schema.VALUES.kind, value.kind)
				_button("PLACE", _at_cell)
			3:
				_text("ID", value.id)
				var targets := points.duplicate()
				for obj: Dictionary in loc.objects:
					targets.append(obj.id)
				_choice("TARGET", targets, value.target)
				_choice("SOURCE", ["client","rumour"], value.source)
				_number("CONFIDENCE", value.confidence, 1000)
				_number("UNTIL", value.expires_min)
			4:
				_choice("POINT", points, value.point)
				_choice("FACE", ["N","E","S","W"], value.face)
				_number("DURATION", value.duration_s, 1800, 10)
				_button("PLACE", _at_cell)
			5:
				_number("START_MIN", data.plan.start_min)
				_number("DEADLINE", data.contract.deadline_min)
				_number("HANDOVER", loc.guards[0].shift[1], 1800, 10)
				var event: Dictionary = data.design.event
				_choice("SITE", host.Level.Design.SITES, event.site)
				_number("FROM", event.start)
				_number("TO", event.end)
				_number("PERIOD", event.period)
			6:
				_number("COST", value.cost)
				_number("MINUTES", value.minutes, 180, 15)
		_button("APPLY", _apply)
	if s.tab in [0,2,3,4]:
		if s.tab != 2 or not _missing_object(records).is_empty():
			_button("ADD", _add)
		if not records.is_empty() and (s.tab != 4 or records.size() > 1):
			_button("REMOVE", _remove)


func _at_cell() -> void:
	var loc: Dictionary = host.doc.data.location
	for id: String in loc.points:
		if loc.points[id] == host.doc.selection.cell:
			var menu: OptionButton = fields.POINT
			menu.select(loc.points.keys().find(id))
			return
	host.status.text = host.title("NO_POINT")


func _place() -> void:
	var next: Dictionary = host.doc.data.duplicate(true)
	var s: Dictionary = host.doc.selection
	next.location.points[_records(next, s)[s.row]] = s.cell.duplicate()
	host.change(next)


func _entry() -> void:
	var next: Dictionary = host.doc.data.duplicate(true)
	var s: Dictionary = host.doc.selection
	var id: String = _records(next, s)[s.row]
	var entries: Array = next.location.entries
	if id in entries:
		entries.erase(id)
	else:
		entries.append(id)
	if not entries.is_empty() and next.plan.entry not in entries:
		next.plan.entry = entries.front()
	host.change(next)


func _switch() -> void:
	host.doc.selection.guard = 1 - host.doc.selection.guard
	host.doc.selection.row = 0
	host.refresh()


func _apply() -> void:
	var next: Dictionary = host.doc.data.duplicate(true)
	var s: Dictionary = host.doc.selection
	var item: Variant = _records(next, s)[s.row]
	if fields.has("ID"):
		var id: String = _get_value("ID")
		if RegEx.create_from_string("^[a-zA-Z0-9._-]{1,64}$").search(id) == null:
			host.status.text = host.title("BAD_ID")
			return
		item.id = id
	match s.tab:
		2:
			item.point = _get_value("POINT")
			if item.id in ["desk", "ledger"]:
				next.plan.steps[0 if item.id == "desk" else 2] = ["move", item.point]
			item.kind = _get_value("KIND")
		3:
			item.target = _get_value("TARGET")
			item.source = _get_value("SOURCE")
			item.confidence = _get_value("CONFIDENCE")
			item.expires_min = _get_value("UNTIL")
		4:
			item.point = _get_value("POINT")
			item.face = _get_value("FACE")
			item.duration_s = _get_value("DURATION")
			next.location.guards[s.guard].point = next.design.routes[s.guard][0].point
		5:
			next.plan.start_min = _get_value("START_MIN")
			next.contract.deadline_min = _get_value("DEADLINE")
			next.location.guards[0].shift[1] = _get_value("HANDOVER")
			next.location.guards[1].shift[0] = _get_value("HANDOVER")
			var event: Dictionary = next.design.event
			event.site = _get_value("SITE")
			event.start = _get_value("FROM")
			event.end = _get_value("TO")
			event.period = _get_value("PERIOD")
		6:
			item.cost = _get_value("COST")
			item.minutes = _get_value("MINUTES")
	host.change(next)


func _missing_object(records: Array) -> Dictionary:
	for obj: Dictionary in host.Level.template().location.objects:
		if not records.any(func(record: Dictionary) -> bool: return record.id == obj.id):
			return obj
	return {}


func _add() -> void:
	var next: Dictionary = host.doc.data.duplicate(true)
	var s: Dictionary = host.doc.selection.duplicate(true)
	var records := _records(next, s)
	var id := "m1_%d" % (records.size() + 1)
	match s.tab:
		0: records.append({"id": id, "cells": []})
		2: records.append(_missing_object(records))
		3: records.append({"id": id, "target": "ledger", "source": "client",
			"confidence": 1000, "expires_min": next.contract.deadline_min})
		4:
			s.row += 1
			records.insert(s.row, records[s.row - 1].duplicate())
	if s.tab != 4:
		s.row = records.size() - 1
	host.change(next, s)


func _remove() -> void:
	var next: Dictionary = host.doc.data.duplicate(true)
	var s: Dictionary = host.doc.selection
	var records := _records(next, s)
	if s.tab == 2:
		var id: String = records[s.row].id
		if id in ["desk", next.contract.goal] or next.knowledge.facts.any(func(f: Dictionary) -> bool: return f.target == id):
			host.status.text = host.title("USED") + "   " + id
			return
	records.remove_at(s.row)
	if s.tab == 4:
		next.location.guards[s.guard].point = records[0].point
	host.change(next)
