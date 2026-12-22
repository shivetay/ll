extends RefCounted

## Scenariusz symulacyjny LL-039. Stan miejsca i torby przechodzi do następnej
## wizyty. Harmonogram, reakcje, próby i plan B należą do jednej wizyty.
const Sites = preload("site_interactions.gd")
const Dialogue = preload("visit_dialogue.gd")
const Effects = preload("visit_effects.gd")
const Cards = preload("res://data/key_actions.gd")
const Solo = preload("res://sim/time/solo_time.gd")
const Backup = preload("res://sim/plan/backup.gd")
const RNG = preload("res://sim/event_rng.gd")

var interactions: Sites
var dialogue: Dialogue
var effects: Effects
var state: Dictionary
var hero: Dictionary
var position := Vector2i.ZERO
var trace := []
var checks := {}
var _last_inspection := -1
var tick := 0
var alarm := 0
var control := Backup.new()
var backup := Backup.DEFAULT.duplicate(true)
var _seed: String
var _pending := {}
var _attempts := {}
var _step := 0
var _retry := {}


func _init(world: Dictionary, profile: Dictionary, seed_hex: String) -> void:
	state = world.duplicate(true)
	hero = profile.duplicate(true)
	effects = Effects.new(state,hero,trace)
	interactions = Sites.new(state,hero,effects)
	dialogue = Dialogue.new(state,hero,effects)
	if RegEx.create_from_string(r"\A[0-9a-f]{16}\z").search(seed_hex) != null:
		_seed = seed_hex
	for actor: Dictionary in state.holders.values():
		actor.erase("suspicious")
		actor.erase("turned")


func _roll(actor: String, event: String) -> int:
	var key := [actor,event]
	var n: int = _attempts.get(key,0) + 1
	_attempts[key] = n
	var rng := RNG.open(_seed,[1,"execution",actor,event,n])
	var value := rng.next_u32()
	while value >= 4294960000:
		value = rng.next_u32()
	return value % 10000


## Harmonogram wywołuje kontrolę przy zdaniu klucza, użyciu lub inspekcji.
func inspect_key(id: String, chance := 10000) -> bool:
	var item: Dictionary = state.items.get(id,{})
	if _seed.is_empty() or not item.has("lock") or item.owner != "bag" or item.get("noticed",false):
		return false
	if _roll(item.origin,"inspect."+id) >= chance:
		return false
	item.noticed = true
	state.vigilance = mini(100,state.vigilance + 30)
	trace.append({"tick":tick,"event":"missing","item":id,"vigilance":state.vigilance})
	return true


## Kontrola w t następuje po zakończeniu karty w t.
func _inspect_now() -> void:
	if _last_inspection == tick:
		return
	_last_inspection = tick
	for check: Dictionary in checks.get(tick,[]):
		inspect_key(check.item,check.chance)


func violate_no_trace() -> bool:
	return effects.violate(tick)


func assess_role(actor: String, scene: Dictionary) -> Dictionary:
	if _seed.is_empty() or not _pending.is_empty() or control.returning or not _retry.is_empty():
		return {"code":"BLOCKED"}
	var answer := effects.assess(actor,scene,position,tick,_roll)
	dialogue.assessed(actor,position,tick,answer)
	return answer


func open_dialogue(actor: String) -> bool:
	return not _seed.is_empty() and _pending.is_empty() and _retry.is_empty() and not control.returning \
		and dialogue.open(actor,position,tick)


func _contact_error(q: Dictionary) -> String:
	if Effects.Cards.ROWS.has(q.action):
		return effects.contact(q)
	if Sites.Cards.ROWS.has(q.action):
		return dialogue.contact(q,position) if q.action in ["A25","A26"] else interactions.contact(q,position)
	return _contact(q.target)


## Czas między kartami, bez pomijania kontroli i końców efektów.
func wait_until(at: int) -> bool:
	if at < tick or not _pending.is_empty() or control.returning or _seed.is_empty():
		return false
	if tick == 0:
		_inspect_now()
	while tick < at:
		tick += 1
		effects.expire(tick)
		if checks.has(tick):
			_inspect_now()
	return true


## Kontrola gotowości przy każdym tiku, także przy przerwaniu.
## Harmonogram może przesunąć aktora między wywołaniami advance_to.
func advance_to(at: int) -> Dictionary:
	if _pending.is_empty() or at < tick or at > _pending.end_s:
		return {"code":"INVALID_TIME"}
	while tick < at:
		tick += 1
		## Ostatni przedział karty kończy się przed wygaśnięciem statusów w tym tiku.
		if tick < _pending.end_s:
			effects.expire(tick)
		var error := _contact_error(_pending)
		if error != "":
			var lost := _pending
			_pending = {}
			lost.end_s = tick
			return _record(lost,error)
		if tick == _pending.end_s:
			return _complete()
		if checks.has(tick):
			_inspect_now()
	return {}


func fits_lock(id: String, lock: String) -> bool:
	var item: Dictionary = state.items.get(id,{})
	return item.get("owner") == "bag" and item.get("lock") == lock \
		and state.locks.has(lock) and state.locks[lock] == item.version


