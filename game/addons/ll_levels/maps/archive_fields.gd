@tool
extends HFlowContainer

signal restored
signal accepted

const Slots = preload("res://core/offline/slots.gd")
const Vault = preload("res://solver/board_vault.gd")
const Player = Slots.Store.Player
var slots := Slots.new(null)
var vault: Vault
var save := Button.new()
var read := Button.new()
var compare := Button.new()
var sign := Button.new()
var execute := Button.new()
var close := Button.new()
var message := Label.new()
var lang: Translation
var index := -1
var source: Vault.Session
var loading := false
var _tracked: WeakRef
var _base := {}


## Powiązanie dotyczy sesji, także po zmianie zaznaczenia i ręcznym odświeżeniu.
func track(session: Vault.Session) -> void:
	_tracked = weakref(session)
	_base = slots.store.token()


func _t(key: String) -> String:
	return lang.get_message("ED_MAP_"+key)


func setup(language: Translation) -> void:
	lang = language
	for pair: Array in [[save,"SAVE_TRIAL"],[read,"READ_TRIAL"],[compare,"COMPARE_TRIAL"],[sign,"SIGN_TRIAL"],
			[execute,"EXECUTE_SIGNED"],[close,"CLOSE_TRIAL"]]:
		pair[0].text = _t(pair[1])
		add_child(pair[0])
	add_child(message)
	save.pressed.connect(_write.bind(false))
	sign.pressed.connect(_write.bind(true))
	read.pressed.connect(_open)
	execute.pressed.connect(_execute)
	close.pressed.connect(_close)
	reset()


func reset() -> void:
	source = null
	index = -1
	loading = false
	message.text = ""
	execute.hide()
	close.hide()
	lock(false)


func lock(busy: bool) -> void:
	save.disabled = busy or source == null
	var late := source != null and not Vault.fits_calendar(source.snapshot().minute)
	sign.disabled = save.disabled or late or index < 0 or source.snapshot().generation >= Vault.Session.MAX_GENERATION
	sign.tooltip_text = _t("CALENDAR_END") if late else ""
	read.disabled = busy
	compare.disabled = busy or (vault != null and not vault.active.is_empty())
	execute.disabled = busy or vault == null or vault.active.is_empty() or not vault.execution.is_empty()
	close.disabled = busy


func select(session: Vault.Session, slot: int) -> void:
	source = session
	index = slot
	lock(false)


## Oddzielny slot autora. Pola formularza nie są danymi gracza.
func _write(accept: bool) -> void:
	if accept and sign.disabled:
		return
	if source == null or source.checkpoint("").is_empty() or slots.open(0) != OK:
		message.text = _t("SAVE_FAILED")
		return
	var store := slots.store
	if _tracked != null and _tracked.get_ref() == source and store.token() != _base:
		message.text = _t("STALE_TRIAL")
		return
	var next := store.snapshot()
	if Slots.Store.BoardRecord.active(next.state):
		message.text = _t("TRIAL_BUSY")
		return
	var sample := source.profile_snapshot()
	var s: Dictionary
	if sample.hero.has("awards"):
		# Sesja odczytana z profilu zachowuje postęp, księgę i resztę minut.
		s = next.state
		s.profile.gold = sample.profile.gold
	elif _tracked != null and _tracked.get_ref() == source:
		s = next.state
		_apply_comparison(s,sample)
	else:
		var profile := Slots.Profile.initial()
		profile.merge(sample.profile,true)
		s = {"profile":profile,"minute":sample.minute,"fatigue":sample.fatigue,"identity":"incomplete",
			"ranks":[0,0,0,0,0,0,0,0,0],"trained":true,"draft":{},"knowledge":{}}
		if not Player.create(s,"Runa",0,0):
			message.text = _t("SAVE_FAILED")
			return
		s.hero.kit = sample.hero.kit.duplicate()
		if sample.has("goods"):
			s.goods = sample.goods.duplicate(true)
		s.billing = {"entries":{},"minutes":0,"losses":sample.billing.losses,
			"accepted_random":sample.billing.get("accepted_random",0)}
	s.board = source.checkpoint(store.id)
	next.state = s
	var status := store.commit(next.ledger.seq+1,{"editor":s.board.generation,"base":next.base},next,{})
	if status == OK:
		track(source)
	if status == OK and accept:
		vault = Vault.new(store)
		status = vault.use_preview(source,index)
	if status != OK:
		message.text = _t("SAVE_FAILED")
	elif accept:
		accepted.emit()
	else:
		message.text = _t("TRIAL_SAVED")


