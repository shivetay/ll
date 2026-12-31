extends RefCounted

const Visit = preload("res://core/offline/offer_run.gd")
const Lots = Visit.Item.Lots
var mask := -1
var failed := false


func reset() -> void:
	mask = -1
	failed = false


func edit(h, source: Control, op: String, index := -1) -> void:
	if h.sheet != source or h.page != "PlayerBoard" or not h.offers.planner.open or h.running \
			or not h.is_visible_in_tree() or h.offers.token != ProfileService.slots.store.token():
		return
	var a: Dictionary = h.state.board.active
	failed = false
	match op:
		"open": mask = h.state.get("lot_mask",a.offer.item.lot.mask)
		"toggle": mask ^= 1 << index
		"save","auto":
			if mask < 0 or (op == "save" and mask == 0):
				return
			var chosen := 0 if op == "auto" else mask
			if ProfileService.select_lot(h.offers.token,a.id,chosen) == OK:
				h.offers.token = ProfileService.slots.store.token()
				h.offers.planner.trial = {}
				h.offers.planner.notice = ""
				reset()
			else:
				failed = true
	h.draw_page()


func draw(h) -> void:
	var card: Dictionary = h.state.board.active.offer
	var available := Visit.free_mass(h.state,card.method)
	var lot := Lots.total(card.k,mask)
	h.label(Rect2(48,30,1184,68),tr("PB_LOT_PICK"),34,h.GOLD,true)
	for i in Lots.ROWS.size():
		var row: Array = Lots.ROWS[i]
		var selected := (mask & (1 << i)) != 0
		var text := ("✓  " if selected else "") + tr("PB_LOT_"+row[0])
		text += "\n"+tr("PB_LOT_LINE") % [row[1]*card.k,row[2]]
		if row[3]:
			text += "  ·  "+tr("PB_LOT_LOCKED")
		var box := Rect2(48+366*(i%2),110+146*(i/2),350 if i < 4 else 716,130)
		var btn: Button = h.button("Lot%d" % i,box,text,edit.bind(h,h.sheet,"toggle",i),h.TEAL if selected else h.INK,22)
		btn.disabled = row[3]
	h.panel(Rect2(792,110,440,422),h.INK)
	h.label(Rect2(808,130,408,52),tr("PB_LOT_TOTAL"),27,h.GOLD,true)
	h.label(Rect2(808,195,408,64),tr("PB_LOT_VALUE") % [lot.value,card.k*Lots.REQUIRED],23).name = "Value"
	h.label(Rect2(808,260,408,64),tr("PB_LOT_MASS") % [lot.mass,available],23).name = "Mass"
	var hint := "PB_LOT_READY"
	if lot.value < Lots.REQUIRED*card.k:
		hint = "PB_LOT_LOW"
	if lot.mass > available:
		hint = "PB_LOT_HEAVY"
	h.label(Rect2(812,316,400,98),tr("PB_RETRY" if failed else hint),22,h.GOLD).name = "Hint"
	h.button("Back",Rect2(48,578,248,102),tr("PB_CANCEL"),h._back)
	h.label(Rect2(792,568,440,118),tr("PB_LOT_SPACE"),20,h.MUTED)
	h.button("LotAuto",Rect2(320,578,444,102),tr("PB_LOT_AUTO"),edit.bind(h,h.sheet,"auto"),h.INK,23)
	h.button("LotSave",Rect2(810,420,404,96),tr("PB_LOT_SAVE"),edit.bind(h,h.sheet,"save"),h.TEAL,23).disabled = not Lots.fits(lot,available)
