@tool
extends HFlowContainer

signal changed
const Candidate = preload("res://solver/map_candidate.gd")
var generation := SpinBox.new()
var slot := SpinBox.new()
var scout := CheckBox.new()
var search := Button.new()


func setup(lang: Translation) -> void:
	generation.max_value = 2147483647
	generation.custom_minimum_size.x = 160
	slot.min_value = 1
	slot.max_value = 6
	for field: SpinBox in [generation,slot]:
		var label := Label.new()
		label.text = lang.get_message("ED_MAP_GENERATION" if field == generation else "ED_MAP_SLOT")
		var group := HBoxContainer.new()
		group.add_child(label)
		group.add_child(field)
		add_child(group)
		field.value_changed.connect(func(_value: float) -> void: changed.emit())
	scout.text = lang.get_message("ED_MAP_NEW_SCOUT")
	scout.button_pressed = true
	scout.toggled.connect(func(_on: bool) -> void: changed.emit())
	add_child(scout)
	search.text = lang.get_message("ED_MAP_RUN_SLOT")
	add_child(search)


func run(family: String, k: int, profile_seed: int, state: Dictionary, deadline: int) -> Dictionary:
	var request := {"family":family,"k":k,"profile_seed":profile_seed,"generation":int(generation.value),
		"slot":int(slot.value)-1,"deadline_min":deadline,"allow_scout":scout.button_pressed}
	return Candidate.select(request,state)


func report(result: Dictionary, lang: Translation) -> String:
	var text := String(lang.get_message("ED_MAP_"+result.code))+"\n"
	for row: Dictionary in result.attempts:
		var reason := String(lang.get_message("ED_MAP_"+row.code))
		if reason.is_empty():
			reason = row.code
		text += "%d/%d · %d · %s\n" % [row.attempt+1,Candidate.LIMIT,row.seed,reason]
	return text
