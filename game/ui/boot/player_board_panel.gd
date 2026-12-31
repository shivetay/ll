extends RefCounted

const Board = preload("res://core/offline/player_board.gd")
var planner := preload("offer_plan.gd").new()
var token := {}
var selected := 0
var keep := -1
var confirm := false
var failed := false
var decision := ""
var notice := ""


func begin() -> void:
	planner.reset()
	selected = 0
	keep = -1
	confirm = false
	decision = ""
	notice = ""
	failed = not Board.Store.BoardRecord.active(ProfileService.slots.store.data.state) and ProfileService.player_board() != OK
	token = ProfileService.slots.store.token()


## Zapis postępu ćwiczeń zmienia rewizję. Potwierdzenia nadal anulujemy,
## a otwarty plan można zachować tylko dla tej samej umowy i trasy.
func training_saved(previous: Dictionary, finished: bool) -> void:
	var store := ProfileService.slots.store
	var current: Dictionary = store.data.state
	if not planner.open or not Board.Store.BoardRecord.active(current) \
			or previous.get("board",{}).get("active",{}).get("id") != current.board.active.id \
			or previous.get("route") != current.get("route"):
		begin()
		return
	token = store.token()
	if finished and not planner.trial.is_empty():
		planner.refresh_trial(current)


func _action(h, source: Control, op: String, index := -1) -> void:
	if h.page != "PlayerBoard" or source != h.sheet or not h.is_visible_in_tree():
		return
	if token != ProfileService.slots.store.token():
		failed = true
	elif op in ["sign","drop","launch","commit","cancel_decision"]:
		_decide(h,op)
	elif op == "plan":
		planner.reset()
		planner.open = true
		if planner.overload(h.state) != "":
			planner.picker.mask = h.state.lot_mask
		notice = ""
	elif op == "report":
		h._go("VisitReport")
		return
	elif op == "card":
		selected = index
		confirm = false
	elif op == "keep":
		keep = -1 if keep == selected else selected
		confirm = false
	elif op == "cancel":
		confirm = false
	elif op == "refresh":
		confirm = true
	elif op == "pay" and confirm:
		confirm = false
		failed = ProfileService.player_board(token,keep) != OK
		token = ProfileService.slots.store.token()
		selected = maxi(0,keep)
		keep = -1
	h.draw_page()


func _decide(h, op: String) -> void:
	notice = ""
	if op != "commit":
		decision = "" if op == "cancel_decision" else op
		return
	var status := ERR_BUSY
	if decision == "sign":
		status = ProfileService.sign_offer(token,selected)
	elif decision == "launch":
		status = ProfileService.launch_offer(token,h.state.board.active.id)
		if status == OK:
			decision = ""
			token = ProfileService.slots.store.token()
			return
		if status == ERR_UNAVAILABLE:
			notice = tr("PB_NO_PLAN")
			return
	elif decision == "drop":
		status = ProfileService.abandon_offer(token,h.state.board.active.id)
	if status == OK:
		begin()
		if failed and not Board.Store.BoardRecord.fits_calendar(ProfileService.slots.store.data.state.minute):
			h._back()
			return
	elif status == ERR_UNAVAILABLE and decision == "sign":
		notice = tr("PB_UNAVAILABLE")
	else:
		notice = tr("PB_RETRY")


