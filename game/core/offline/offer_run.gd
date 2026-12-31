@tool
extends RefCounted

const Item = preload("res://sim/maps/contract_item.gd")
const Billing = preload("res://meta/settlement.gd")
const Clock = preload("countdown.gd")
const Run = preload("res://sim/time/zone_run.gd")
const Single = preload("res://sim/maps/single_visit.gd")
const Disk = preload("res://core/offline/disk.gd")
const Profiles = preload("res://sim/maps/map_profiles.gd")
const World = Profiles.World
const Access = Profiles.Access


static func _identity(a: Dictionary, point: Array, via := []) -> String:
	var key := _simulation_key(a,point,via)
	return Disk.hash_of(["signed-3",key,a.prize.id]) if a.has("prize") else key


## Ziarno wykonania pozostaje zgodne z wcześniejszymi zapisami.
static func _simulation_key(a: Dictionary, point: Array, via := []) -> String:
	if not via.is_empty():
		return Disk.hash_of(["signed-2",a.id,a.digest,a.offer.quest_seed,point,via,a.offer.method])
	return Disk.hash_of(["signed-1",a.id,a.digest,a.offer.quest_seed,point,a.offer.method])


static func valid_report(a: Dictionary, r: Dictionary, world: Dictionary, legacy_run := false) -> bool:
	var method: String = a.offer.method
	if r.get("contract") != a.id or r.get("signature") != a.offer.signature or r.get("method") != method \
			or r.get("start") != a.entry or r.get("finish") != a.entry+1440 or r.finish > a.deadline \
			or not r.get("fatigue") is int or r.fatigue not in range(101) \
			or not is_same(r.get("training"),a.offer.storm >= 4) or not r.get("tool") is String \
			or not r.get("hp") is int or r.hp not in range(101) or (r.tool == "") != (r.hp == 0) \
			or not r.get("lures") is int or r.lures not in range(Access.Market.MAX_LURES+1) \
			or (method == "force" and r.hp < 10) or (method == "distract" and r.lures < 1) \
			or not r.get("entry") is Array or r.entry.size() != 2 \
			or not r.entry[0] is int or not r.entry[1] is int:
		return false
	if not world.get("map") is Dictionary or not world.map.get("entries") is Array \
			or Vector2i(r.entry[0],r.entry[1]) not in world.map.entries:
		return false
	if r.has("via") and (not _point(r.via) or r.via == r.entry or Vector2i(r.via[0],r.via[1]) not in world.map.entries):
		return false
	if a.has("prize") and (not a.prize is Dictionary or not a.prize.get("id") is String):
		return false
	var via: Array = r.get("via",[])
	var expected := _simulation_key(a,r.entry,via) if legacy_run else _identity(a,r.entry,via)
	if not a.has("prize"):
		return not a.offer.has("item") and not r.has("item") and Run.valid(r.get("run"),expected,method,
			["TIME_WINDOW","KEY_LATE","NPC_UNAVAILABLE","NO_PLAN"],1800,r.fatigue)
	return a.offer.get("item") is Dictionary and a.prize == Item.place(world,a.offer.item) and Item.matches(a,r,expected)


static func _point(p: Variant) -> bool:
	return p is Array and p.size() == 2 and p[0] is int and p[1] is int and p[0] >= -1 and p[0] <= 6 and p[1] in range(3)


## Tylko strefy klienta i dowód zwiadu zapisany z podpisaną ofertą.
static func zones(s: Dictionary) -> Dictionary:
	if s.has("theft") or not _available(s):
		return {}
	return _known(s.board.active)


static func _available(s: Dictionary) -> bool:
	return is_same(s.get("trained"),true) and s.get("board",{}).has("active") and s.board.version.begins_with("player-")


static func _known(a: Dictionary) -> Dictionary:
	var world: Dictionary = Marshalls.base64_to_variant(a.world,false)
	var known := World.player(world,a.entry,world.facts)
	var points := []
	for p: Vector2i in known.entries:
		points.append([p.x,p.y])
	return {"target":[known.target.x,known.target.y],"entries":points}


static func free_mass(s: Dictionary, method: String) -> int:
	var stats := Profiles.Player.stats(s)
	return Item.Lots.room(stats.capacity*(100+stats.capacity_bonus)/100,method)


static func valid_choice(s: Dictionary, mask: Variant) -> bool:
	if not _available(s) or not mask is int or mask < 0:
		return false
	var card: Dictionary = s.board.active.offer
	return card.price.kind == "valuables" and (mask == 0 or Item.Lots.fits(
		Item.Lots.total(card.k,mask),free_mass(s,card.method)))


