@tool
extends RefCounted

const Record = preload("board_record.gd")
const Billing = preload("res://meta/settlement.gd")
const Offers = preload("res://meta/player_offers.gd")
const Catalog = Offers.Catalog


static func terms(s: Dictionary) -> Dictionary:
	var b: Dictionary = s.get("board",{})
	var used: int = b.used if not b.is_empty() and b.minute/1440 == s.minute/1440 else 0
	var trust: int = s.hero.trust.get("Maurycy",0)
	var fee := Offers.Price.refresh_cost(s.profile.level,trust,used)
	return {"used":used,"fee":fee,"keep":trust >= 80,"available":used < 3 and fee <= s.profile.gold}


static func due(s: Dictionary) -> bool:
	return Record.active(s) and s.board.version.begins_with("player-") and s.minute >= s.board.active.deadline


static func close(s: Dictionary, owner: String) -> Error:
	var id: String = s.board.active.id
	var b: Dictionary = s.board
	if not b.version.begins_with("player-") or s.billing.entries.has(id):
		return ERR_UNAVAILABLE
	Billing.close_offer(s,b.active,due(s))
	return replace_board(s,owner)


static func replace_board(s: Dictionary, owner: String) -> Error:
	var b: Dictionary = s.board
	var id: String = b.active.id
	b.closed[id] = true
	b.erase("active")
	s.erase("route")
	s.erase("lot_mask")
	if Record.fits_calendar(s.minute):
		if JSON.stringify(Catalog.ROWS).sha256_text() != Catalog.CHECKSUM:
			return ERR_UNAVAILABLE
		if b.catalog != Catalog.CHECKSUM or b.version != Catalog.VERSION:
			b.erase("hidden")
			b.cards = []
		var status := compose(s,owner,b.generation.to_int()+1,false,-1,true)
		if status != OK:
			return status
	else:
		# Po ostatnim możliwym starcie pozostaje wpis w księdze profilu.
		for card: Dictionary in b.cards+b.get("hidden",[]):
			card.price.protected = b.accepted < 3
	return OK


## Przy zamknięciu umowy nowa tablica trafia do tej samej rewizji co kara.
static func compose(s: Dictionary, owner: String, generation: int, manual: bool, keep: int, automatic := false) -> Error:
	var old: Dictionary = s.get("board",{})
	var quote := terms(s)
	var seed := Record.player_seed(owner)
	var cards := Offers.compose(s,seed,str(generation),manual,keep,automatic)
	if cards.is_empty() or (keep >= 0 and (keep >= cards.size() or cards[keep].signature != old.cards[keep].signature)):
		return ERR_UNAVAILABLE
	var history: Array = old.get("history",[])
	if manual or automatic or history.is_empty():
		history.append({"generation":str(generation),"minute":s.minute,"paid":quote.fee if manual else 0,"automatic":automatic})
		if history.size() > 10:
			history.pop_front()
	var layouts := []
	for card: Dictionary in cards:
		layouts.append(card.signature)
	history.back().layouts = layouts
	var board := {"format":Record.FORMAT,"owner":owner,"version":Catalog.VERSION,
		"pricing":{"level":s.profile.level,"guild":s.hero.guild},
		"catalog":Catalog.CHECKSUM,"seed":seed,"office":s.get("office_ii",false),
		"generation":str(generation),"duration":Offers.DURATION,"minute":history.back().minute,
		"used":quote.used+int(manual) if manual or automatic else old.get("used",0),"accepted":s.get("billing",{}).get("accepted_random",0),
		"closed":old.get("closed",{}),"history":history,"cards":cards}
	if not manual and not automatic and cards.size() == 3:
		var hidden: Array = old.get("hidden",[]) if old.get("cards",[]).size() <= 3 else old.cards.slice(3)
		if not hidden.is_empty() and old.office == board.office:
			board.hidden = hidden
	s.board = board
	return OK


static func valid_prices(s: Dictionary) -> bool:
	if not s.has("board") or not s.board.version.begins_with("player-"):
		return true
	## Po ostatnim starcie pozostaje historyczna tablica z wykorzystaną ochroną.
	if not Record.active(s) and not Record.fits_calendar(s.minute):
		return true
	if s.board.duration != Offers.DURATION or not Offers.Price.valid_publication(s):
		return false
	for card: Dictionary in s.board.cards+s.board.get("hidden",[]):
		if not Offers.Price.valid_contract(card):
			return false
	return true
