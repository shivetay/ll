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
	for pair: Array in [[save,"SAVE_TRIAL"],[read,"READ_TRIAL"],[compare,"COMPARE_TRIAL"],[sign,"SIGN_TRIAL"],[close,"CLOSE_TRIAL"]]:
		pair[0].text = _t(pair[1])
		add_child(pair[0])
	add_child(message)
	save.pressed.connect(_write.bind(false))
	sign.pressed.connect(_write.bind(true))
	read.pressed.connect(_open)
	close.pressed.connect(_close)
	reset()


func reset() -> void:
	source = null
	index = -1
	loading = false
	message.text = ""
	close.hide()
	lock(false)


func lock(busy: bool) -> void:
	save.disabled = busy or source == null
	sign.disabled = save.disabled or index < 0 or source.snapshot().generation >= Vault.Session.MAX_GENERATION
	read.disabled = busy
	compare.disabled = busy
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
	var profile := Slots.Profile.initial()
	profile.merge(sample.profile,true)
	var s := {"profile":profile,"minute":sample.minute,"fatigue":sample.fatigue,"identity":"incomplete",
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


## Odczyt do porównania nie publikuje zmian profilu autora.
func saved_board() -> Dictionary:
	if slots.open(0) != OK:
		message.text = _t("SAVE_FAILED")
		return {}
	var b: Dictionary = slots.store.data.state.get("board",{})
	if b.is_empty():
		message.text = _t("NO_TRIAL")
	elif b.has("active"):
		message.text = _t("TRIAL_BUSY")
	elif b.version != Vault.Session.versions() or b.catalog != Vault.Session.Board.Candidate.catalog_id():
		message.text = _t("SAVE_FAILED")
	else:
		return b.duplicate(true)
	return {}


func _open() -> void:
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


func _close() -> void:
	if vault == null or vault.active.is_empty() or vault.close_preview(vault.active.id) != OK:
		message.text = _t("SAVE_FAILED")
		return
	restored.emit()
