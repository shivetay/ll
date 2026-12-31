extends RefCounted

const Visit = preload("offer_run.gd")
const Clock = Visit.Clock
const Settlement = preload("res://meta/offer_settlement.gd")
const Board = preload("player_board.gd")
const Store = Board.Store
const Record = Store.BoardRecord
const Profiles = preload("res://sim/maps/map_profiles.gd")
const Maps = Profiles.World.Maps


## Sprawdzamy wyłącznie wybrany układ. Inna metoda lub inna mapa wymaga nowej decyzji.
static func _world(s: Dictionary, card: Dictionary) -> Dictionary:
	var seed_value := Maps.seed_for_version(card.quest_seed,Maps.VERSION,card.variant,
		card.family,card.k,card.attempt)
	var map := Maps.new().build(card.family,card.k,seed_value,card.attempt)
	if map.get("signature") != card.signature:
		return {}
	var world := Profiles.World.populate(map,s.minute/1440+1)
	var profile := Profiles.snapshot(Profiles.visit_state(s,card.storm >= 4))
	if world.is_empty() or profile.is_empty():
		return {}
	world.prize = Visit.Item.place(world,card.item)
	if world.prize.is_empty():
		return {}
	var visit := Profiles.player_plan(world,profile,s.minute+Board.Offers.DURATION,{},true)
	if visit.code != "PLAN_OK" or visit.start_min != s.minute+720:
		return {}
	for plan: Dictionary in visit.plans:
		if plan.method == card.method and Profiles.Access.Trials.summary([plan],card.k,true,world.prize).threshold.met:
			return visit.visit_world
	return {}


static func sign_offer(store: Store, token: Dictionary, index: int, publish := Callable()) -> Error:
	var error := store.reload_current()
	if error != OK:
		return error
	var next := store.snapshot()
	var s: Dictionary = next.state
	if token != next.base or Record.active(s) or Store.Player.Contract.active(s) or store.m1_reserved() \
			or next.visits.phase in ["intent","committed_hidden"] or Store.Signature.pending(s):
		return ERR_BUSY
	if not Store.Player.City.allowed(s):
		return ERR_UNAUTHORIZED
	var b: Dictionary = s.get("board",{})
	if b.is_empty() or index not in range(b.cards.size()):
		return ERR_INVALID_PARAMETER
	var generation: int = b.generation.to_int()
	if not Record.fits_calendar(s.minute) or generation >= Record.MAX_GENERATION \
			or JSON.stringify(Board.Catalog.ROWS).sha256_text() != Board.Catalog.CHECKSUM:
		return ERR_UNAVAILABLE
	var check := s.duplicate(true)
	if Board.compose(check,store.id,generation,false,-1) != OK:
		return ERR_BUSY
	# Starszą tablicę można podpisać bez ponownego otwierania widoku.
	# Uzupełniamy podstawę tylko na kopii i nadal porównujemy wszystkie oferty.
	if not b.has("pricing"):
		b.pricing = check.board.pricing
	if check.board != b:
		return ERR_BUSY
	var card: Dictionary = b.cards[index]
	var world := _world(s,card)
	if world.is_empty():
		return ERR_UNAVAILABLE
	var prize: Dictionary = world.prize
	world.erase("prize")
	var encoded := Marshalls.variant_to_base64(world,false)
	if encoded.is_empty() or Marshalls.base64_to_variant(encoded,false) != world:
		return ERR_INVALID_DATA
	var id := store.id+"/"+str(next.ledger.seq+1)
	b.active = {"id":id,"prize":prize,"slot":index,"offer":card.duplicate(true),"stage":card.price.kind,
		"start":s.minute,"entry":s.minute+720,"deadline":s.minute+b.duration,
		"protected":card.price.protected,"world":encoded,"digest":encoded.sha256_text()}
	b.accepted += 1
	if not s.has("billing"):
		s.billing = {"entries":{},"minutes":0,"losses":0}
	s.billing.accepted_random = b.accepted
	var request := {"kind":"board/sign","base":token,"slot":index,"signature":card.signature}
	return Board.publish_change(store,next,request,publish)


