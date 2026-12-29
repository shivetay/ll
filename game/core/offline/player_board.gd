extends RefCounted

const Store = preload("store.gd")
const Offers = preload("res://meta/player_offers.gd")
const Catalog = Offers.Catalog


static func terms(s: Dictionary) -> Dictionary:
	var b: Dictionary = s.get("board",{})
	var used: int = b.used if not b.is_empty() and b.minute/1440 == s.minute/1440 else 0
	var trust: int = s.hero.trust.get("Maurycy",0)
	var fee := Offers.Price.refresh_cost(s.profile.level,trust,used)
	return {"used":used,"fee":fee,"keep":trust >= 80,"available":used < 3 and fee <= s.profile.gold}


static func open(store: Store, publish := Callable()) -> Error:
	return _run(store,false,{},-1,publish)


static func refresh(store: Store, token: Dictionary, keep := -1, publish := Callable()) -> Error:
	return _run(store,true,token,keep,publish)


static func _run(store: Store, manual: bool, token: Dictionary, keep: int, publish: Callable) -> Error:
	var error := store.reload_current()
	if error != OK:
		return error
	var next := store.snapshot()
	var s: Dictionary = next.state
	if not Store.Player.City.allowed(s):
		return ERR_UNAUTHORIZED
	if Store.Player.Contract.active(s) or Store.BoardRecord.active(s) or store.m1_reserved() \
			or next.visits.phase in ["intent","committed_hidden"]:
		return ERR_BUSY
	var old: Dictionary = s.get("board",{})
	if not Store.BoardRecord.fits_calendar(s.minute) or JSON.stringify(Catalog.ROWS).sha256_text() != Catalog.CHECKSUM:
		return ERR_UNAVAILABLE
	if not old.is_empty() and (old.version != Catalog.VERSION or old.catalog != Catalog.CHECKSUM):
		return ERR_UNAVAILABLE
	var quote := terms(s)
	var generation: int = old.get("generation","0").to_int()
	if manual:
		if token != next.base or old.is_empty():
			return ERR_BUSY
		if not quote.available or generation >= Store.BoardRecord.MAX_GENERATION:
			return ERR_UNAVAILABLE
		if keep != -1 and (not quote.keep or keep not in range(old.cards.size()) or old.cards[keep].role == "storm"):
			return ERR_INVALID_PARAMETER
		generation += 1
		s.profile.gold -= quote.fee
	var status := compose(s,store.id,generation,manual,keep)
	if status != OK or s.board == store.data.state.get("board",{}):
		return status
	var request := {"kind":"player_board","base":next.base,"manual":manual,"keep":keep}
	return publish_change(store,next,request,publish)


static func publish_change(store: Store, next: Dictionary, request: Dictionary, publish: Callable) -> Error:
	if publish.is_valid():
		return publish.call(next,request)
	return store.commit(next.ledger.seq+1,request,next,{})


## Przy zamknięciu umowy nowa tablica trafia do tej samej rewizji co kara.
static func compose(s: Dictionary, owner: String, generation: int, manual: bool, keep: int, automatic := false) -> Error:
	var old: Dictionary = s.get("board",{})
	var quote := terms(s)
	var seed := owner.sha256_text().left(8).hex_to_int()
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
	var board := {"format":Store.BoardRecord.FORMAT,"owner":owner,"version":Catalog.VERSION,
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
