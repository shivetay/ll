@tool
extends HFlowContainer

signal changed
const Profiles = preload("res://sim/maps/map_profiles.gd")
var lure := CheckBox.new()
var fields := {}
var guild := OptionButton.new()
var knowledge := OptionButton.new()


func setup(lang: Translation) -> void:
	for key: String in ["LEVEL","HP","TIRED","NOW","LEFT"]:
		var field := SpinBox.new()
		var group := VBoxContainer.new()
		var label := Label.new()
		label.text = lang.get_message("ED_MAP_"+key)
		group.add_child(label)
		group.add_child(field)
		add_child(group)
		field.max_value = {"LEVEL":30,"HP":100,"TIRED":100,"NOW":1439,"LEFT":7200}[key]
		field.min_value = 1 if key == "LEVEL" else 0
		field.value = {"LEVEL":2,"HP":0,"TIRED":0,"NOW":960,"LEFT":2880}[key]
		field.value_changed.connect(func(_value: float) -> void: changed.emit())
		fields[key] = field
	lure.text = lang.get_message("ED_MAP_LURE")
	add_child(lure)
	lure.toggled.connect(func(_on: bool) -> void: changed.emit())
	for item: String in lang.get_message("ED_MAP_GUILDS").split("|"):
		guild.add_item(item)
	for key in ["NEW_SCOUT","KNOWN_GATE","NO_SCOUT"]:
		knowledge.add_item(lang.get_message("ED_MAP_"+key))
	for menu: OptionButton in [guild,knowledge]:
		add_child(menu)
		menu.item_selected.connect(func(_index: int) -> void: changed.emit())


func state_for(day: int) -> Dictionary:
	var now: int = (day-1)*1440+int(fields.NOW.value)
	var hp := int(fields.HP.value)
	var state := {"minute":now,"fatigue":int(fields.TIRED.value),
		"profile":{"level":int(fields.LEVEL.value),"gold":0,"reputation":Profiles.Player.GUILD[guild.selected]},
		"hero":{"guild":guild.selected,"kit":{"picks":int(hp > 0)}}}
	if lure.visible and lure.button_pressed:
		state.hero.kit.lure = 1
	if hp > 0:
		state.goods = Profiles.Economy.stock(state)
		state.goods.tools["1"].hp = hp
		if hp >= 10:
			state.goods.selected = "1"
	return state


func compare(w: Dictionary) -> Dictionary:
	var state := state_for(w.day)
	var now: int = state.minute
	var proof := Profiles.World.gate_at(w,now) if knowledge.selected == 1 else {}
	return Profiles.compare(w,state,now+int(fields.LEFT.value),proof,knowledge.selected == 0)
