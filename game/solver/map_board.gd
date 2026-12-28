@tool
extends RefCounted

const Candidate = preload("map_candidate.gd")
const Maps = Candidate.Maps
const Profiles = Candidate.Profiles
const Settlement = preload("res://meta/settlement.gd")
const Price = preload("offer_pricing.gd")
const VERSION := "board-1"

var _slots := []
var slots: Array:
	get: return _slots.duplicate(true)
var result := {"code":"BAD_REQUEST","version":VERSION,"cards":[],"reserve":{}}
var attempts := 0
var _pending := []
var _current: Candidate
var _state: Dictionary
var _protected: bool
var _retained := {}
var _restoring := false
var _previous := {}
var replacements := [0,0,0,0,0,0]
var office_origin := 4
var hidden := []


static func select(input: Dictionary, state: Dictionary) -> Dictionary:
	var job := new(input,state)
	while job.result.code == "SEARCHING":
		job.advance()
	return job.result


static func _valid(input: Dictionary) -> bool:
	if input.size() != 4 or not input.get("office_ii") is bool:
		return false
	for field in ["profile_seed","generation","deadline_min"]:
		if not input.get(field) is int or input[field] < 0:
			return false
	return input.deadline_min <= Profiles.Solo.World.MAX_MINUTE


func _init(input: Dictionary, state: Dictionary, retained: Dictionary = {}, restoring := false, saved: Dictionary = {}) -> void:
	if not _valid(input):
		return
	result.code = "BAD_PROFILE"
	var p := Profiles.snapshot(state)
	if p.is_empty() or not state.profile.get("heat") is int or state.profile.heat not in range(101):
		return
	var billing: Variant = state.get("billing",{"losses":0})
	if not billing is Dictionary or not billing.get("losses") is int or billing.losses < 0:
		return
	var accepted: Variant = billing.get("accepted_random",0)
	if not accepted is int or accepted < 0 or p.gold > 2147483647:
		return
	_protected = Settlement.protected_offer(true,accepted)
	_state = {"profile":state.profile.duplicate(true),"minute":p.minute,"fatigue":p.fatigue,
		"hero":{"guild":p.guild,"kit":state.hero.kit.duplicate(true)}}
	# Aktywna sesja mistrzowska sprawdza badanie 6 również przy kolejnych pozycjach.
	for field in ["goods","study"]:
		if state.get(field) is Dictionary:
			_state[field] = state[field].duplicate(true)
	var cap: int = Profiles.Player.OFFER[p.guild]
	var storm := mini(5,billing.losses) if billing.losses >= 3 else 0
	var roles := ["storm" if storm else "easy","rank_cap" if p.level > cap else "standard","alternative"]
	if state.profile.heat < 75:
		roles.append("challenge")
		if p.guild >= 4:
			roles.append("guild_bonus")
		if input.office_ii:
			roles.append("office_bonus")
	result.generation = input.generation
	result.cap = cap
	result.heat = state.profile.heat
	_restoring = restoring
	if restoring:
		for card: Dictionary in saved.get("cards",[]) + saved.get("hidden",[]):
			_previous[card.quest_seed] = card
			if card.slot >= 3 and not roles.has(card.role):
				hidden.append(card.duplicate(true))
		replacements = saved.get("replacements",replacements).duplicate()
		office_origin = saved.get("office_origin",5 if retained.size() == 6 else 4)
		retained = _align(retained,roles,p,cap)
		if result.code == "INVALID_KEEP":
			return
	elif input.office_ii:
		office_origin = 5 if roles.size() == 6 else 4
	var used := {}
	## Zarezerwuj rodziny przed losowaniem, także gdy zachowujemy ostatnią kartę.
	for index: Variant in retained:
		result.code = "INVALID_KEEP"
		var pin: Variant = retained[index]
		if not index is int or index not in range(roles.size()) or not pin is Dictionary or pin.get("role") != roles[index]:
			return
		var old: Variant = pin.get("request")
		if not old is Dictionary or not Candidate._valid(old) or old.slot != index or old.profile_seed != input.profile_seed \
				or old.generation > input.generation or (old.generation == input.generation and not restoring) \
				or used.has(old.family) or not old.allow_scout \
				or not pin.get("attempt") is int or pin.attempt not in range(Candidate.LIMIT) or not pin.get("signature") is String:
			return
		var old_key := _level_key(old)
		if old.k != _level(roles[index],old_key,p,cap):
			return
		if input.office_ii and index >= 4:
			var origin: int = old.get("origin",index)
			office_origin = origin if pin.role == "office_bonus" else 9-origin
		used[old.family] = true
	_retained = retained.duplicate(true)
	for role: String in roles:
		var request := {"profile_seed":input.profile_seed,"generation":input.generation,
			"slot":_slots.size(),"deadline_min":input.deadline_min,"allow_scout":true}
		var origin: int = request.slot
		if input.office_ii and origin >= 4:
			origin = office_origin if role == "office_bonus" else 9-office_origin
			if origin != request.slot:
				request.origin = origin
		if replacements[origin] > 0:
			request.replacement = replacements[origin]
		var key := VERSION+"/"+Candidate.quest_seed(request)
		if _retained.has(request.slot):
			request = _retained[request.slot].request.duplicate()
			request.deadline_min = input.deadline_min
			replacements[origin] = request.get("replacement",0)
		else:
			request.k = _level(role,_level_key(request),p,cap)
			request.family = _family(key,request.k,used,role)
		if request.family.is_empty():
			result.code = "NO_TEMPLATE"
			_slots.clear()
			return
		used[request.family] = true
		var tier := storm if role == "storm" else 0
		_slots.append({"slot":request.slot,"family":request.family,"k":request.k,"role":role,
			"guaranteed":role in ["easy","storm","rank_cap"],"urgent":false,
			"storm":tier,"training_kit":tier >= 4,"borys":tier >= 5,"request":request})
	result.code = "SEARCHING"


