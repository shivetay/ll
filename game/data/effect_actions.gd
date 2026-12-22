extends RefCounted

## Scenariusze LL-039 poza publicznym katalogiem A01–A14.
const ROWS := {
	"A19":{"seconds":60,"noise":0},
	"A20":{"seconds":6,"noise":50},
	"A21":{"seconds":6,"noise":0},
}
## Bazowe dawki z tabeli laboratorium. Czas w sekundach, premia w setnych procenta.
const POTIONS := {
	"dragon":{"id":157,"seconds":600},
	"tonic":{"id":145,"seconds":900,"bonus":1500},
	"bear":{"id":148,"seconds":900,"capacity":1},
}
const BAN_MINUTES := 4320
const MASS := 1
