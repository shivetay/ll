extends RefCounted

const Rules = preload("res://sim/recon/recon.gd")
const Study = preload("res://meta/study.gd")
const Data = Study.Data
const TABS := ["RESEARCH","BOOKS","SCRIPTS","MAPS","RECIPES","BUILD"]
const ROMAN := ["—","I","II","III","IV","V"]
var tab := 0
var index := 0
var message := ""
var revision := 0


func _t(key: String) -> String:
	return tr("ST_"+key)


func open(h: Control, target: int, selected := 0) -> void:
	tab = target
	index = selected
	message = ""
	h._go("Study")


func _pick(h: Control, target: int, id: int) -> void:
	tab = target
	index = id
	message = ""
	h.draw_page()


func _commit(h: Control, token: Dictionary, generation: int, command: Array) -> void:
	if generation != revision or h.page != "Study" or h.running or not h.is_visible_in_tree():
		return
	var status := ProfileService.change(command,token)
	message = _t("SAVED") if status == OK else tr("CITY_RETRY")
	if status == ERR_INVALID_DATA and command[1] == "solve":
		message = _t("WRONG")
	h.draw_page()


func _action(h: Control, op: String, id: int, sign := -1, box := Rect2(777,566,449,107)) -> void:
	var cost := Study.cost(h.state,op,id,sign)
	var caption := _t("SIGN%d" % sign) if sign >= 0 else _t(op.to_upper())
	if cost > 0:
		caption += "  ·  %d" % cost
	var command := ["study",op,id,sign]
	var callback := _commit.bind(h,ProfileService.slots.store.token(),revision,command)
	var btn: Button = h.button(op+str(sign),box,caption,callback,h.TEAL,22)
	btn.disabled = h.running or (sign < 0 and (cost < 0 or cost > h.state.profile.gold))
	btn.accessibility_name = caption+" · "+str(h.state.profile.gold)


func draw(h: Control) -> void:
	revision += 1
	h.panel(Rect2(8,8,1264,704),Color("10191cf8"))
	h.button("Back",Rect2(24,16,194,98),tr("HERO_BACK"),h._back)
	var s: Dictionary = h.state
	if not s.has("hero") or not is_same(s.get("trained"),true):
		return
	var x := Study.stock(s)
	var title := _t("HEADER") % [ROMAN[Study.access(s)],ROMAN[x.level],s.profile.gold]
	h.label(Rect2(224,16,1040,54),title,28,h.GOLD,true)
	var line: String = message if message != "" else h.city._time(s.minute)+"   ·   "+_t("COUNT") % [x.notes.size(),x.research.size()]
	h.label(Rect2(230,68,1020,48),line,19,h.PAPER).name = "Notice"
	for i in TABS.size():
		h.button(TABS[i],Rect2(24+i*207,126,196,96),_t(TABS[i]),_pick.bind(h,i,0),h.RED if tab == i else h.INK,21)
	h.panel(Rect2(752,238,500,451),Color("30221e"))
	match tab:
		0,1: _books(h,x)
		2: _scripts(h,x)
		3: _map(h)
		4: _recipes(h,x)
		5: _build(h,x)


func _list(h: Control, labels: Array) -> void:
	for i in labels.size():
		var box := Rect2(24+363*(i%2),244+112*(i/2),351,100)
		if labels.size() > 8:
			box = Rect2(24+241*(i%3),244+112*(i/3),232,100)
		var btn: Button = h.button("Item%d" % i,box,labels[i],_pick.bind(h,tab,i),h.RED if index == i else h.INK,20)
		if i == index:
			btn.grab_focus()


func _card(h: Control, title: String, body: String, small := false) -> void:
	h.label(Rect2(767,245,470,68),title,24,h.GOLD,true)
	h.label(Rect2(774,315,456,128 if small else 235),body,19 if small else 21).name = "Detail"


func _books(h: Control, x: Dictionary) -> void:
	var labels := []
	for i in 8:
		var done: bool = i in (x.notes if tab == 1 else x.research)
		var heading := _t(("K" if tab == 1 else "B")+str(i))
		var state := _t("DONE") if done else str(Data.BOOKS[i] if tab == 1 else Data.RESEARCH[i])
		if tab == 1 and not done and x.books.has(str(i)):
			state = _t("READ")
		labels.append(heading+"\n"+state)
	_list(h,labels)
	var i := index
	var book := _t("K%d" % i)
	var research := _t("B%d" % i)
	var threshold: String = ROMAN[Data.LEVELS[i]]
	if tab == 1:
		var detail := _t("SOURCE") % [threshold,research,Data.RESEARCH[i]]
		if i in x.notes:
			detail = _t("N%d" % i)+"\n"+h.city._time(x.books[str(i)])
		elif not x.books.has(str(i)):
			detail += "\n"+_balance(h,Data.BOOKS[i])
			_action(h,"buy",i,-1,Rect2(942,566,284,107))
		else:
			detail += "\n"+_t("OWNED")
			_action(h,"read",i)
		_card(h,book,detail)
		return
	var text := _t("E%d" % i)
	if i == 3 and h.run != null and i not in x.research:
		var price: Dictionary = h.run.offer("MAP")
		if price.allowed:
			text += "\n"+_t("PRICE") % [price.price,h.run.map_after_study()]
	if i in x.research:
		text += "\n"+_t("DONE")
	else:
		var needs := PackedStringArray()
		if x.level < Data.LEVELS[i]:
			needs.append(_t("TITLE")+" "+threshold)
		if i >= 4 and i-4 not in x.research:
			needs.append(_t("B%d" % (i-4)))
		if i not in x.notes:
			needs.append(book)
		if not needs.is_empty():
			text += "\n"+_t("NEED")+" "+", ".join(needs)
		text += "\n"+_balance(h,Data.RESEARCH[i])
		if i not in x.notes:
			h.button("Source",Rect2(777,566,145,107),_t("BOOKS"),_pick.bind(h,1,i),h.TEAL)
		else:
			_action(h,"research",i)
	_card(h,research,text)


