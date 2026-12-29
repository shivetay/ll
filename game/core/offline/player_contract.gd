extends RefCounted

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
	var profile := Profiles.snapshot(s)
	if world.is_empty() or profile.is_empty():
		return {}
	var visit := Profiles.player_plan(world,profile,s.minute+Board.Offers.DURATION,{},true)
	if visit.code != "PLAN_OK" or visit.start_min != s.minute+720:
		return {}
	for plan: Dictionary in visit.plans:
		if plan.method == card.method and Profiles.Access.Trials.summary([plan],card.k,true).threshold.met:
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
	if Board.compose(check,store.id,generation,false,-1) != OK or check.board != b:
		return ERR_BUSY
	var card: Dictionary = b.cards[index]
	var world := _world(s,card)
	if world.is_empty():
		return ERR_UNAVAILABLE
	var encoded := Marshalls.variant_to_base64(world,false)
	if encoded.is_empty() or Marshalls.base64_to_variant(encoded,false) != world:
		return ERR_INVALID_DATA
	var id := store.id+"/"+str(next.ledger.seq+1)
	b.active = {"id":id,"slot":index,"offer":card.duplicate(true),"stage":"theft",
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
	if token != next.base or not Record.active(s) or s.board.active.id != id:
		return ERR_BUSY
	var b: Dictionary = s.board
	if not b.version.begins_with("player-") or s.billing.entries.has(id):
		return ERR_UNAVAILABLE
	Store.Billing.abandon_offer(s,b.active)
	b.closed[id] = true
	b.erase("active")
	if Record.fits_calendar(s.minute):
		if JSON.stringify(Board.Catalog.ROWS).sha256_text() != Board.Catalog.CHECKSUM:
			return ERR_UNAVAILABLE
		if b.catalog != Board.Catalog.CHECKSUM or b.version != Board.Catalog.VERSION:
			b.erase("hidden")
			b.cards = []
		var status := Board.compose(s,store.id,b.generation.to_int()+1,false,-1,true)
		if status != OK:
			return status
	else:
		# Po ostatnim możliwym starcie pozostaje wpis w księdze profilu.
		for card: Dictionary in b.cards+b.get("hidden",[]):
			card.price.protected = b.accepted < 3
	var request := {"kind":"board/close","base":token,"id":id,"reason":"abandon"}
	return Board.publish_change(store,next,request,publish)
