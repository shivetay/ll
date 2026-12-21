extends RefCounted

const Data = preload("res://data/city_catalogue.gd")
const City = preload("city.gd")
const World = City.World


static func origin(key: String, yard: bool) -> String:
	if key in ["history","rumour"]:
		return key + ("_yard" if yard else "_castle")
	return key


static func card(s: Dictionary, key: String, yard := false) -> Dictionary:
	return s.get("library",{}).get(origin(key,yard),{})


static func status(s: Dictionary, key: String, yard := false) -> String:
	var row := card(s,key,yard)
	if row.is_empty():
		return ""
	if row.status == "active" and row.until > 0 and s.minute >= row.until:
		return "expired"
	return row.status


static func present(s: Dictionary, name: String) -> bool:
	var hours: Array = Data.CONTACTS[name]
	return World.fits_window(s.minute,0,hours[0],hours[1])


static func next_open(s: Dictionary, name: String) -> int:
	if present(s,name):
		return s.minute
	return mini(World.MAX_MINUTE,s.minute + World.wait_until(s.minute,Data.CONTACTS[name][0]))


## Koniec blokady przypada o świcie. Hugo zaczyna dyżur później.
static func retry_window(s: Dictionary) -> Dictionary:
	if status(s,"job") != "failed":
		return {}
	var dawn: int = World.at(s.library.job.closed).day * World.DAY
	if dawn > World.MAX_MINUTE:
		return {}
	var opening := dawn + World.wait_until(dawn,Data.CONTACTS.Hugo[0])
	if opening > World.MAX_MINUTE or s.minute >= opening:
		return {}
	return {"dawn":dawn,"opening":opening}


static func archive(s: Dictionary) -> bool:
	return s.hero.trust.get("Helena",0) >= 60 or status(s,"job") == "done"


static func quote(s: Dictionary, key: String, yard: bool) -> Dictionary:
	if not City.allowed(s):
		return {}
	if key == "return":
		if status(s,"loan") != "active" or s.profile.gold > 2147483647 - Data.ITEMS.loan[0]:
			return {}
		return {"delta":Data.ITEMS.loan[0],"until":s.minute}
	if key not in Data.ITEMS:
		return {}
	var spec: Array = Data.ITEMS[key]
	var previous := status(s,key,yard)
	if previous != "" and (key not in ["job","loan"] or previous == "active" or previous == "done"):
		return {}
	if key == "job" and not retry_window(s).is_empty():
		return {}
	if s.profile.reputation < spec[2] or s.minute + spec[1] > World.MAX_MINUTE:
		return {}
	var cost: int = spec[0]
	if key in ["job","rumour"]:
		if not present(s,"Hugo" if key == "job" else "Klara"):
			return {}
		if key == "rumour":
			var rebate := mini(20,City.Economy.shop_discount(s.ranks) + City.Economy.Study.discount(s,false))
			var factor := 200 if s.profile.heat >= 50 else (110 if s.profile.heat >= 25 else 100)
			cost = (cost * (100-rebate) * factor + 9999) / 10000
	if cost > s.profile.gold:
		return {}
	return {"delta":-cost,"until":s.minute + spec[1] if spec[1] else 0}


static func apply(s: Dictionary, key: String, yard: bool) -> bool:
	var q := quote(s,key,yard)
	if q.is_empty():
		return false
	s.profile.gold += q.delta
	if key == "return":
		s.library.loan.status = "returned"
		return true
	if not s.has("library"):
		s.library = {}
	s.library[origin(key,yard)] = {"yard":yard,"at":s.minute,"until":q.until,"paid":-q.delta,"status":"active"}
	return true


## Tylko nowo rozliczona wizyta właściciela. Odczyt raportu nie wywołuje tej funkcji.
static func settle(s: Dictionary, report: Dictionary) -> void:
	if status(s,"job") != "active" or report.get("courtyard") != s.library.job.yard:
		return
	if report.get("outcome") == "SUCCESS":
		s.library.job.status = "done"
		s.profile.gold = mini(2147483647,s.profile.gold + Data.BONUS)
	elif report.get("contract") in ["DONE","FAILED"]:
		s.library.job.status = "failed"
		s.library.job.closed = s.minute


static func valid(s: Dictionary) -> bool:
	var records: Variant = s.get("library",{})
	if not records is Dictionary or (not records.is_empty() and not s.has("hero")):
		return false
	for id: Variant in records:
		var r: Variant = records[id]
		if not id is String or not r is Dictionary or not r.get("yard") is bool:
			return false
		var key: String = id.get_slice("_",0)
		if key not in Data.ITEMS or origin(key,r.yard) != id:
			return false
		var spec: Array = Data.ITEMS[key]
		if not r.get("at") is int or r.at < 0 or r.at > s.minute or not r.get("until") is int \
				or r.until != (r.at + spec[1] if spec[1] else 0) or r.until > World.MAX_MINUTE:
			return false
		if not r.get("paid") is int or (r.paid != spec[0] and (key != "rumour" or r.paid < 16 or r.paid > 40)):
			return false
		if r.get("status") == "failed" and (not r.get("closed") is int or r.closed < r.at or r.closed > s.minute or r.closed >= r.until):
			return false
		if r.get("status") != "active" and not (key == "loan" and r.get("status") == "returned") \
				and not (key == "job" and r.get("status") in ["done","failed"]):
			return false
	return true
