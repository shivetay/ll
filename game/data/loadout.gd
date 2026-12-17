extends RefCounted

## Magazyn treningowego zamku M1. Narzędzie zajmuje jedno miejsce także po zużyciu.
const STOCK := {"tool": 2, "lure": 3, "sleep": 1, "rope": 2, "key": 1}
const MASS := {"tool": 2, "lure": 1, "sleep": 1, "rope": 2, "key": 1}
const CONSUMED := ["lure", "sleep", "rope"]
const SLOTS := 4
const CAPACITY := 10
const LEDGER := 3