## Podpis pozostaje zamrożony. Tylko kopia używana w próbie, wykonaniu
## i weryfikacji otrzymuje konkretny zestaw ze stanowiska I0.
static func _selected(s: Dictionary, a: Dictionary, w: Dictionary) -> Dictionary:
	if not s.has("lot_mask"):
		if a.get("stage") == "valuables" and not Item.Lots.fits(a.prize.lot,free_mass(s,a.offer.method)):
			return {}
		return a
	if not valid_choice(s,s.lot_mask) or s.lot_mask == 0:
		return {}
	var chosen := a.duplicate()
	chosen.offer = a.offer.duplicate()
	chosen.offer.item = Item.for_card(a.offer,s.board.seed,s.lot_mask)
	chosen.prize = Item.place(w,chosen.offer.item)
	return {} if chosen.prize.is_empty() else chosen


static func valid_route(s: Dictionary) -> bool:
	if not s.has("route"):
		return true
	var d: Variant = s.route
	if not d is Dictionary or d.size() != 3 or not _point(d.get("entry")) or not d.get("via") is Array \
			or (not d.via.is_empty() and not _point(d.via)) or d.entry == d.via:
		return false
	if not _available(s) or d.get("id") != s.board.active.id:
		return false
	var points := _known(s.board.active)
	return d.entry in points.entries \
		and (d.via.is_empty() or d.via in points.entries)


static func resolve(s: Dictionary, w: Dictionary, preview := false) -> Dictionary:
	var a: Dictionary = s.board.active
	var offer: Dictionary = a.offer
	# Wersja układu jest zapisana także w identyfikatorze tablicy.
	if not w.map.get("version") is String:
		return {}
	var version: String = w.map.version
	var number := version.trim_prefix("rooms-").to_int()
	var versions := str(s.board.get("version","")).split("/")
	if version != World.Maps.VERSION and (versions.size() != 4 or versions[2] != version \
			or number <= 0 or version != "rooms-"+str(number) \
			or number >= World.Maps.VERSION.trim_prefix("rooms-").to_int()):
		return {}
	var seed := World.Maps.seed_for_version(offer.quest_seed,version,offer.variant,
		offer.family,offer.k,offer.attempt)
	if s.minute != a.start or a.entry+1440 > a.deadline or a.entry+1440 > Profiles.Solo.World.MAX_MINUTE \
			or w.map.get("seed") != seed \
			or offer.variant != (Access.Market.VERSION if offer.family == "market" else Access.Trials.ACCESS_VERSION):
		return {}
	if s.board.get("version","").begins_with("player-"):
		if not offer.get("item") is Dictionary or not a.get("prize") is Dictionary or a.prize.is_empty() \
				or offer.item != Item.for_card(offer,s.board.seed) or a.prize != Item.place(w,offer.item):
			return {}
		if w.has("prize") and w.prize != a.prize:
			return {}
		a = _selected(s,a,w)
		if a.is_empty():
			return {}
		offer = a.offer
		w = w.duplicate()
		w.prize = a.prize.duplicate()
	var training: bool = offer.storm >= 4
	var p := Profiles.snapshot(Profiles.visit_state(s,training))
	if p.is_empty():
		return {}
	var clock := Profiles.Solo.new(p.minute,p.fatigue,p.gold)
	if not clock.act("scout") or clock.minute != a.entry:
		return {}
	# Jedynym dowodem gracza jest zachowany fakt o bramie z chwili zwiadu.
	if not w.get("facts") is Array or w.facts.size() != 1 or not w.facts[0] is Dictionary \
			or w.facts[0].get("topic") != "gate":
		return {}
	var gate := World.gate_at(w,a.entry)
	if gate.is_empty() or gate != w.facts[0]:
		return {}
	# Walidator rozdziela źródła dnia wizyty od dowodu gracza.
	# Mapa, obiekty i obsada pochodzą bezpośrednio z podpisanej umowy.
	var visit := w.duplicate()
	visit.facts = World.sources(w.map,w.day)
	var options := {"scout":true,"wait_min":0,"deadline_min":a.deadline,
		"uses":int(p.hp >= 10),"lures":p.lures,"fatigue":clock.fatigue}
	var via: Array = s.get("route",{}).get("via",[])
	var waypoint: Variant = null
	if s.has("route"):
		var point: Array = s.route.entry
		options.entry = Vector2i(point[0],point[1])
		if not via.is_empty():
			waypoint = Vector2i(via[0],via[1])
	var checked := Access.run(visit,options,gate,a.id,version,waypoint)
	if checked.code not in ["PLAN_OK","NO_ELIGIBLE"] or checked.start_min != a.entry:
		return {}
	# Taka sama kolejność bram i próg pojedynczego planu jak przy wystawieniu.
	for plan: Dictionary in checked.plans:
		if plan.method != offer.method:
			continue
		var threshold: Dictionary = Access.Trials.summary([plan],offer.k,true,w.get("prize",{})).threshold
		var point := [plan.entry.x,plan.entry.y]
		if preview and (threshold.met or s.has("route")):
			return {"item":offer.item.duplicate(),"entry":point,"via":via.duplicate(),"passed":threshold.met,"hits":plan.hits,
				"count":plan.samples.size(),"margin":plan.margin_s,"required":threshold.minutes*60}
		if not threshold.met:
			continue
		var identity := _simulation_key(a,point,via)
		var proof := {}
		var run := Single.execute(w,options,gate,plan,identity,proof)
		if run.is_empty():
			return {}
		run.id = _identity(a,point,via)
		var report := {"contract":a.id,"signature":offer.signature,"entry":point,"method":plan.method,
			"plan_s":plan.elapsed_s,"start":a.entry,"finish":a.entry+1440,"fatigue":clock.fatigue,"training":training,
			"tool":p.tool,"hp":p.hp,"lures":p.lures,"run":run}
		if not proof.is_empty():
			report.item = proof
		if not via.is_empty():
			report.via = via.duplicate()
		return report
	return {}


