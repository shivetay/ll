@tool
extends RefCounted

const Lots = preload("valuables.gd")
const OWNERS = preload("res://data/contract_items.gd").OWNERS
const KINDS = preload("res://data/contract_items.gd").KINDS
const Run = preload("res://sim/time/zone_run.gd")
const World = preload("world.gd")


## Zachowana karta korzysta ze swojej generacji. Nazwa, narzędzie i czas nie
## wpływają na egzemplarz, również po ponownym otwarciu tablicy.
static func for_card(card: Dictionary, seed: int, mask := 0) -> Dictionary:
	if not KINDS.has(card.family):
		return {}
	var key := ["theft-item-1",seed,card.generation,card.role,card.family,card.quest_seed,card.signature]
	if card.get("price",{}).get("kind") == "valuables":
		var lot := Lots.automatic(card.k,Lots.room(Lots.Kit.CAPACITY,card.method)) if mask == 0 else Lots.total(card.k,mask)
		if not Lots.valid(lot,card.k):
			return {}
		key[0] = "valuables-1"
		key.append(lot.mask)
		return {"id":JSON.stringify(key).sha256_text(),"kind":KINDS[card.family],"lot":lot}
	if card.get("price",{}).get("kind") == "recovery":
		key[0] = "recovery-item-1"
		return {"id":JSON.stringify(key).sha256_text(),"kind":KINDS[card.family],
			"owner":OWNERS[card.family],"condition":"intact"}
	return {"id":JSON.stringify(key).sha256_text(),"kind":KINDS[card.family]}


## I0 jest stałym stanowiskiem na mapie. Zlecony przedmiot leży na nim
## oddzielnie od obiektu stanowiska, z którego może też korzystać NPC.
static func place(w: Dictionary, item: Dictionary) -> Dictionary:
	var map: Dictionary = w.map
	var room: Vector2i = map.target
	var ref := "%d/%d/I0" % [room.x,room.y]
	var obj: Variant = w.objects.get(ref)
	var tile: Dictionary = map.rooms[room]
	if not obj is Dictionary or obj.get("room") != room or obj.get("cell") != room*12+tile.stations[0] \
			or obj.get("type") != World.DATA.data.rooms[tile.id][tile.variant][0] \
			or item.get("kind") != KINDS.get(map.family) or not item.get("id") is String \
			or item.id.length() != 64 or not item.id.is_valid_hex_number():
		return {}
	var prize := {"id":item.id,"kind":item.kind,"ref":ref,"anchor":obj.type}
	if item.has("lot"):
		if not Lots.valid(item.lot,map.k) or item.has("owner") or item.has("condition"):
			return {}
		prize.lot = item.lot.duplicate()
	if item.has("owner") or item.has("condition"):
		if item.get("owner") != OWNERS[map.family] or item.get("condition") != "intact":
			return {}
		prize.owner = item.owner
		prize.condition = item.condition
	return prize


static func valid_target(w: Dictionary) -> bool:
	if not w.has("prize"):
		return true
	return w.prize is Dictionary and not w.prize.is_empty() and place(w,w.prize) == w.prize


static func receipt(prize: Dictionary, taken: String, extracted: String) -> Dictionary:
	var proof := prize.merged({"taken":taken,"extracted":extracted})
	if prize.has("lot") and taken == prize.id:
		proof.taken_value = prize.lot.value
	if prize.has("owner") and taken == prize.id:
		proof.taken_condition = prize.condition
		if extracted == prize.id:
			proof.handover = handover(prize,extracted,proof.taken_condition)
	return proof


## Odbiór po wyjściu jest częścią wizyty, bez osobnego losowania ani opłaty.
static func handover(prize: Dictionary, extracted: String, condition: String) -> Dictionary:
	if not prize.has("owner") or extracted != prize.id or condition != "intact" or prize.condition != condition:
		return {}
	return {"owner":prize.owner,"id":extracted,"condition":condition}


## Stary ślad nie ma identyfikatora. Przy migracji korzystamy tylko z już
## zweryfikowanych kroków i zamrożonej mapy, bez powtarzania symulacji.
static func from_steps(prize: Dictionary, run: Dictionary) -> Dictionary:
	var taken := ""
	var exited := false
	for step: Array in run.steps:
		if step[0] == "TAKE":
			taken = prize.id
		if step[0] == "EXIT":
			exited = true
	return receipt(prize,taken,taken if exited else "")


## Wywołujący sprawdził już sekwencję kroków przez Run.valid.
static func valid_receipt(family: String, report: Dictionary) -> bool:
	var item: Variant = report.get("item")
	if not item is Dictionary or item.get("kind") != KINDS.get(family) or not item.get("id") is String \
			or item.id.length() != 64 or not item.id.is_valid_hex_number() or not item.get("ref") is String \
			or not item.get("anchor") is String:
		return false
	var prize := {"id":item.id,"kind":item.kind,"ref":item.ref,"anchor":item.anchor}
	if item.has("lot"):
		if not item.lot is Dictionary or not item.lot.get("k") is int or not Lots.valid(item.lot,item.lot.k) or item.has("owner"):
			return false
		prize.lot = item.lot
	if item.has("owner"):
		if item.owner != OWNERS[family] or item.get("condition") != "intact":
			return false
		prize.owner = item.owner
		prize.condition = item.condition
	return item == from_steps(prize,report.run)


static func matches(a: Dictionary, report: Dictionary, expected_id: String) -> bool:
	if not a.get("prize") is Dictionary or not a.offer.get("item") is Dictionary \
			or not report.get("item") is Dictionary or report.get("contract") != a.id \
			or report.get("signature") != a.offer.signature or report.get("method") != a.offer.method:
		return false
	var prize: Dictionary = a.prize
	if prize.get("id") != a.offer.item.id or prize.get("kind") != a.offer.item.kind \
			or prize.kind != KINDS.get(a.offer.family):
		return false
	if not report.get("run") is Dictionary or not report.run.get("id") is String or not report.get("fatigue") is int \
			or not Run.valid(report.run,expected_id,report.method,["TIME_WINDOW","KEY_LATE","NPC_UNAVAILABLE","NO_PLAN"],1800,report.fatigue):
		return false
	var steps: Array = report.run.steps
	if steps.is_empty() or report.item != from_steps(prize,report.run):
		return false
	if report.run.code == "SUCCESS":
		return steps.back()[0] == "EXIT" and report.item.extracted == prize.id
	return steps.back()[0] == "STOP" and report.item.extracted == ""
