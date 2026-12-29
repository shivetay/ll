extends RefCounted

const Player = preload("player.gd")
const K1 := [65,42,8]

## Stałe scenariusze nie korzystają z puli ochrony generatora.
static func protected_offer(random_offer: bool, accepted_before: int) -> bool:
	return random_offer and accepted_before in range(3)


## Poziom dla generatora LL-041. Obie stałe mapy M1 rozliczamy według K1.
static func help_level(level: int, guild: int) -> int:
	return mini(Player.OFFER[guild],maxi(1,level-3))


## Stawka karty zawiera już typ umowy. Jedno zaokrąglenie po wszystkich premiach.
static func prize(base: Array, low: bool, bags: int, first: bool, scout: bool, clean: bool, storm := false) -> Array:
	var factor := 60 + 20 * bags + 10 * int(clean)
	var regular := mini(150,factor + 10 * int(first))
	var xp := mini(150,factor + 15 * int(first) + 10 * int(scout))
	var money: int = base[0] * regular * (60 if low else 100) * (90 if storm else 100)
	return [(money + 500000) / 1000000,
		(base[1] * xp * (50 if low else 100) + 5000) / 10000,
		(base[2] * regular * (50 if low else 100) + 5000) / 10000]


static func penalty(reason: String, k: int, wallet: int, protected: bool) -> Dictionary:
	var scale := 50 if protected else 100
	var rates: Array = {"caught":[50,20],"retry":[0,5],"escape":[25,5],"expired":[35,5],
		"abandoned":[35,0],"breach":[40,10]}.get(reason,[0,0])
	var fine := mini(50 * (40 + 25*k),15 * wallet) * scale / 10000 if reason == "caught" else 0
	return {"fine":fine,"heat":(rates[1]*scale+50)/100,"risk":30*scale/100 if reason == "caught" else 0,
		"loss":((6 + 2*k)*rates[0]*scale + 5000)/10000}


static func _balances(s: Dictionary) -> Array:
	var p: Dictionary = s.profile
	return [p.gold,p.xp,p.reputation,p.heat]


static func _confiscate(s: Dictionary, r: Dictionary, roll: int, risk: int) -> String:
	if roll >= risk or not s.has("goods"):
		return ""
	## M1 dopuszcza tylko jeden własny wytrych. Narzędzia scenariusza są pożyczone.
	var pick: String = r.get("player",{}).get("gear",{}).get("pick","")
	var g: Dictionary = s.goods
	if not g.tools.has(pick) or Player.Economy.last_usable(g,pick):
		return ""
	g.tools.erase(pick)
	if g.selected == pick:
		g.selected = ""
	s.hero.kit.picks = g.tools.size()
	return pick


static func _book(s: Dictionary) -> Dictionary:
	if not s.has("billing"):
		s.billing = {"entries":{},"losses":0,"minutes":0}
	return s.billing


static func activity(s: Dictionary, minutes: int) -> int:
	var book := _book(s)
	book.minutes += minutes
	var decay: int = book.minutes / 1440 * 3
	book.minutes %= 1440
	return decay


## Księga należy do profilu. Kwoty w kit są już po zwrocie w portfelu scenariusza.
static func visit(s: Dictionary, r: Dictionary) -> bool:
	var id: String = r.visit_id
	var book := _book(s)
	if book.entries.has(id) or s.hero.awards.has(id):
		return false
	var k4 := r.has("stage")
	var storm: bool = not k4 and r.player.get("storm",0) >= 3
	var done: bool = r.contract == "DONE"
	var active: bool = r.contract == "ACTIVE"
	var k: int = s.contract.terms.k if k4 else 1
	var level: int = s.contract.level if k4 else r.player.billing.level
	var base: Array = s.contract.terms.base if k4 else K1
	var reason := "stage"
	var bags := 0
	var award := [0,0,0]
	if r.code == "CAUGHT":
		reason = "caught"
	elif done:
		reason = "done"
		var first: bool = s.k4.history[0].code == "SUCCESS" if k4 else r.number == 1
		var scout: bool = s.contract.scout >= 0 if k4 else r.player.billing.scouted
		var clean: bool = k4 and r.vigilance < 25 and s.contract.receipt == s.contract.key
		bags = 1 if r.outcome == "PARTIAL" else 2
		if k4 and r.seal:
			bags += 1
		award = prize(base,k <= level-4,bags,first,scout,clean,storm)
	elif not active:
		reason = "escape"
	elif not k4:
		reason = "retry"
	if r.contract == "FAILED" and k4:
		award[1] = base[1] * r.weight / 400
	var decay := activity(s,1440)
	if not k4 and r.number == 1 and r.player.billing.scouted:
		## Zamiary v1 zapisywały tylko flagę. Premia XP pozostaje jednorazowa.
		decay += activity(s,r.player.billing.get("scout_minutes",720))
	_post(s,id,reason,k,award,decay + (8 if bags >= 2 else 0),r,bags)
	if done:
		s.hero.awards[id] = true
		book.losses = 0
	elif not active:
		book.losses += 1
	var entry: Dictionary = book.entries[id]
	if storm:
		entry.storm = true
	if not active and not done:
		entry.losses = book.losses
	return true