static func abandon(store: Store, token: Dictionary, id: String, publish := Callable()) -> Error:
	var error := store.reload_current()
	if error != OK:
		return error
	var next := store.snapshot()
	var s: Dictionary = next.state
	if s.has("theft") or token != next.base or not Record.active(s) or s.board.active.id != id:
		return ERR_BUSY
	var status := Board.close(s,store.id)
	if status != OK:
		return status
	var request := {"kind":"board/close","base":token,"id":id,"reason":"abandon"}
	return Board.publish_change(store,next,request,publish)


static func _check_visit(store: Store, next: Dictionary, token: Dictionary, id: String) -> Error:
	var s: Dictionary = next.state
	if token != next.base or s.has("theft") or not Record.active(s) or s.board.active.id != id \
			or not s.board.version.begins_with("player-") or Store.Signature.pending(s) \
			or next.visits.phase in ["intent","committed_hidden"] or store.m1_reserved():
		return ERR_BUSY
	if not Store.Player.City.allowed(s):
		return ERR_UNAUTHORIZED
	return OK


static func save_route(store: Store, token: Dictionary, id: String, entry: Array, via: Array, publish := Callable()) -> Error:
	var error := store.reload_current()
	if error != OK:
		return error
	var next := store.snapshot()
	var s: Dictionary = next.state
	var guard := _check_visit(store,next,token,id)
	if guard != OK:
		return guard
	if s.minute > Visit.last_start(s.board.active):
		return ERR_UNAVAILABLE
	if entry.is_empty() and via.is_empty():
		s.erase("route")
	else:
		s.route = {"id":id,"entry":entry.duplicate(),"via":via.duplicate()}
		if not Visit.valid_route(s):
			return ERR_INVALID_PARAMETER
	if s.get("route") == store.data.state.get("route"):
		return OK
	var request := {"kind":"board/route","base":token,"id":id,"entry":entry,"via":via}
	return Board.publish_change(store,next,request,publish)


static func select_lot(store: Store, token: Dictionary, id: String, mask: int, publish := Callable()) -> Error:
	var error := store.reload_current()
	if error != OK:
		return error
	var next := store.snapshot()
	var guard := _check_visit(store,next,token,id)
	if guard != OK:
		return guard
	var s: Dictionary = next.state
	if s.minute > Visit.last_start(s.board.active):
		return ERR_UNAVAILABLE
	if not Visit.valid_choice(s,mask):
		return ERR_INVALID_PARAMETER
	if mask == s.get("lot_mask",0):
		return OK
	if mask == 0:
		s.erase("lot_mask")
	else:
		s.lot_mask = mask
	return Board.publish_change(store,next,{"kind":"board/lot","base":token,"id":id,"mask":mask},publish)


static func launch(store: Store, token: Dictionary, id: String, publish := Callable()) -> Error:
	var error := store.reload_current()
	if error != OK:
		return error
	var next := store.snapshot()
	var s: Dictionary = next.state
	var guard := _check_visit(store,next,token,id)
	if guard != OK:
		return guard
	var report := Visit.player_run(s)
	if report.is_empty():
		return ERR_UNAVAILABLE
	s.theft = {"phase":"committed_hidden","id":id,"duration_s":Clock.duration(report.plan_s),
		"report":report,"checksum":Store.Disk.hash_of([s.board.active.digest,report])}
	var request := {"kind":"board/launch","base":token,"id":id}
	var status := Board.publish_change(store,next,request,publish)
	if status == OK:
		Clock.start(id)
	return status


static func reveal(store: Store, token: Dictionary, id: String, publish := Callable()) -> Error:
	var error := store.reload_current()
	if error != OK:
		return error
	var next := store.snapshot()
	var s: Dictionary = next.state
	if token != next.base or not s.has("theft") or s.theft.id != id or Clock.left(s.theft) > 0:
		return ERR_BUSY
	var report: Dictionary = s.theft.report
	if not Settlement.apply(s,report,store.id):
		return ERR_INVALID_DATA
	s.billing.entries[id].report = report
	s.billing.entries[id].family = s.board.active.offer.family
	s.billing.entries[id] = Store.Disk.seal(s.billing.entries[id])
	s.erase("theft")
	var status := Board.replace_board(s,store.id)
	if status != OK:
		return status
	var request := {"kind":"board/close","base":token,"id":id,"reason":"visit"}
	status = Board.publish_change(store,next,request,publish)
	if status == OK:
		Clock.finish(id)
	return status
