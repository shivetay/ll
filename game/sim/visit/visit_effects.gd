extends RefCounted

const Cards = preload("res://data/effect_actions.gd")
const Dog = preload("res://sim/ai/scent_dog.gd")
const Memory = preload("res://sim/ai/guard_memory.gd")
const Solo = preload("res://sim/time/solo_time.gd")

## Obiekty aktorów, role i czasy końca należą wyłącznie do bieżącej wizyty.
var dogs := {}
var _bait_target: Dog
var active := {}
var outfit := ""
var memories := {}
var _encounters := {}
var _state: Dictionary
var _hero: Dictionary
var _trace: Array


func _init(state: Dictionary, hero: Dictionary, trace: Array) -> void:
	_state = state
	_hero = hero
	_trace = trace
	_reserve_spare()


## Miejsce stroju B pozostaje zajęte również po zmianie na strój A.
## Przy kolejnej wizycie rozlicz poprzednią rezerwację przed nowym pakowaniem.
func _reserve_spare() -> void:
	var bag: Dictionary = _state.bag
	if bag.has("spare_outfit"):
		bag.free += 1
		bag.erase("spare_outfit")
	var packed: Array = _state.get("packed",[])
	if packed.size() < 2 or packed[0] == packed[1] or _hero.get("cunning",0) < 6:
		return
	var spare: Dictionary = _state.get("outfits",{}).get(packed[1],{})
	if not spare.is_empty() and not spare.has("local_at") and bag.free > 0:
		bag.spare_outfit = packed[1]
		bag.free -= 1


@warning_ignore("integer_division")
func _minute(tick: int) -> int:
	return _state.minute + tick / 60


func role() -> String:
	return "" if outfit.is_empty() else _state.outfits[outfit].role


func admits(zone: String) -> bool:
	return not outfit.is_empty() and zone in _state.outfits[outfit].get("zones",[])


func _outfit_error(id: String, tick: int) -> String:
	var index: int = _state.get("packed",[]).find(id)
	if index < 0 or index > 1 or not _state.get("outfits",{}).has(id):
		return "UNAVAILABLE"
	if _hero.get("cunning",0) < (3 if index == 0 else 6):
		return "SKILL"
	var costume: Dictionary = _state.outfits[id]
	if costume.has("local_at"):
		if costume.local_at != _state.location:
			return "UNAVAILABLE"
	elif index == 1 and _state.bag.get("spare_outfit") != id:
		return "FULL"
	var now := _minute(tick)
	if _state.outfits[id].get("expires",now+1) <= now:
		return "EXPIRED"
	if _state.bans.get(_state.location,{}).get(id,0) > now:
		return "BANNED"
	return ""


## Zdarzenie naruszenia obowiązkowego „bez śladów” dotyczy stroju noszonego w tej chwili.
func violate(tick: int) -> bool:
	if outfit.is_empty() or not _state.get("no_trace",false) or _state.vigilance < 75:
		return false
	var place: String = _state.location
	if not _state.bans.has(place):
		_state.bans[place] = {}
	var until := _minute(tick) + Cards.BAN_MINUTES
	_state.bans[place][outfit] = until
	_trace.append({"tick":tick,"event":"ban","place":place,"item":outfit,"until":until})
	outfit = ""
	return true


## Rozmowa i pamięć dotyczą osoby, sprawy, roli i wersji dowodów.
@warning_ignore("integer_division")
func assess(actor: String, scene: Dictionary, position: Vector2i, tick: int, roll: Callable) -> Dictionary:
	var npc: Dictionary = _state.holders.get(actor,{})
	if outfit.is_empty() or not npc.get("known",false) or npc.get("kind") != "npc" or not npc.get("available",true):
		return {"code":"UNAVAILABLE"}
	if position.distance_squared_to(Vector2i(npc.cell[0],npc.cell[1])) > 1:
		return {"code":"RANGE"}
	var key := [actor,scene.id,role(),scene.version]
	var identified: bool = scene.get("identified",false) or memories.has(actor)
	if _encounters.has(key) and (not identified or _encounters[key].code == "RECOGNIZED"):
		return _encounters[key].duplicate(true)
	var r := {"tick":tick,"event":"role","actor":actor,"role":role(),"outfit":outfit,
		"scene":scene.id,"version":scene.version}
	var event := JSON.stringify(key)
	if identified:
		r.code = "RECOGNIZED"
		if not memories.has(actor):
			memories[actor] = Memory.new()
			memories[actor].apply(tick,[{"origin_id":event,"kind":"violation","person":"player","cell":npc.cell}])
		npc.suspicious = true
	elif scene.get("requires_original",false) and not scene.get("original",false):
		r.code = "REFUSED"
	else:
		var multiplier := 125 if _hero.get("heat",0) >= 50 else 100
		var chance: int = 8000 - npc.get("notices",300)*multiplier/10
		if scene.get("role","") != "":
			chance += 1500 if scene.role == role() else -2000
		chance += 1000 if scene.get("original",false) else (500 if scene.get("prop",false) else 0)
		chance += clampi(_state.outfits[outfit].get("bonus",0),0,350)*10
		if scene.get("conflict",false):
			chance -= 1500
		r.chance = clampi(chance,500,9500)
		r.roll = roll.call(actor,"role."+event)
		r.code = "ACCEPTED" if r.roll < r.chance else "DOUBT"
	_encounters[key] = r.duplicate(true)
	_trace.append(r.duplicate(true))
	return r


