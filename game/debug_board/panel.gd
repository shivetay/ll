extends RefCounted

## Tylko dane przykładowe. Bez dostępu do profilu, mapy i operacji umowy.
const PL := preload("pl.po")
const EN := preload("en.po")
const PATH := "res://debug_board/offers.json"
const REWARDS := ["GOLD","XP","REPUTATION"]
const SYMBOLS := ["U04","U11","U05"]
var packs: Array = JSON.parse_string(FileAccess.get_file_as_string(PATH))
var pack := 0
var selected := 0


func text(key: String) -> String:
	var lang := PL if TranslationServer.get_locale().get_slice("_",0) == "pl" else EN
	return lang.get_message("DEMO_"+key.to_upper())


func _choose(h: Control, index: int, slot: int) -> void:
	if not h.is_visible_in_tree() or h.page != "SampleBoard":
		return
	pack = index
	selected = slot
	h.draw_page()


func draw(h: Control) -> void:
	var sample: Dictionary = packs[pack]
	var card: Dictionary = sample.cards[selected]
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
	h.label(Rect2(456,32,458,46),text("SET") % [pack+1,packs.size()],26,h.GOLD,true)
	h.label(Rect2(456,80,458,58),text("SAMPLE") % [sample.level,sample.heat],21,h.MUTED)
	h.button("NextSet",Rect2(928,34,306,110),text("NEXT"),_choose.bind(h,(pack+1)%packs.size(),0),h.TEAL,25)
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
	h.label(Rect2(458,478,776,42),text("PROTECTED" if card.protected else "NORMAL"),23,h.GOLD,true)
	var loss := text("LOSS") % card.loss if card.loss > 0 else text("SAFE")
	h.label(Rect2(454,522,784,40),text("CAUGHT") % [card.fine,loss,card.heat],21,h.PAPER)
	var abandon := text("ABANDON") % card.abandon if card.abandon > 0 else text("ABANDON_SAFE")
	h.label(Rect2(454,564,784,42),abandon,21,h.PAPER)
	h.label(Rect2(456,614,780,64),text("NOTICE"),20,h.MUTED)
