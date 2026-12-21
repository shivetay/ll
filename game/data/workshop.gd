extends RefCounted

## Ceny w złocie. Dwa podstawowe schematy ręczne dostępne przy stole I.
const MATERIALS := {"copper": 8, "steel": 14}
const RECIPES := {
	"pick": {"material":"copper", "fee":2, "price":12, "bonus":1},
	"fine": {"material":"steel", "fee":6, "price":32, "bonus":3},
}
const DRILLS := ["A08","A11","A03","A06","A07","A09","A14"]
const SESSION_MS := 900000
const LIMIT := 3
const WEAR := 5
const MAX_STOCK := 40