func draw(h) -> void:
	h.panel(Rect2(18,16,1244,688),Color("0d161bf5"))
	if planner.open and not failed and token == ProfileService.slots.store.token() and not h.running \
			and Board.Store.Player.City.allowed(h.state) and Board.Store.BoardRecord.active(h.state):
		planner.draw(h)
		return
	h.button("Back",Rect2(42,578,220,102),tr("HERO_BACK"),h._back)
	if decision == "" and not h.theft.latest(h.state).is_empty() and not Board.Store.BoardRecord.active(h.state):
		h.button("LastVisit",Rect2(346,20,292,86),tr("PB_LAST"),_action.bind(h,h.sheet,"report"),h.TEAL,22)
	if failed or token != ProfileService.slots.store.token() or h.running or not Board.Store.Player.City.allowed(h.state):
		if not h.running and not Board.Store.BoardRecord.active(h.state):
			h.button("Offers",Rect2(276,578,310,102),tr("PB_FIXED"),h._go.bind("Offers"),h.INK,23)
		h.label(Rect2(140,184,1000,200),tr("PB_ERROR"))
		return
	if Board.Store.BoardRecord.active(h.state) or decision != "":
		_contract(h)
		return
	h.button("Offers",Rect2(276,578,310,102),tr("PB_FIXED"),h._go.bind("Offers"),h.INK,23)
	var cards: Array = h.state.board.cards
	var terms := Board.terms(h.state)
	h.label(Rect2(38,30,304,70),tr("PB_TITLE"),30,h.GOLD,true)
	h.label(Rect2(658,38,580,52),tr("PB_WALLET") % [h.state.profile.gold,terms.used],24)
	for i in cards.size():
		var card: Dictionary = cards[i]
		var title := tr("PB_"+card.family.to_upper())+"  ·  K%d" % card.k
		var text := title+"\n"+_role(card)
		if keep == i or card.storm > 0:
			text += "\n"+tr("PB_SAVED")
		h.button("Card%d" % i,Rect2(42+308*(i%2),118+148*(i/2),294,132),
			text,_action.bind(h,h.sheet,"card",i),h.TEAL if i == selected else h.INK,22)
	_detail(h,cards[selected],terms.keep)
	# Ponowne dotknięcie miejsca odświeżenia może jedynie anulować zakup.
	var refresh_box := Rect2(924,578,312,102)
	if confirm:
		h.button("Cancel",refresh_box,tr("PB_CANCEL"),_action.bind(h,h.sheet,"cancel"))
		h.button("Pay",Rect2(602,578,308,102),tr("PB_PAY") % terms.fee,_action.bind(h,h.sheet,"pay"),h.RED,22)
	else:
		h.button("Sign",Rect2(602,578,308,102),tr("PB_SIGN"),_action.bind(h,h.sheet,"sign"),h.TEAL)
		var caption := tr("PB_REFRESH") % terms.fee
		if not terms.available:
			caption = tr("PB_LIMIT" if terms.used >= 3 else "PB_POOR")
		h.button("Refresh",refresh_box,caption,_action.bind(h,h.sheet,"refresh"),h.RED,21).disabled = not terms.available


func _role(card: Dictionary) -> String:
	if card.item.has("lot"):
		return tr("PB_LOT_TITLE")
	return tr("PB_REC_TITLE" if card.item.has("owner") else "PB_"+card.role.to_upper())


func _detail(h, card: Dictionary, can_keep: bool) -> void:
	var p: Dictionary = card.price
	h.panel(Rect2(658,110,580,440),Color("19242a"))
	h.label(Rect2(670,112,556,44),h.theft.item_label(card.item),29,h.GOLD,true).name = "Item"
	h.label(Rect2(668,156,560,36),h.theft.stage_label(card.method,card.item),18 if card.item.has("owner") else 20,h.TEAL.lightened(0.55)).name = "Stages"
	h.label(Rect2(670,192,556,36),tr("PB_RISK") % [tr("PB_"+card.method.to_upper()),p.skulls,p.minutes/60],21)
	h.label(Rect2(670,228,556,34),tr("PB_PREP")+"   ·   "+tr("PB_PROGRESS") % 0,19,h.MUTED)
	h.label(Rect2(670,262,556,38),tr("PB_REWARD") % p.reward,23,h.GOLD)
	h.label(Rect2(670,300,556,36),tr("PB_PROTECTED" if p.protected else "PB_NORMAL"),20)
	h.label(Rect2(670,336,556,44),tr("PB_FINE") % [p.caught.fine,p.limited.loss,p.limited.heat],19)
	var loss: int = p.limited.abandon
	if Board.Store.BoardRecord.active(h.state):
		loss = mini(h.state.profile.reputation,p.abandoned.loss)
	h.label(Rect2(670,380,556,38),tr("PB_QUIT") % loss,19)
	var recovery: bool = card.item.has("owner")
	if card.item.has("lot"):
		var lot := Board.Offers.Item.Lots.total(card.k,h.state.get("lot_mask",card.item.lot.mask))
		var summary := tr("PB_LOT_LINE") % [lot.value,lot.mass]
		h.label(Rect2(668,418,560,34),summary,19,h.GOLD).name = "LotInfo"
	if recovery:
		h.label(Rect2(668,418,560,34),tr("PB_REC_OWNER") % card.item.owner,19,h.GOLD).name = "Owner"
	if can_keep and card.storm == 0:
		h.button("Keep",Rect2(696,452 if recovery or card.item.has("lot") else 438,504,88 if recovery or card.item.has("lot") else 96),tr("PB_UNKEEP" if keep == selected else "PB_KEEP"),
			_action.bind(h,h.sheet,"keep"),h.TEAL,23)
	elif card.item.has("lot"):
		var lot := Board.Offers.Item.Lots.total(card.k,h.state.get("lot_mask",card.item.lot.mask))
		h.label(Rect2(674,454,548,80),tr("PB_LOT_PLAN") % h.theft.lot_names(lot),20,h.MUTED)
	elif recovery:
		h.label(Rect2(684,454,528,80),tr("PB_REC_HINT"),20,h.MUTED)
	else:
		h.label(Rect2(684,438,528,96),tr("PB_AUTO" if card.storm and decision == "" and not Board.Store.BoardRecord.active(h.state) else "PB_NOTICE"),21,h.MUTED)