## Zmiana rangi przesuwa Gabinet między pozycjami 5 i 6. Zachowujemy
## źródło ziarna, nawet jeśli zmienił się indeks widoczny na liście.
func _align(pins: Dictionary, roles: Array, p: Dictionary, cap: int) -> Dictionary:
	var kept := {}
	## Widoczne karty mają pierwszeństwo, jeśli zajęły rodzinę ukrytej oferty.
	var families := {}
	for index: int in pins:
		var pin: Dictionary = pins[index]
		var slot := roles.find(pin.role) if index >= 4 else index
		if slot < 0 or slot >= roles.size():
			continue
		var request: Dictionary = pin.request
		var key := _level_key(request)
		if pin.role != roles[slot] or request.k != _level(roles[slot],key,p,cap) or families.has(request.family):
			var origin: int = request.get("origin",index)
			if replacements[origin] >= 2147483647:
				result.code = "INVALID_KEEP"
				return {}
			replacements[origin] += 1
			continue
		families[request.family] = true
		request.slot = slot
		if index != slot:
			request.origin = index
		else:
			request.erase("origin")
		kept[slot] = pin
	return kept


## Wymiana niedostępnego układu nie losuje innego poziomu wyzwania.
static func _level_key(request: Dictionary) -> String:
	var original := request.duplicate()
	original.erase("replacement")
	return VERSION+"/"+Candidate.quest_seed(original)


static func _level(role: String, key: String, profile: Dictionary, cap: int) -> int:
	if role == "storm":
		return Settlement.help_level(profile.level,profile.guild)
	return clampi(profile.level+_offset(role,key),1,cap)


static func _offset(role: String, key: String) -> int:
	match role:
		"easy": return -2
		"challenge": return 2+Maps.stream(key,"level").next_u32()%2
		"guild_bonus","office_bonus": return Maps.stream(key,"level").next_u32()%3
	return 0


static func _family(key: String, k: int, used: Dictionary, role: String) -> String:
	var pool := []
	for id: String in Maps.FAMILIES:
		var spec: Dictionary = Maps.FAMILIES[id]
		if not used.has(id) and k >= spec.get("min",1) and k <= spec.limit:
			pool.append(id)
	# Jeśli się da, daj alternatywie otwartą trasę, a zestawowi szkoleniowemu drzwi.
	if role == "alternative" and "market" in pool:
		return "market"
	if role in ["storm","easy"] and pool.size() > 1:
		pool.erase("market")
	if pool.is_empty():
		return ""
	pool.sort()
	return pool[Maps.stream(key,"family").next_u32()%pool.size()]


static func visit_state(state: Dictionary, training_kit: bool) -> Dictionary:
	if not training_kit:
		return state
	# Wytrych tylko w kopii wizyty. Nie zużywamy narzędzia właściciela.
	var visit := state.duplicate(true)
	visit.hero.kit.picks = 1
	visit.erase("goods")
	visit.goods = Profiles.Economy.stock(visit)
	visit.goods.selected = "1"
	return visit