## Podpis pozostaje bez zmian. Przesuwamy tylko czas zwiadu i wejścia w kopii wizyty.
static func last_start(a: Dictionary) -> int:
	return mini(a.start+720,mini(a.deadline,9999*1440-1)-2160)


static func shifted(a: Dictionary, minute: int) -> Dictionary:
	if minute < a.start or minute > last_start(a):
		return {}
	var copy := a.duplicate()
	copy.start = minute
	copy.entry = minute+720
	return copy


static func forecast(s: Dictionary) -> Dictionary:
	return player_run(s,true)


static func player_run(s: Dictionary, preview := false) -> Dictionary:
	if s.has("theft") or not _available(s) or not valid_route(s):
		return {}
	var a := shifted(s.board.active,s.minute)
	if a.is_empty():
		return {}
	var w: Dictionary = Marshalls.base64_to_variant(a.world,false)
	var day: int = a.entry/1440+1
	if day != w.day:
		w = World.populate(w.map,day)
		if w.is_empty():
			return {}
	w.facts = [World.gate_at(w,a.entry)]
	var current := s.duplicate()
	current.board = s.board.duplicate()
	current.board.active = a
	return resolve(current,w,preview)


static func valid_pending(s: Dictionary, legacy_run := false) -> bool:
	if not valid_route(s):
		return false
	if s.has("lot_mask"):
		if not _available(s) or s.board.active.stage != "valuables" or not s.lot_mask is int or s.lot_mask <= 0:
			return false
		var k: int = s.board.active.offer.k
		if not Item.Lots.valid(Item.Lots.total(k,s.lot_mask),k):
			return false
	if not s.has("theft"):
		return true
	var pending: Variant = s.theft
	if not s.get("board",{}).has("active") or not s.board.version.begins_with("player-") \
			or not pending is Dictionary or pending.get("phase") != "committed_hidden" \
			or not pending.get("report") is Dictionary or not pending.get("duration_s") is int:
		return false
	var a := shifted(s.board.active,s.minute)
	var r: Dictionary = pending.report
	if a.is_empty() or pending.get("id") != a.id or not r.get("plan_s") is int or r.plan_s not in range(1,1801) \
			or pending.duration_s != Clock.duration(r.plan_s) or pending.get("checksum") != Disk.hash_of([a.digest,r]):
		return false
	var world: Dictionary = Marshalls.base64_to_variant(a.world,false)
	a = _selected(s,a,world)
	if a.is_empty() or not valid_report(a,r,world,legacy_run):
		return false
	if (s.has("route") and s.route.entry != r.entry) or s.get("route",{}).get("via",[]) != r.get("via",[]):
		return false
	var profile := Profiles.snapshot(Profiles.visit_state(s,r.training))
	return not profile.is_empty() and profile.tool == r.tool and profile.hp == r.hp and profile.lures == r.lures \
		and mini(100,profile.fatigue+6) == r.fatigue


## Wywoływane po sprawdzeniu starej mapy, kart, śladu i jego sumy.
## Zachowujemy oryginalny świat, wynik symulacji i czas licznika.
static func upgrade_items(s: Dictionary) -> bool:
	if not s.get("board",{}).get("version","").begins_with("player-"):
		return true
	var b: Dictionary = s.board
	var cards: Array = b.cards+b.get("hidden",[])
	if cards.any(func(c: Dictionary) -> bool: return c.has("item")):
		return true # Nowsze dane sprawdzi zwykła walidacja bez uzupełniania braków.
	for card: Dictionary in cards:
		card.item = Item.for_card(card,b.seed)
	if not b.has("active"):
		return true
	var a: Dictionary = b.active
	if a.has("prize"):
		return false
	a.offer.item = b.cards[a.slot].item.duplicate()
	a.prize = Item.place(Marshalls.base64_to_variant(a.world,false),a.offer.item)
	if a.prize.is_empty():
		return false
	if s.has("theft"):
		var r: Dictionary = s.theft.report
		r.item = Item.from_steps(a.prize,r.run)
	return true