func _balance(h: Control, price: int) -> String:
	var after: int = h.state.profile.gold-price
	return _t("BALANCE") % [price,after] if after >= 0 else _t("SHORT") % (-after)


func _scripts(h: Control, x: Dictionary) -> void:
	var labels := []
	for i in 4:
		labels.append(_t("M%d" % i)+"\n"+(_t("DONE") if i in x.scripts else "M0%d" % (i+1)))
	_list(h,labels)
	var title := _t("M%d" % index)
	var source := _t("ORIGIN%d" % index)
	if index in x.scripts:
		_card(h,title,source+"\n"+_t("RESULT%d" % index))
		return
	var level := 5 if index == 3 else 1
	if x.level < level:
		_card(h,title,source+"\n"+_t("TITLE")+" "+ROMAN[level])
		return
	for i in 4:
		_action(h,"solve",index,i,Rect2(24+363*(i%2),468+112*(i/2),351,100))
	_card(h,title,source+"\n"+_t("CLUE%d" % index)+"\n"+_balance(h,Data.TRANSLATE[index]))
	_action(h,"translate",index)


func _recipes(h: Control, x: Dictionary) -> void:
	_list(h,["M01","M02"])
	var known: bool = index in x.scripts
	var title := _t("RESULT%d" % index) if known else "M0%d" % (index+1)
	var text := _t("COPY_RULE") % (index+1)
	if Data.RECIPES[index] in x.recipes:
		text = _t("COPIED")+"\n"+_t("MAT%d" % index)
	else:
		_action(h,"copy",index)
	_card(h,title,text)
	h.button("Workshop",Rect2(24,468,714,100),tr("HUB_WORKSHOP"),h._go.bind("Recipes"),h.TEAL)


func _build(h: Control, x: Dictionary) -> void:
	var labels := []
	for i in range(1,6):
		var state := _t("DONE") if i <= x.level else str(Data.BUILD[i])
		labels.append(ROMAN[i]+" · "+_t("ROOM%d" % i)+"\n"+state)
	_list(h,labels)
	var id := index+1
	var gate: Array = Data.THRESHOLDS[maxi(2,id)]
	var text := _t("GATE") % [gate[0],gate[1],Data.STEPS[id]]
	if x.remaining:
		text += "\n"+_t("QUEUE") % [ROMAN[x.level+1],x.remaining]
	elif id <= x.level:
		text += "\n"+_t("DONE")
	elif id != x.level+1:
		text += "\n"+_t("NEED")+" "+ROMAN[id-1]
	else:
		text += "\n"+_balance(h,Data.BUILD[id])
		_action(h,"build",id)
	_card(h,_t("ROOM%d" % id),_t("PERK%d" % id)+"\n"+text)


func _map(h: Control) -> void:
	if h.run == null or h.running:
		_card(h,_t("MAPS"),tr("HUB_EMPTY"))
		return
	var panel: Dictionary = h.run.panel()
	var notes: Array = panel.notes
	index = clampi(index,0,notes.size()-1)
	var labels := []
	for n: Dictionary in notes:
		var kind := Rules.note_status(panel,n)
		labels.append(tr("REC_"+n.value)+"\n"+tr("REC_"+kind))
	_list(h,labels)
	var n: Dictionary = notes[index]
	var place := tr("LOG_YARD" if panel.courtyard else "LOG_CASTLE")
	var body: String = tr("REC_"+n.source)+" · "+h.city._time(n.at)+"\n"+tr("REC_UNTIL") % h.city._time(n.until)
	if n.topic == "wire":
		body += " · "+tr("REC_"+Rules.note_status(panel,n))
	_card(h,place,body,true)
	for y in panel.rows.size():
		for col in panel.rows[y].length():
			var cell: String = panel.rows[y][col]
			h.label(Rect2(851+44*col,430+38*y,42,36),"■" if cell == "#" else ("·" if cell == "." else "?"),23,h.GOLD)
	h.button("Notebook",Rect2(777,566,449,107),tr("HUB_INFO"),h._route.bind("Info"),h.TEAL)