func can_order(id: String) -> bool:
	var pattern: Dictionary = state.patterns.get(id,{})
	return not pattern.is_empty() and state.locks.get(pattern.lock) == pattern.version


func _contact(target: String) -> String:
	var actor: Dictionary = state.holders.get(target,{})
	if not actor.get("known",false) or not actor.get("available",true):
		return "UNAVAILABLE"
	var npc: bool = actor.kind == "npc"
	var cell := Vector2i(actor.cell[0],actor.cell[1])
	if position.distance_squared_to(cell) > (1 if npc else 0):
		return "RANGE"
	if npc and not hero.get("sneaking",true):
		var disguised := effects.role() != "" if state.has("outfits") else bool(hero.get("disguised",false))
		if not disguised or not actor.get("crowd",false):
			return "EXPOSED"
	return ""


func _check(q: Dictionary, starting: bool) -> String:
	var contact := _contact(q.target)
	if contact != "":
		return contact
	var actor: Dictionary = state.holders[q.target]
	var npc: bool = actor.kind == "npc"
	var item: Dictionary = state.items.get(q.item,{})
	if q.action == "A18":
		if item.get("owner") != "bag" or item.get("origin") != q.target:
			return "WRONG_OWNER"
		if not npc:
			for current: Dictionary in state.items.values():
				if current.owner == q.target:
					return "OCCUPIED"
	elif item.get("owner") != q.target:
		return "KEY" if not npc else "MISSING"
	if npc:
		if hero.get("dexterity",0) < 1:
			return "SKILL"
	var bag: Dictionary = state.bag
	match q.action:
		"A15","A16":
			if (q.action == "A15") != npc or (not npc and not item.has("lock")):
				return "TARGET"
			if bag.free < 1:
				return "FULL"
			if bag.mass + item.mass > effects.capacity():
				return "HEAVY"
		"A17":
			if not item.get("printable",false) or not item.has("lock"):
				return "TARGET"
			if starting and bag.wax < 1:
				return "NEED_WAX"
			if can_order(q.item):
				return "DUPLICATE"
			## Nie wyrzucaj starego wzoru przed udanym końcem karty.
			var replace: bool = state.patterns.has(q.item)
			if not replace and bag.free < 1 and not (starting and bag.wax == 1):
				return "FULL"
			var extra := 0 if replace else Cards.PATTERN_MASS
			if bag.mass + extra - (Cards.WAX_MASS if starting else 0) > effects.capacity():
				return "HEAVY"
			if starting:
				q.lock = item.lock
				q.version = item.version
			elif q.lock != item.lock or q.version != item.version or state.locks.get(item.lock) != item.version:
				return "STALE_INFO"
	return ""


## Parametry testu są zamrożone na początku kroku.
func _chance(base: int, actor: Dictionary, penalty: int) -> int:
	var chance: int = base + hero.get("bonus",0) - actor.get("alertness",0) + penalty
	if hero.get("behind",false) and not actor.get("turned",false):
		chance += 1000
	if actor.get("crowd",false):
		chance += 1000
	if effects.active.has("tonic"):
		chance += Effects.Cards.POTIONS.tonic.bonus
	var servant := effects.role() == "servant" if state.has("outfits") else bool(hero.get("servant",false))
	if servant:
		chance += 500
	if actor.get("suspicious",false):
		chance -= 2500
	return clampi(chance + actor.get("drunk",0)*3,500,9500)


func begin(action: String, target: String, item: String) -> Dictionary:
	if _seed.is_empty() or not _pending.is_empty() or control.returning \
			or not (Cards.ROWS.has(action) or Effects.Cards.ROWS.has(action) or Sites.Cards.ROWS.has(action)):
		return {"code":"BLOCKED"}
	if tick == 0:
		_inspect_now()
	if not _retry.is_empty():
		if _retry.card != [action,target,item]:
			return {"code":"BLOCKED"}
		_retry.left -= 1
	var q := {"action":action,"target":target,"item":item,"start_s":tick,"end_s":tick,
		"noise":0,"chance":0,"step":_step}
	if not Cards.ROWS.has(action):
		var status: String
		if Effects.Cards.ROWS.has(action):
			status = effects.begin(q)
		elif action in ["A25","A26"]:
			status = dialogue.begin(q,position)
		else:
			status = interactions.begin(q,position)
		if status != "":
			return _record(q,status)
		_pending = q
		return q.duplicate(true)
	var row: Dictionary = Cards.ROWS[action]
	var error := _check(q,true)
	if error != "":
		return _record(q,error)
	var actor: Dictionary = state.holders[target]
	var seconds: int = Cards.FAST_SECONDS if action == "A17" and hero.get("fast_imprint",false) else row.seconds
	var mod := Solo.new(0,hero.get("fatigue",0)).physical(seconds,hero.get("strong",false),tick,effects.dragon_end())
	q.end_s = tick + mod[2]
	q.noise = row.noise
	if actor.kind == "npc":
		var base: int = Cards.ROWS.A15.chance if action == "A17" else row.chance
		q.chance = _chance(base,actor,mod[1]*10)
	if action == "A17":
		state.bag.wax -= 1
		state.bag.mass -= Cards.WAX_MASS
		if state.bag.wax == 0:
			state.bag.free += 1
		q.spent_wax = 1
	_pending = q
	return q.duplicate(true)