static func upgrade_run(s: Dictionary) -> void:
	if s.has("theft"):
		var a: Dictionary = s.board.active
		var r: Dictionary = s.theft.report
		r.run.id = _identity(a,r.entry,r.get("via",[]))
		s.theft.checksum = Disk.hash_of([a.digest,r])


## Raport i rozliczenie tworzą jeden wpis. Starsze zapisy odczytujemy po
## sprawdzeniu manifestu i uzupełniamy sumy bez ponownego naliczania nagród.
static func upgrade_archive(s: Dictionary) -> void:
	var book: Variant = s.get("billing")
	if not book is Dictionary or not book.get("entries") is Dictionary or not book.has("last_theft"):
		return
	for id: Variant in book.entries:
		var entry: Variant = book.entries[id]
		if entry is Dictionary and entry.has("report") and not entry.has("sha256"):
			book.entries[id] = Disk.seal(entry)


static func valid_archive(s: Dictionary, ops: Dictionary) -> bool:
	var book: Dictionary = s.get("billing",{})
	if not s.get("board",{}).get("version","").begins_with("player-"):
		return true
	## Od pierwszego zapisu po migracji nowe rozliczenia mają też niezależne
	## potwierdzenie w dzienniku operacji. Samo przeliczenie sumy wpisu nie wystarczy.
	for op: Variant in ops.values():
		if not op is Dictionary:
			return false
		if op.has("theft_id"):
			var saved: Dictionary = book.get("entries",{}).get(op.theft_id,{})
			if not op.get("theft_hash") is String or op.theft_hash != saved.get("sha256"):
				return false
	var last := ""
	var finish := -1
	for id: String in book.get("entries",{}):
		var entry: Dictionary = book.entries[id]
		if not entry.has("report") and not entry.has("sha256"):
			continue
		if not s.board.closed.has(id) or not _valid_entry(s,id,entry):
			return false
		if entry.finish > finish:
			last = id
			finish = entry.finish
	return book.get("last_theft","") == last


static func _valid_entry(s: Dictionary, id: String, entry: Dictionary) -> bool:
	var body := entry.duplicate()
	body.erase("sha256")
	if entry.get("sha256") != Disk.hash_of(body):
		return false
	var r: Variant = entry.get("report")
	if not r is Dictionary or r.get("contract") != id or not entry.get("family") in World.Maps.FAMILIES \
			or entry.get("spent") not in ["","pick","lure","training"] or not entry.get("start") is int \
			or entry.get("finish") != entry.start+2160 or entry.finish > s.minute \
			or r.get("start") != entry.start+720 or r.get("finish") != entry.finish \
			or not entry.get("fatigue_after") is int or not entry.get("fatigue_before") is int \
			or not r.get("run") is Dictionary or not r.run.get("id") is String or not r.get("fatigue") is int \
			or r.get("method") not in ["key","force","quiet","distract"]:
		return false
	if not r.run.get("spent") is bool or not r.get("training") is bool:
		return false
	var spent := ""
	if r.run.spent:
		spent = "lure" if r.method == "distract" else ("training" if r.training else "pick")
	return entry.spent == spent and Run.valid(r.run,r.run.id,r.method,["TIME_WINDOW","KEY_LATE","NPC_UNAVAILABLE","NO_PLAN"],1800,r.fatigue) \
		and (not r.has("item") or Item.valid_receipt(entry.family,r)) \
		and entry.reason == ("done" if r.run.code == "SUCCESS" else "escape")


## Przy zamknięciu źródłem prawdy jest wynik zapisany przed odliczaniem.
## Kolejne operacje nie mogą zamieniać ani usuwać wcześniejszych rozliczeń.
static func valid_transition(old: Dictionary, current: Dictionary) -> bool:
	var before: Dictionary = old.get("billing",{}).get("entries",{})
	var after: Dictionary = current.get("billing",{}).get("entries",{})
	for id: String in before:
		if before[id].has("report") and after.get(id) != before[id]:
			return false
	var closing := old.has("theft") and not current.has("theft")
	for id: String in after:
		if after[id].has("report") and not before.get(id,{}).has("report") and (not closing or id != old.theft.id):
			return false
	if not closing:
		return true
	var id: String = old.theft.id
	var entry: Dictionary = after.get(id,{})
	return entry.get("report") == old.theft.report and entry.get("family") == old.board.active.offer.family \
		and entry.get("before") == Billing._balances(old) and entry.get("after") == Billing._balances(current) \
		and entry.get("start") == old.minute and entry.get("finish") == current.minute \
		and entry.get("fatigue_before") == old.fatigue and entry.get("fatigue_after") == current.fatigue