static func _post(s: Dictionary, id: String, reason: String, k: int, award: Array, decay: int, r: Dictionary, bags := 0, protected := false) -> void:
	var before := _balances(s)
	var cost := penalty(reason,k,s.profile.gold,protected)
	var roll := id.sha256_text().left(8).hex_to_int() % 100 if reason == "caught" else -1
	var lost := _confiscate(s,r,roll,cost.risk) if roll >= 0 else ""
	Player.reward(s,award[1],award[2]-cost.loss,award[0]-cost.fine)
	s.profile.heat = clampi(s.profile.heat + cost.heat - decay,0,100)
	var loot := "none"
	if r.get("effects",{}).has("ledger") and r.get("stage","") != "signature":
		loot = "delivered" if reason == "done" else "lost"
	elif r.get("effects",{}).has("signature"):
		loot = "proof"
	s.billing.entries[id] = {"before":before,"after":_balances(s),"reason":reason,
		"bags":bags,"fine":cost.fine,"roll":roll,"lost":lost,"loot":loot}


static func close_offer(s: Dictionary, active: Dictionary, expired: bool) -> void:
	var storm: bool = active.offer.storm > 0
	var reason := "expired" if expired else ("waived" if storm else "abandoned")
	_post(s,active.id,reason,active.offer.k,[0,0,0],0,{},0,active.protected)
	s.billing.entries[active.id].storm = storm


static func abandon(s: Dictionary, visit_id: String) -> bool:
	var id := visit_id + "/abandoned"
	var entries: Dictionary = s.get("billing",{}).get("entries",{})
	if not entries.has(visit_id) or entries.has(id) or entries[visit_id].reason not in ["retry","caught"]:
		return false
	_post(s,id,"waived" if entries[visit_id].get("storm",false) else "abandoned",1,[0,0,0],0,{})
	return true


## Tylko przejście z aktywnej umowy. Nie przeliczaj archiwalnych zakończeń.
static func close(s: Dictionary) -> void:
	var c: Dictionary = s.contract
	if c.status not in ["expired","abandoned"] or _book(s).entries.has(c.id):
		return
	var xp := 0
	if c.status == "expired" and not s.get("k4",{}).get("history",[]).is_empty():
		s.billing.losses += 1
		xp = c.terms.base[1] * Player.Contract.weight(c) / 400
	_post(s,c.id,c.status,c.terms.k,[0,xp,0],0,{})
	if c.status == "expired" and not s.get("k4",{}).get("history",[]).is_empty():
		s.billing.entries[c.id].losses = s.billing.losses


static func valid(s: Dictionary) -> bool:
	if not s.has("billing"):
		return true
	var b: Variant = s.billing
	if not s.has("hero") or not b is Dictionary or not b.get("entries") is Dictionary \
			or not b.get("losses") is int or b.losses < 0 or not b.get("minutes") is int or b.minutes not in range(1440):
		return false
	for id: Variant in b.entries:
		var e: Variant = b.entries[id]
		if not id is String or id == "" or not e is Dictionary or not e.get("fine") is int or e.fine < 0 \
				or not e.get("storm",false) is bool or not e.get("losses",0) is int or e.get("losses",0) < 0 \
				or not e.get("hugo",0) is int or e.get("hugo",0) < 0 \
				or not e.get("bags") is int or e.bags not in range(4) or not e.get("roll") is int or e.roll < -1 or e.roll >= 100 or not e.get("lost") is String \
				or e.get("loot") not in ["none","delivered","lost","proof"] \
				or e.get("reason") not in ["caught","stage","done","retry","escape","expired","abandoned","waived"]:
			return false
		for field in ["before","after"]:
			if not e.get(field) is Array or e[field].size() != 4:
				return false
			for value in e[field]:
				if not value is int or value < 0:
					return false
			if e[field][3] > 100:
				return false
	return true
