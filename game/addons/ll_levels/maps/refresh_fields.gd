@tool
extends VBoxContainer

signal started
signal cancelled

const Session = preload("res://solver/board_session.gd")
var session: Session
var trust := SpinBox.new()
var keep := OptionButton.new()
var dawn := CheckBox.new()
var manual := Button.new()
var automatic := Button.new()
var cancel := Button.new()
var summary := Label.new()
var lang: Translation
var busy := false


func _t(key: String) -> String:
	return lang.get_message("ED_MAP_"+key)


func setup(language: Translation) -> void:
	lang = language
	var row := HFlowContainer.new()
	add_child(row)
	var group := HBoxContainer.new()
	var title := Label.new()
	title.text = _t("TRUST")
	group.add_child(title)
	group.add_child(trust)
	row.add_child(group)
	for field: Control in [keep,dawn,manual,automatic,cancel]:
		row.add_child(field)
	dawn.text = _t("NEXT_DAWN")
	automatic.text = _t("SIM_CLOSE")
	cancel.text = _t("CANCEL_REFRESH")
	manual.pressed.connect(_start.bind(false))
	automatic.pressed.connect(_start.bind(true))
	cancel.pressed.connect(cancelled.emit)
	trust.value_changed.connect(func(_value: float) -> void: update())
	dawn.toggled.connect(func(_value: bool) -> void: update())
	summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(summary)
	hide()


func published(job: Session) -> void:
	session = job
	keep.clear()
	keep.add_item(_t("NO_KEEP"))
	for item: Dictionary in session.result.cards:
		keep.add_item(_t("KEEP_CARD") % (item.slot+1))
		keep.set_item_disabled(item.slot+1,item.role == "storm")
	dawn.set_pressed_no_signal(false)
	show()
	update()


func _time(s: Dictionary) -> int:
	return Session.Clock.at(s.minute).day*Session.Clock.DAY if dawn.button_pressed else s.minute


func update(message := "") -> void:
	if session == null:
		return
	var s := session.snapshot()
	var terms := session.terms(int(trust.value),_time(s))
	trust.editable = not busy
	dawn.disabled = busy
	keep.disabled = busy or trust.value < 80
	if trust.value < 80:
		keep.select(0)
	cancel.visible = busy
	if terms.code != "OK":
		automatic.disabled = true
		manual.disabled = true
		manual.text = _t("REFRESH_UNAVAILABLE")
		summary.text = _t(terms.code)
		return
	automatic.disabled = busy
	manual.disabled = busy or terms.used >= Session.LIMIT or s.wallet < terms.cost
	manual.text = _t("MANUAL") % terms.cost
	var last: Dictionary = s.history.back()
	summary.text = _t("REFRESH_INFO") % [s.generation,s.wallet,terms.used,last.paid]
	if not message.is_empty():
		summary.text += " · "+message
	elif terms.used >= Session.LIMIT or s.wallet < terms.cost:
		summary.text += " · "+_t("REFRESH_LIMIT" if terms.used >= Session.LIMIT else "NO_FUNDS")


func _start(auto_close: bool) -> void:
	if session == null or busy:
		return
	var s := session.snapshot()
	var code: String
	if auto_close:
		code = session.closed(s.generation,_time(s),"preview/"+str(s.generation))
	else:
		code = session.manual(s.generation,_time(s),int(trust.value),keep.selected-1)
	if code != "SEARCHING":
		update(_t(code))
		return
	busy = true
	update(_t("REFRESHING"))
	started.emit()
