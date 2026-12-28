@tool
extends VBoxContainer

signal changed
signal picked(index: int)

const Session = preload("res://solver/board_session.gd")
var archive := preload("archive_fields.gd").new()
var refresh := preload("refresh_fields.gd").new()
var generation := SpinBox.new()
var heat := SpinBox.new()
var losses := SpinBox.new()
var wallet := SpinBox.new()
var accepted := SpinBox.new()
var office := CheckBox.new()
var search := Button.new()
var cards := HFlowContainer.new()
var result := {}
var lang: Translation


func _t(key: String) -> String:
	return lang.get_message("ED_MAP_"+key)


func setup(language: Translation) -> void:
	lang = language
	var inputs := HFlowContainer.new()
	add_child(inputs)
	for pair: Array in [[generation,"GENERATION",Session.MAX_GENERATION],[heat,"BOARD_HEAT",100],[losses,"LOSSES",999],
			[wallet,"WALLET",2147483647],[accepted,"ACCEPTED",999]]:
		var field: SpinBox = pair[0]
		field.max_value = pair[2]
		field.custom_minimum_size.x = 160 if field in [generation,wallet] else 95
		if field == generation:
			## Przy dużych numerach krok Range traci cyfry. Zaokrąglaj samą wartość.
			field.step = 0
			field.rounded = true
			field.custom_arrow_step = 1
			field.get_line_edit().expand_to_text_length = true
		var group := HBoxContainer.new()
		var label := Label.new()
		label.text = _t(pair[1])
		group.add_child(label)
		group.add_child(field)
		inputs.add_child(group)
		field.value_changed.connect(func(_value: float) -> void: changed.emit())
	office.text = _t("OFFICE_II")
	office.toggled.connect(func(_pressed: bool) -> void: changed.emit())
	inputs.add_child(office)
	search.text = _t("RUN_BOARD")
	inputs.add_child(search)
	add_child(cards)
	refresh.setup(lang)
	add_child(refresh)
	archive.setup(lang)
	add_child(archive)


func begin(seed_value: int, state: Dictionary, left: int) -> Session:
	state.profile.heat = int(heat.value)
	state.profile.gold = int(wallet.value)
	state.billing = {"losses":int(losses.value),"accepted_random":int(accepted.value)}
	search.disabled = true
	return Session.new({"profile_seed":seed_value,"generation":int(generation.value),
		"office_ii":office.button_pressed,"deadline_min":state.minute+left},state)


func clear() -> void:
	archive.reset()
	search.text = _t("RUN_BOARD")
	refresh.hide()
	refresh.session = null
	result = {}
	for button in cards.get_children():
		cards.remove_child(button)
		button.queue_free()


func display(outcome: Dictionary) -> void:
	clear()
	result = outcome
	if outcome.code == "BOARD_READY":
		search.text = _t("RESET_BOARD")
	var group := ButtonGroup.new()
	for item: Dictionary in result.cards:
		var button := Button.new()
		button.toggle_mode = true
		button.button_group = group
		button.text = "%d · %s K%d" % [item.slot+1,_t(item.family.to_upper()),item.k]
		if item.has("change"):
			button.text += " · "+_t(item.change)
		button.tooltip_text = _description(item)
		button.pressed.connect(picked.emit.bind(item.slot))
		cards.add_child(button)


func _description(item: Dictionary) -> String:
	var text := _t("ROLE_"+item.role.to_upper())+" · "+_t(item.family.to_upper()+"_GOAL")+"\n"
	if item.has("change"):
		text += _t(item.change)+" · "+_t("REPLACEMENTS") % item.request.get("replacement",0)+"\n"
	text += _t("BOARD_METHOD")+" · "+_t(item.method.to_upper())
	if item.alternative == "location":
		text += "\n"+_t("LOCATION_ONLY")
	elif item.alternative == "method":
		text += "\n"+_t("OTHER_METHOD")
	return text


func _terms(item: Dictionary) -> String:
	var p: Dictionary = item.price
	var player: Dictionary = item.selection.candidate.comparison.player
	var lines := PackedStringArray()
	lines.append(_t("THEFT") % [p.k,p.skulls])
	lines.append(_t("VISIT") % [player.scout_min,player.cost,p.minutes])
	lines.append(_t("REWARD") % p.reward)
	if p.low:
		lines.append(_t("LOW_GOLD" if p.cap_bonus else "LOW_ALL"))
	if p.cap_bonus:
		lines.append(_t("CAP_BONUS"))
	if p.modifier == "storm":
		lines.append(_t("STORM_PRICE"))
	lines.append(_t("PROTECTED" if p.protected else "UNPROTECTED"))
	lines.append(_t("CAUGHT") % [p.caught.fine,p.caught.loss,p.caught.heat])
	lines.append(_t("ABANDON") % p.abandoned.loss)
	var limited: Dictionary = p.limited
	if limited.loss != p.caught.loss or limited.heat != p.caught.heat or limited.abandon != p.abandoned.loss:
		lines.append(_t("CURRENT_LIMITS"))
		var loss := "−%d" % limited.loss if limited.loss else "0"
		var heat_change := "+%d" % limited.heat if limited.heat else "0"
		lines.append(_t("AFTER_CAPTURE") % [loss,heat_change])
		lines.append(_t("AFTER_ABANDON") % ("−%d" % limited.abandon if limited.abandon else "0"))
	return "\n".join(lines)+"\n"


func details(index: int) -> String:
	var item: Dictionary = result.cards[index]
	cards.get_child(index).set_pressed_no_signal(true)
	var text := _description(item)+"\n"+_terms(item)
	if item.guaranteed:
		text += _t("GUARANTEED")+"\n"
	if item.training_kit:
		text += _t("TRAINING_KIT")+"\n"
	if item.borys:
		text += _t("BORYS_"+item.hint.to_upper())+"\n"
	return text
