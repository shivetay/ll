extends "board_publication.gd"

const Store = preload("store.gd")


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
	if status != OK:
		return status
	# Samo otwarcie starszej tablicy nie powinno zapisywać nowej rewizji.
	var previous: Dictionary = store.data.state.get("board",{})
	if s.board == previous.merged({"pricing":s.board.pricing}):
		return OK
	var request := {"kind":"player_board","base":next.base,"manual":manual,"keep":keep}
	return publish_change(store,next,request,publish)


static func publish_change(store: Store, next: Dictionary, request: Dictionary, publish: Callable) -> Error:
	if publish.is_valid():
		return publish.call(next,request)
	return store.commit(next.ledger.seq+1,request,next,{})