func _transfer(q: Dictionary) -> void:
	var bag: Dictionary = state.bag
	var item: Dictionary = state.items[q.item]
	match q.action:
		"A15","A16":
			item.origin = q.target
			item.owner = "bag"
			bag.free -= 1
			bag.mass += item.mass
		"A17":
			if not state.patterns.has(q.item):
				bag.free -= 1
				bag.mass += Cards.PATTERN_MASS
			state.patterns[q.item] = {"lock":item.lock,"version":item.version}
		"A18":
			item.owner = q.target
			bag.free += 1
			bag.mass -= item.mass
			if item.get("noticed",false):
				state.vigilance = maxi(0,state.vigilance - 10)
				item.erase("noticed")
			q.returned = true


func finish() -> Dictionary:
	if _pending.is_empty():
		return {"code":"IDLE"}
	return advance_to(_pending.end_s)


func _complete() -> Dictionary:
	var q := _pending
	_pending = {}
	if Effects.Cards.ROWS.has(q.action):
		return _record(q,effects.finish(q))
	if Sites.Cards.ROWS.has(q.action):
		var result := dialogue.finish(q,_roll) if q.action in ["A25","A26"] else interactions.finish(q,position)
		return _record(q,result)
	var error := _check(q,false)
	if error != "":
		return _record(q,error)
	## Przerwana karta nie pobiera próbki ze strumienia wykonania.
	if q.chance > 0:
		q.roll = _roll(q.target,q.action+"."+q.item)
	if q.chance > 0 and q.roll >= q.chance:
		var actor: Dictionary = state.holders[q.target]
		if actor.get("suspicious",false) or actor.get("calls_guard",false):
			q.noise = 800
			alarm = maxi(alarm,1)
		actor.suspicious = true
		actor.turned = true
		return _record(q,"CARD_FAILED")
	_transfer(q)
	return _record(q,"OK")


func interrupt(at: int) -> Dictionary:
	var result := advance_to(at)
	if not result.is_empty():
		return result
	var q := _pending
	_pending = {}
	q.end_s = at
	return _record(q,"INTERRUPTED")


func _alternative(q: Dictionary, code: String) -> Dictionary:
	var social: bool = q.action in ["A25","A26"]
	var limits := hero.duplicate() if social else hero
	if social and hero.get("charisma",0) >= 6:
		limits.tries = 2
	if not _retry.is_empty() or not Backup.allowed(backup,limits):
		return {}
	var reasons := [code]
	var lost: bool = code in ["RANGE","UNAVAILABLE","EXPOSED"] and q.end_s > q.start_s
	var denied: bool = Sites.Cards.ROWS.has(q.action) and code in ["REFUSED","STALE_INFO","OCCUPIED","BLOCKED"]
	if lost or denied or (social and code == "CARD_FAILED" and not dialogue.may_retry(q)):
		## Reguła zastępcza może zadziałać także gdy ponowienie jest niedostępne.
		var available: Array = backup.rules.filter(func(rule: Dictionary) -> bool:
			return rule.action[0] != "retry")
		return control.first({"rules":available},_step,["CARD_FAILED"])
	if code in ["FULL","HEAVY","NEED_WAX"]:
		reasons.push_front("RESOURCE")
	return control.first(backup,_step,reasons)


func _record(q: Dictionary, code: String) -> Dictionary:
	q.code = code
	q.mass = state.bag.mass
	q.vigilance = state.vigilance
	if code != "OK" and code != "INTERRUPTED":
		var rule := _alternative(q,code)
		if not rule.is_empty():
			q.alternative = rule.action.duplicate()
			control.returning = rule.action == Backup.EXIT
			control.record(tick,_step,"B",rule["when"],rule.id)
			if rule.action[0] == "retry":
				var limit := 2 if q.action == "A26" else mini(rule.action[1],clampi(hero.get("tries",1),1,3))
				_retry = {"left":limit-1,"card":[q.action,q.target,q.item]}
		if code != "CARD_FAILED" or _retry.get("left",0) <= 0:
			_retry.clear()
			if rule.is_empty() or rule.action[0] == "retry":
				control.returning = true
				control.record(tick,_step,"return",code)
	else:
		_retry.clear()
	if q.action in ["A25","A26"]:
		dialogue.settle(q,not _retry.is_empty())
	if _retry.is_empty():
		_step += 1
	trace.append(q.duplicate(true))
	if q.action == "A21":
		effects.release_bait()
	if q.end_s > q.start_s:
		effects.expire(tick)
		_inspect_now()
	return q


func play(action: String, target: String, item: String) -> Dictionary:
	var q := begin(action,target,item)
	if q.has("code"):
		return q
	var result := finish()
	while not _retry.is_empty() and not control.returning:
		q = begin(action,target,item)
		if q.has("code"):
			return q
		result = finish()
	return result