func _contract(h) -> void:
	var active: Dictionary = h.state.board.get("active",{})
	var signing := active.is_empty()
	var card: Dictionary = h.state.board.cards[selected] if signing else active.offer
	var due: int = h.state.minute+card.price.minutes if signing else active.deadline
	var title := "PB_SIGN_TITLE" if signing else ("PB_DROP_TITLE" if decision == "drop" else "PB_ACTIVE")
	if decision == "launch":
		title = "PB_LAUNCH"
	h.label(Rect2(36,30,1208,72),tr(title),36,h.GOLD,true)
	h.label(Rect2(46,125,590,70),tr("PB_"+card.family.to_upper())+"  ·  K%d" % card.k,32,h.GOLD,true)
	h.label(Rect2(46,197,590,60),tr("PB_DUE") % h.city._time(due),23)
	var role := _role(card)
	if not signing and decision != "drop":
		role = planner.description(h.state)
	h.label(Rect2(46,264,590,68),role,23,h.GOLD)
	var hint := "PB_BEFORE" if signing else ("PB_DROP_HINT" if decision == "drop" else "PB_WAIT")
	var text := tr(hint)
	var late := false
	if not signing and decision != "drop":
		late = h.state.minute > ProfileService.Deal.Visit.last_start(active)
		text = tr("PB_LATE") if late else tr("PB_WAIT") % h.city._time(ProfileService.Deal.Visit.last_start(active))
	var warning := planner.overload(h.state) if not late and not signing and decision != "drop" else ""
	if warning != "":
		h.label(Rect2(52,335,576,188),warning,23,h.GOLD).name = "Overload"
	else:
		h.label(Rect2(52,335,576,188),notice if notice != "" else text,23,h.MUTED)
	_detail(h,card,false)
	var mid := Rect2(602,578,308,102)
	var right := Rect2(924,578,312,102)
	if decision == "":
		h.button("Plan",Rect2(276,578,310,102),tr("PB_LOT_CHANGE" if warning != "" else "PB_PLAN"),_action.bind(h,h.sheet,"plan"),h.INK,23).disabled = late
		h.button("Launch",mid,tr("PB_LAUNCH"),_action.bind(h,h.sheet,"launch"),h.TEAL,23).disabled = late or warning != ""
		h.button("Drop",right,tr("PB_DROP"),_action.bind(h,h.sheet,"drop"),h.RED,23)
		return
	if decision == "launch":
		h.button("Cancel",mid,tr("PB_CANCEL"),_action.bind(h,h.sheet,"cancel_decision"))
		h.button("Confirm",right,tr("PB_GO"),_action.bind(h,h.sheet,"commit"),h.TEAL,22).disabled = notice != "" or warning != ""
		return
	h.button("Cancel",mid if signing else right,tr("PB_CANCEL"),_action.bind(h,h.sheet,"cancel_decision"))
	h.button("Confirm",right if signing else mid,tr("PB_YES_SIGN" if signing else "PB_YES_DROP"),
		_action.bind(h,h.sheet,"commit"),h.TEAL if signing else h.RED,22).disabled = notice != ""
