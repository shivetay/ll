@tool
extends VBoxContainer

const Maps = preload("res://sim/maps/generator.gd")
const Canvas = preload("plan.gd")
const NAMES := ["tavern","merchant","workshop"]
var generator := Maps.new()
var family := OptionButton.new()
var route := OptionButton.new()
var rank := SpinBox.new()
var number := SpinBox.new()
var close := Button.new()
var plan := Canvas.new()
var status := Label.new()
var world := {}
var lang: Translation


func _t(key: String) -> String:
	return lang.get_message("ED_MAP_"+key)


func _ready() -> void:
	size_flags_vertical = SIZE_EXPAND_FILL
	var tools := HFlowContainer.new()
	add_child(tools)
	close.text = _t("CLOSE")
	tools.add_child(close)
	for id: String in NAMES:
		family.add_item(_t(id.to_upper()))
	tools.add_child(family)
	rank.prefix = "K"
	rank.min_value = 1
	rank.max_value = 10
	tools.add_child(rank)
	number.prefix = _t("SEED")
	number.max_value = 2147483647
	number.value = 41
	number.custom_minimum_size.x = 205
	tools.add_child(number)
	var next := Button.new()
	next.text = _t("NEXT")
	tools.add_child(next)
	for key in ["NONE","DIRECT","DETOUR"]:
		route.add_item(_t(key))
	tools.add_child(route)
	route.item_selected.connect(func(i: int) -> void:
		plan.route_index = i-1
		plan.queue_redraw())
	next.pressed.connect(func() -> void: number.value = (int(number.value)+1)%2147483648)
	family.item_selected.connect(func(_i: int) -> void: generate())
	for field in [rank,number]:
		field.value_changed.connect(func(_n: float) -> void: generate())
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(status)
	add_child(plan)
	plan.size_flags_vertical = SIZE_EXPAND_FILL
	var legend := Label.new()
	legend.text = _t("LEGEND")
	legend.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(legend)
	generate()


func generate() -> void:
	var id: String = NAMES[family.selected]
	rank.max_value = Maps.FAMILIES[id].limit
	world = generator.build(id,int(rank.value),int(number.value))
	plan.world = world
	plan.queue_redraw()
	if world.is_empty():
		status.text = _t("ERROR")
		return
	status.text = _t("INFO") % [_t(id.to_upper()+"_GOAL"),world.rooms.size(),world.edges,
		world.entries.size(),world.signature.left(16)]