func resolve_doubt(actor: String, scene: String, identity: String, version: int, answer: String) -> void:
	var key := [actor,scene,identity,version]
	if _encounters.has(key) and _encounters[key].code == "DOUBT":
		_encounters[key].code = answer


func expire(tick: int) -> void:
	if not outfit.is_empty() and _outfit_error(outfit,tick) != "":
		_trace.append({"tick":tick,"event":"role_end","item":outfit})
		outfit = ""
	for id: String in active.keys():
		if tick >= active[id]:
			active.erase(id)
			_trace.append({"tick":tick,"event":"expired","item":id,"capacity":capacity()})


func capacity() -> int:
	return _state.bag.capacity + (Cards.POTIONS.bear.capacity if active.has("bear") else 0)


## Wszystkie fizyczne karty wizyty korzystają z tej samej rangi lub starszej flagi.
func physical(seconds: int, tick: int) -> Array:
	var strong: bool = _hero.get("strong",false) or _hero.get("strength",0) >= 5
	return Solo.new(0,_hero.get("fatigue",0)).physical(seconds,strong,tick,dragon_end())


func dragon_end() -> int:
	return active.get("dragon",0) if _state.has("supplies") else _hero.get("potion_end",0)


func release_bait() -> void:
	_bait_target = null


func contact(q: Dictionary) -> String:
	if q.action != "A21":
		return ""
	var info: Dictionary = _state.get("dogs",{}).get(q.target,{})
	if not info.get("known",false) or not info.get("available",false) or not info.get("bait",false) \
			or not dogs.get(q.target) is Dog or (_bait_target != null and dogs[q.target] != _bait_target):
		return "UNAVAILABLE"
	return ""


func _potion_error(id: String, mode: String) -> String:
	if not Cards.POTIONS.has(id) or mode not in ["","refresh"]:
		return "TARGET"
	if active.has(id):
		return "" if mode == "refresh" else "REFRESH_REQUIRED"
	if mode == "refresh":
		return "EXPIRED"
	if active.size() >= (2 if _hero.get("alchemy",0) >= 5 else 1):
		return "CONFLICT"
	return ""


## Opłata następuje dopiero po sprawdzeniu wszystkich warunków startu.
@warning_ignore("integer_division")
func begin(q: Dictionary) -> String:
	var error := contact(q)
	match q.action:
		"A19":
			error = _check_outfit(q,q.start_s)
		"A20":
			error = _potion_error(q.target,q.item)
	if error != "":
		return error
	var row: Dictionary = Cards.ROWS[q.action]
	var seconds: int = row.seconds
	if q.action == "A21":
		seconds = physical(seconds,q.start_s)[2]
	if q.action != "A19":
		var id: String = "bait" if q.action == "A21" else q.target
		if _state.get("supplies",{}).get(id,0) <= 0:
			return "RESOURCE"
		if q.action == "A21":
			_bait_target = dogs[q.target]
		_state.supplies[id] -= 1
		_state.bag.mass -= Cards.MASS
		if _state.supplies[id] == 0:
			_state.bag.free += 1
		_trace.append({"tick":q.start_s,"event":"spent","item":id,"mass":_state.bag.mass})
		if q.action == "A20":
			var seconds_base: int = Cards.POTIONS[id].seconds
			q.duration = seconds_base * 5 / 4 if _hero.get("alchemy",0) >= 2 else seconds_base
	q.noise = row.noise
	q.end_s = q.start_s + seconds
	return ""


func _check_outfit(q: Dictionary, tick: int) -> String:
	var error := _outfit_error(q.target,tick)
	if error == "BANNED":
		q.blocked_until_min = _state.bans[_state.location][q.target]
	return error


func finish(q: Dictionary) -> String:
	match q.action:
		"A19":
			var error := _check_outfit(q,q.end_s)
			if error != "":
				return error
			outfit = q.target
			q.role = role()
		"A20":
			if q.item == "refresh":
				q.replaced_s = maxi(0,active.get(q.target,0)-q.end_s)
			q.until = q.end_s + q.duration
			active[q.target] = q.until
		"A21":
			_bait_target.distract(q.end_s)
			q.until = q.end_s + Dog.Profile.DISTRACTION
	return "OK"