## Formularz nie zawiera XP, PU ani osiągnięć. Zachowujemy je także po zmianie parametrów.
func _apply_comparison(s: Dictionary, sample: Dictionary) -> void:
	s.profile.gold = sample.profile.gold
	s.profile.heat = sample.profile.heat
	s.fatigue = sample.fatigue
	s.billing.losses = sample.billing.losses
	if s.hero.guild != sample.hero.guild:
		s.hero.guild = sample.hero.guild
		s.hero.highest = maxi(s.hero.highest,s.hero.guild)
		s.profile.reputation = sample.profile.reputation
	if s.profile.level != sample.profile.level:
		s.profile.level = sample.profile.level
		s.hero.offset = Player.threshold(s.profile.level)-s.profile.xp
	if s.hero.kit.get("lure",0) != sample.hero.kit.get("lure",0):
		s.hero.kit.lure = sample.hero.kit.get("lure",0)
	var hp: int = sample.get("goods",{}).get("tools",{}).get("1",{}).get("hp",0)
	if hp != s.get("goods",{}).get("tools",{}).get("1",{}).get("hp",0):
		s.hero.kit.picks = sample.hero.kit.picks
		if sample.has("goods"):
			s.goods = sample.goods.duplicate(true)
		else:
			s.erase("goods")


## Odczyt do porównania nie publikuje zmian profilu autora.
func saved_board() -> Dictionary:
	if compare.disabled:
		if vault != null and not vault.active.is_empty():
			message.text = _t("TRIAL_BUSY")
		return {}
	if slots.open(0) != OK:
		message.text = _t("SAVE_FAILED")
		return {}
	var b: Dictionary = slots.store.data.state.get("board",{})
	if b.is_empty():
		message.text = _t("NO_TRIAL")
	elif not Vault.fits_calendar(slots.store.data.state.minute) and not b.has("active"):
		message.text = _t("CALENDAR_END")
	elif b.has("active"):
		message.text = _t("TRIAL_BUSY")
	elif b.version != Vault.Session.versions() or b.catalog != Vault.Session.Board.Candidate.catalog_id():
		message.text = _t("SAVE_FAILED")
	else:
		return b.duplicate(true)
	return {}


func _open() -> void:
	execute.hide()
	close.hide()
	if slots.open(0) != OK:
		message.text = _t("SAVE_FAILED")
		return
	vault = Vault.new(slots.store)
	var status := vault.resume()
	if status != OK:
		message.text = _t("NO_TRIAL" if status == ERR_DOES_NOT_EXIST else "SAVE_FAILED")
	elif not vault.active.is_empty():
		accepted.emit()
	else:
		restored.emit()


func _execute() -> void:
	if not execute.is_visible_in_tree() or execute.disabled or vault == null or vault.store != slots.store:
		return
	var status := vault.execute_preview(vault.active.id)
	if status == OK:
		accepted.emit()
	else:
		message.text = _t("SIGNED_UNAVAILABLE" if status == ERR_UNAVAILABLE else "SIGNED_RELOAD")
		execute.disabled = true


func describe() -> String:
	var report := vault.execution
	if report.is_empty():
		return ""
	var run: Dictionary = report.run
	var rows := PackedStringArray()
	rows.append(_t("SIGNED_SUCCESS" if run.code == "SUCCESS" else "SIGNED_FAILURE"))
	if run.code != "SUCCESS":
		rows.append(_t(run.code))
	rows.append(_t("SIGNED_PLAN") % [_t(report.method.to_upper()),report.entry[0],report.entry[1],report.fatigue])
	rows.append(_t("SIGNED_TIME") % [report.start,report.finish,run.steps.back()[2]])
	for step: Array in run.steps:
		rows.append("%d–%d s  %s" % [step[1],step[2],_t("SIGNED_"+step[0])])
	if run.spent:
		rows.append(_t("SIGNED_LURE" if report.method == "distract" else
			("SIGNED_TRAINING" if report.training else "SIGNED_TOOL")))
	rows.append(_t("SIGNED_PENDING"))
	return "\n".join(rows)


func balance() -> String:
	var terminal := vault != null and vault.calendar_closed and vault.store == slots.store and source == null
	if slots.store == null or (not terminal and (_tracked == null or _tracked.get_ref() != source or slots.store.token() != _base)):
		return ""
	var book: Dictionary = slots.store.data.state.get("billing",{})
	var entry: Dictionary = book.get("entries",{}).get(book.get("last_theft",""),{})
	if entry.is_empty() or entry.get("spent") not in ["","lure","pick","training"]:
		return ""
	for field in ["start","finish","fatigue_before","fatigue_after","losses"]:
		if not entry.get(field) is int:
			return ""
	var rows := PackedStringArray()
	rows.append(_t("THEFT_PAID" if entry.reason == "done" else "THEFT_ESCAPED"))
	rows.append(_t("THEFT_BALANCE") % [entry.before[0],entry.after[0],entry.before[1],entry.after[1],
		entry.before[2],entry.after[2],entry.before[3],entry.after[3]])
	rows.append(_t("THEFT_CLOCK") % [entry.start,entry.finish,entry.fatigue_before,entry.fatigue_after,entry.losses])
	if not entry.spent.is_empty():
		rows.append(_t("SIGNED_TOOL" if entry.spent == "pick" else "SIGNED_"+entry.spent.to_upper()))
	return "\n".join(rows)+"\n\n"


func _close() -> void:
	if not close.is_visible_in_tree() or close.disabled:
		return
	if vault == null or vault.active.is_empty() or vault.close_preview(vault.active.id) != OK:
		message.text = _t("SAVE_FAILED")
		return
	restored.emit()
