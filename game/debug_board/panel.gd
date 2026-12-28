extends RefCounted

## Tylko dane przykładowe. Bez dostępu do profilu, mapy i operacji umowy.
const Report = preload("zone_report.gd")
const Recon = preload("recon.gd")
var playback := Report.Playback.new()
var recon := Recon.new()
var planner := preload("zone_panel.gd").new()
const PL := preload("pl.po")
const EN := preload("en.po")
const PATH := "res://debug_board/offers.json"
const REWARDS := ["GOLD","XP","REPUTATION"]
const SYMBOLS := ["U04","U11","U05"]
var packs: Array = []
var pack := 0
var selected := 0


func _init() -> void:
	var file := FileAccess.open(PATH,FileAccess.READ)
	if file:
		packs = _parse(file.get_as_text())


static func _parse(source: String) -> Array:
	var json := JSON.new()
	if json.parse(source) == OK and json.data is Array:
		return json.data
	return []


static func _count(value: Variant, minimum := 0, maximum := 10000) -> bool:
	return (value is int or value is float) and value >= minimum and value <= maximum and value == int(value)


## Wyliczamy po odczycie JSON, aby liczby miały ten sam typ na obu końcach.
## Kolejność kart i pozycja zestawu też należą do sprawdzanych danych.
static func checksum(index: int, sample: Dictionary) -> String:
	return JSON.stringify([index,sample.level,sample.heat,sample.cards],"",true).sha256_text()


func _valid_card(card: Variant) -> bool:
	if not card is Dictionary or not card.get("family") is String or not card.get("role") is String:
		return false
	if text(card.family+"_GOAL").is_empty() or card.role not in ["easy","standard","rank_cap","alternative","challenge","storm"]:
		return false
	for key in ["protected","low","cap_bonus","storm"]:
		if not card.get(key) is bool:
			return false
	for key in ["fine","loss","heat","abandon","hours","scout","cost","caught_loss","abandon_loss"]:
		if not _count(card.get(key)):
			return false
	if not _count(card.get("k"),1,30) or not _count(card.get("risk"),1,5):
		return false
	if not card.get("reward") is Array or card.reward.size() != 3:
		return false
	for amount: Variant in card.reward:
		if not _count(amount):
			return false
	if not card.get("source_id") is String or card.source_id.length() != 64 or not card.source_id.is_valid_hex_number(false):
		return false
	if card.scout != 12 or not Recon.valid(card.get("recon"),int(card.k)) or text(card.recon.role).is_empty():
		return false
	return Report.valid(card) and card.loss <= card.caught_loss and card.abandon <= card.abandon_loss


func available() -> bool:
	if packs.size() != 4 or pack not in range(packs.size()):
		return false
	var seen := {}
	for index in packs.size():
		var sample: Variant = packs[index]
		if not sample is Dictionary or not _count(sample.get("level"),1,30) or not _count(sample.get("heat"),0,100):
			return false
		if not sample.get("cards") is Array or sample.cards.size() != (3 if sample.heat >= 75 else 4):
			return false
		for card: Variant in sample.cards:
			if not _valid_card(card) or seen.has(card.source_id):
				return false
			seen[card.source_id] = true
		if not sample.get("checksum") is String or sample.checksum != checksum(index,sample):
			return false
	return selected in range(packs[pack].cards.size())


func _modifiers(card: Dictionary) -> String:
	var parts := PackedStringArray()
	if card.low:
		parts.append(text("LOW_GOLD" if card.cap_bonus else "LOW_ALL"))
	if card.cap_bonus:
		parts.append(text("CAP"))
	if card.storm:
		parts.append(text("STORM_PRICE"))
	return "  ·  ".join(parts) if not parts.is_empty() else text("BASE")


func _loss(nominal: int, actual: int) -> String:
	var value := text("LOSS") % nominal
	if nominal > actual:
		value += text("LIMIT") % ("−%d" % actual if actual else "0")
	return value


func text(key: String) -> String:
	var lang := PL if TranslationServer.get_locale().get_slice("_",0) == "pl" else EN
	return lang.get_message("DEMO_"+key.to_upper())


