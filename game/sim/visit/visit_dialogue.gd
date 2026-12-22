extends RefCounted

const Cards = preload("res://data/interaction_actions.gd")
const Effects = preload("visit_effects.gd")

var _state: Dictionary
var _hero: Dictionary
var _effects: Effects
var _actor := ""
var _offer := {}
var _role := ""
var _assessed := {}
var _spent := {}
var _closed := {}
var _retried := false
var _pending_refusal := {}


func _init(state: Dictionary, hero: Dictionary, effects: Effects) -> void:
	_state = state
	_hero = hero
	_effects = effects


func _present(actor: String, position: Vector2i) -> bool:
	var npc: Dictionary = _state.holders.get(actor,{})
	if npc.get("kind") != "npc" or not npc.get("known",false) or not npc.get("available",true):
		return false
	return position.distance_squared_to(Vector2i(npc.cell[0],npc.cell[1])) <= 1


## Ocena roli zastępuje zwykły węzeł. Odmowa lub rozpoznanie zamykają poprzednią kwestię.
func assessed(actor: String, position: Vector2i, tick: int, result: Dictionary) -> void:
	if not result.has("scene"):
		return
	_assessed[[actor,result.scene,result.version]] = true
	_actor = ""
	_offer = {}
	_role = ""
	if result.code == "DOUBT":
		open(actor,position,tick,result)


## Wątpliwość z A19 otwiera tę samą kwestię co dialog scenariusza.
func open(actor: String, position: Vector2i, tick: int, assessment := {}) -> bool:
	if not _present(actor,position) or _effects.memories.has(actor):
		return false
	var offer: Dictionary = _state.holders[actor].get("dialogue",{})
	if offer.is_empty() or tick >= offer.until or _closed.has([actor,offer.id]):
		return false
	if not assessment.is_empty():
		if assessment.get("code") != "DOUBT" or assessment.scene != offer.id or assessment.version != offer.version:
			return false
	elif offer.get("requires_role",false) or _assessed.has([actor,offer.id,offer.version]):
		return false
	_actor = actor
	_offer = offer.duplicate(true)
	_role = assessment.get("role","")
	return true


func contact(q: Dictionary, position: Vector2i) -> String:
	if q.has("goal") and _state.decisions.has(q.goal):
		return "RESOLVED"
	if q.target != _actor or _offer.is_empty() or not _present(_actor,position):
		return "UNAVAILABLE"
	if _effects.memories.has(_actor) or (_role != "" and _role != _effects.role()) \
			or _state.holders[_actor].get("dialogue") != _offer:
		return "STALE_INFO"
	return ""


func begin(q: Dictionary, position: Vector2i) -> String:
	var error := contact(q,position)
	if error != "":
		return error
	var row: Dictionary = Cards.ROWS[q.action]
	if _hero.get(row.skill,0) < row.rank:
		return "SKILL"
	if q.start_s + row.seconds > _offer.until:
		return "SHIFT_END"
	var key := [_actor,_offer.id]
	if q.action == "A25":
		if q.item != _offer.id or not _offer.get("excuse",false) or _spent.has(key):
			return "UNAVAILABLE"
		_spent[key] = true
	else:
		if not _offer.has("goal") or _offer.get("argument") != q.item or _state.get("arguments",{}).get(q.item,0) < 1:
			return "RESOURCE"
		if _state.decisions.has(_offer.goal):
			return "RESOLVED"
		_state.arguments[q.item] -= 1
		q.goal = _offer.goal
	q.conversation = _offer.id
	q.spent = q.item
	q.end_s = q.start_s + row.seconds
	q.chance = clampi(row.chance + _hero.get("tests",{}).get(q.action,0)*100,500,9500)
	return ""


func finish(q: Dictionary, roll: Callable) -> String:
	q.roll = roll.call(q.target,JSON.stringify([q.action,_offer.id,q.item,_offer.version]))
	q.answer = "ACCEPTED" if q.roll < q.chance else "REFUSED"
	return "OK" if q.answer == "ACCEPTED" else "CARD_FAILED"


func may_retry(q: Dictionary) -> bool:
	return q.action == "A26" and q.has("answer") and not _retried and _hero.get("charisma",0) >= 6 \
		and _state.arguments[q.item] > 0 and q.end_s + Cards.ROWS.A26.seconds <= _offer.until


## Ostateczny wynik, zgoda i zmiana zaufania są jednym rozstrzygnięciem.
func settle(q: Dictionary, retry: bool) -> void:
	if retry:
		_retried = true
		_pending_refusal = {"goal":q.goal,"conversation":q.conversation,"answer":q.answer}
		return
	## Bez drugiego rzutu obowiązuje wynik pierwszej próby. Nie zmieniaj kodu przerwania.
	if not _pending_refusal.is_empty():
		var refusal := _pending_refusal
		_pending_refusal = {}
		if _state.decisions.has(refusal.goal):
			_close()
			return
		if not q.has("answer"):
			q.merge(refusal)
	if not q.has("answer"):
		return
	var accepted: bool = q.answer == "ACCEPTED"
	var delta := 0 if accepted else -2
	if q.action == "A26":
		delta = 2 if accepted else -1
		_state.decisions[q.goal] = {"actor":_actor,"accepted":accepted}
		if not accepted:
			q.fallback = _offer.get("alternative","")
	var previous: int = _state.trust.get(_actor,0)
	_state.trust[_actor] = clampi(previous + delta,-100,100)
	q.trust_change = _state.trust[_actor] - previous
	if _role != "":
		_effects.resolve_doubt(_actor,_offer.id,_role,_offer.version,q.answer)
	_close()


func _close() -> void:
	_closed[[_actor,_offer.id]] = true
	_offer = {}
	_actor = ""
	_role = ""