## Jedno wywołanie sprawdza najwyżej jeden układ. Dopiero komplet trafia do wyniku.
func advance() -> void:
	if result.code != "SEARCHING":
		return
	var item: Dictionary = _slots[_pending.size()]
	if _current == null:
		_current = Candidate.new(item.request,visit_state(_state,item.training_kit))
	if _current.result.code == "SEARCHING":
		if _retained.has(item.slot):
			var pin: Dictionary = _retained[item.slot]
			_current.verify_layout(pin.attempt,pin.signature)
		else:
			_current.advance()
		attempts += 1
	var checked := _current.result
	if checked.code == "SEARCHING":
		return
	if checked.code == "INVALID_KEEP" and _restoring and _retained.has(item.slot):
		## Błędny podpis nie jest powodem do wylosowania innej mapy.
		var row: Dictionary = checked.attempts[0]
		var origin: int = item.request.get("origin",item.slot)
		if row.get("signature") == _retained[item.slot].signature and row.code != "SELECTED" \
				and replacements[origin] < 2147483647:
			replacements[origin] += 1
			item.request.replacement = replacements[origin]
			_retained.erase(item.slot)
			_current = null
			return
	if checked.code != "SELECTED":
		result.code = checked.code
		result.failed = checked.merged({"slot":item.slot},true)
		if checked.code == "RESERVE_REQUIRED":
			result.reserve = checked.reserve.merged({"storm":item.storm,"role":item.role,
				"guaranteed":item.guaranteed,"board_version":VERSION})
		_pending.clear()
		_current = null
		return
	var previous: String = _pending[1].method if item.role == "alternative" else ""
	var method := _method(checked.candidate.comparison.player.plans,item.k,previous)
	var alternative := ""
	if item.role == "alternative":
		alternative = "location" if method == previous else "method"
	var price := _price(item)
	if price.is_empty():
		result.code = "INVALID_KEEP" if _retained.has(item.slot) else "BAD_REQUEST"
		_pending.clear()
		_current = null
		return
	if _restoring:
		var old: Dictionary = _previous.get(checked.quest_seed,{})
		if old.is_empty():
			item.change = "REPLACED_CARD" if item.request.has("replacement") else "ADDED_CARD"
		elif old.price != price or old.method != method or old.storm != item.storm:
			item.change = "UPDATED_CARD"
		else:
			item.change = "KEPT_CARD"
	_pending.append(item.merged({"selection":checked,"method":method,"alternative":alternative,
		"hint":method if item.borys else "","price":price}))
	_current = null
	if _pending.size() == _slots.size():
		result.cards = _pending
		result.code = "BOARD_READY"


## Każda karta dotyczy tej samej, następnej umowy. Podgląd nie zużywa ochrony.
func _price(item: Dictionary) -> Dictionary:
	var storm: bool = item.storm >= 3
	var wallet: int = _state.profile.gold
	var price := Price.quote("theft",item.k,_state.profile.level,_state.hero.guild,"storm" if storm else "normal")
	if not price.get("reward") is Array or price.reward.size() != 3:
		return {}
	price.wallet = wallet
	price.minutes = item.request.deadline_min-_state.minute
	price.protected = _protected
	price.caught = Settlement.penalty("caught",item.k,wallet,_protected)
	price.abandoned = Settlement.penalty("waived" if storm else "abandoned",item.k,wallet,_protected)
	# Stan z chwili wyceny, przed upływem czasu i innymi operacjami na profilu.
	var reputation: int = _state.profile.reputation
	price.limited = {"loss":mini(price.caught.loss,reputation),
		"heat":mini(price.caught.heat,100-_state.profile.heat),
		"abandon":mini(price.abandoned.loss,reputation)}
	return price


## Preferuj inną metodę od zalecanej na drugiej karcie. Tylko zaliczone plany gracza.
static func _method(plans: Array, k: int, previous: String) -> String:
	var fallback := ""
	for plan: Dictionary in plans:
		if not Profiles.Access.Trials.summary([plan],k,true).threshold.met:
			continue
		if plan.method != previous:
			return plan.method
		fallback = plan.method
	return fallback


func position() -> int:
	return _pending.size()+1