func _choose(h: Control, index: int, slot: int) -> void:
	if not h.is_visible_in_tree() or h.page != "SampleBoard":
		return
	pack = index
	selected = slot
	h.draw_page()


func current() -> Dictionary:
	return packs[pack].cards[selected]


func draw(h: Control) -> void:
	var sample: Dictionary = packs[pack]
	var card := current()
	if h.page == "SampleRun":
		playback.draw(h,self)
		return
	if h.page == "SampleReport":
		var result := planner.report(self)
		if not result.is_empty():
			Report.draw(h,self,planner.drafts[card.source_id],result)
		else:
			h._back()
		return
	if h.page == "SamplePlan":
		planner.draw(h,self,card)
		return
	if h.page == "SampleRecon":
		recon.draw(h,self,card)
		return
	h.panel(Rect2(18,16,398,688),Color("10191cef"))
	h.panel(Rect2(430,16,832,688),Color("0d161bf5"))
	h.label(Rect2(42,30,350,68),text("TITLE"),35,h.GOLD,true)
	for i in sample.cards.size():
		var offer: Dictionary = sample.cards[i]
		var caption := "%s   ·   K%d" % [text(offer.family),offer.k]
		var btn: Button = h.button("Offer%d" % i,Rect2(42,104+114*i,350,110),caption,
			_choose.bind(h,pack,i),h.RED if selected == i else h.INK,25)
		btn.accessibility_name = caption+" · "+text(offer.family+"_GOAL")
	h.button("Back",Rect2(42,570,350,110),h.tr("HERO_BACK"),h._back)
	h.label(Rect2(444,30,270,46),text("SET") % [pack+1,packs.size()],25,h.GOLD,true)
	h.label(Rect2(444,76,270,68),text("SAMPLE") % [sample.level,sample.heat],20,h.MUTED)
	h.button("Scout",Rect2(720,34,246,110),text("RECON"),h._go.bind("SampleRecon"),h.RED,25)
	h.button("NextSet",Rect2(976,34,258,110),text("NEXT"),_choose.bind(h,(pack+1)%packs.size(),0),h.TEAL,25)
	h.label(Rect2(458,152,776,38),text("THEFT")+"   ·   "+text(card.role),22,h.GOLD)
	h.label(Rect2(458,192,776,68),text(card.family+"_GOAL"),46,h.PAPER,true).name = "Target"
	h.label(Rect2(456,262,780,42),text("RISK") % [text(card.family),card.k,card.risk],24,h.PAPER)
	var prep := text("FREE") % [card.scout,card.hours] if card.cost == 0 else text("PREP") % [card.scout,card.cost,card.hours]
	h.label(Rect2(456,305,780,44),prep,22,h.MUTED)
	for i in 3:
		var x := 454+264*i
		h.panel(Rect2(x,362,256,110),Color("253335"))
		var icon := TextureRect.new()
		icon.texture = h.icons.get_icon(SYMBOLS[i])
		icon.position = Vector2(x+20,385)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.sheet.add_child(icon)
		h.label(Rect2(x+80,373,152,46),str(int(card.reward[i])),32,h.GOLD,true)
		h.label(Rect2(x+80,421,152,37),text(REWARDS[i]),20,h.PAPER)
	h.label(Rect2(454,474,784,36),_modifiers(card),20,h.GOLD).name = "Modifiers"
	h.label(Rect2(458,510,776,38),text("PROTECTED" if card.protected else "NORMAL"),23,h.GOLD,true)
	var loss := _loss(card.caught_loss,card.loss) if card.caught_loss else text("SAFE")
	h.label(Rect2(454,548,784,40),text("CAUGHT") % [card.fine,loss,card.heat],21,h.PAPER).name = "Caught"
	var abandon := text("ABANDON") % _loss(card.abandon_loss,card.abandon) if card.abandon_loss else text("ABANDON_SAFE")
	h.label(Rect2(454,588,784,40),abandon,21,h.PAPER).name = "Abandon"
	h.label(Rect2(456,628,780,60),text("NOTICE"),20,h.MUTED)
