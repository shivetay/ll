extends RefCounted

const Board = preload("res://core/offline/player_board.gd")
var token := {}
var selected := 0
var keep := -1
var confirm := false
var failed := false


func begin() -> void:
	selected = 0
	keep = -1
	confirm = false
	failed = ProfileService.player_board() != OK
	token = ProfileService.slots.store.token()


func _action(h, source: Control, op: String, index := -1) -> void:
	if h.page != "PlayerBoard" or source != h.sheet or not h.is_visible_in_tree():
		return
	if token != ProfileService.slots.store.token():
		failed = true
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


func draw(h) -> void:
	h.panel(Rect2(18,16,1244,688),Color("0d161bf5"))
	h.button("Back",Rect2(42,578,220,102),tr("HERO_BACK"),h._back)
	h.button("Offers",Rect2(276,578,310,102),tr("PB_FIXED"),h._go.bind("Offers"),h.INK,23)
	if failed or token != ProfileService.slots.store.token() or h.running or not Board.Store.Player.City.allowed(h.state):
		h.label(Rect2(140,184,1000,200),tr("PB_ERROR"))
		return
	var cards: Array = h.state.board.cards
	var terms := Board.terms(h.state)
	h.label(Rect2(42,34,600,64),tr("PB_TITLE"),36,h.GOLD,true)
	h.label(Rect2(658,38,580,52),tr("PB_WALLET") % [h.state.profile.gold,terms.used],24)
	for i in cards.size():
		var card: Dictionary = cards[i]
		var title := tr("PB_"+card.family.to_upper())+"  ·  K%d" % card.k
		var text := title+"\n"+tr("PB_"+card.role.to_upper())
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
		var caption := tr("PB_REFRESH") % terms.fee
		if not terms.available:
			caption = tr("PB_LIMIT" if terms.used >= 3 else "PB_POOR")
		h.button("Refresh",refresh_box,caption,_action.bind(h,h.sheet,"refresh"),h.RED,21).disabled = not terms.available


func _detail(h, card: Dictionary, can_keep: bool) -> void:
	var p: Dictionary = card.price
	h.panel(Rect2(658,110,580,440),Color("19242a"))
	h.label(Rect2(670,116,556,48),tr("PB_"+card.family.to_upper()+"_GOAL"),31,h.GOLD,true)
	h.label(Rect2(670,164,556,40),tr("PB_RISK") % [tr("PB_"+card.method.to_upper()),p.skulls,p.minutes/60],21)
	h.label(Rect2(670,204,556,38),tr("PB_PREP"),19,h.MUTED)
	h.label(Rect2(670,242,556,44),tr("PB_REWARD") % p.reward,23,h.GOLD)
	h.label(Rect2(670,290,556,42),tr("PB_PROTECTED" if p.protected else "PB_NORMAL"),20)
	h.label(Rect2(670,332,556,52),tr("PB_FINE") % [p.caught.fine,p.limited.loss,p.limited.heat],19)
	h.label(Rect2(670,388,556,44),tr("PB_QUIT") % p.limited.abandon,19)
	if can_keep and card.storm == 0:
		h.button("Keep",Rect2(696,438,504,96),tr("PB_UNKEEP" if keep == selected else "PB_KEEP"),
			_action.bind(h,h.sheet,"keep"),h.TEAL,23)
	else:
		h.label(Rect2(684,438,528,96),tr("PB_AUTO" if card.storm else "PB_NOTICE"),21,h.MUTED)
