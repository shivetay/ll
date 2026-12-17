extends RefCounted

## Profil zamku M1 v1. Kolejno warianty, wymagany punkt, sekundy, hałas ×1000,
## fizyczność, baza w setnych pp, zasób, liczba. Pusty punkt oznacza dowolne miejsce.
const ROWS := {
	"A01": [["shift", "limit", "clock"], "", 0, 0, false, 0, "", 0],
	"A02": [["30s", "60s", "120s", "shift"], "west", 30, 50, false, 0, "", 0],
	"A03": [[], "", 0, 50, true, 6500, "", 0],
	"A04": [["lure"], "", 6, 600, true, 0, "lure", 1],
	"A05": [["sleep"], "bell", 30, 50, false, 0, "sleep", 1],
	"A06": [["offer"], "bell", 60, 0, false, 5000, "gold", 20],
	"A07": [["stun"], "bell", 12, 150, true, 5000, "", 0],
	"A08": [["key", "force", "pick"], "seal", 120, 0, true, 6000, "tool", 1],
	"A09": [["rope"], "south", 120, 100, true, 6500, "rope", 1],
	"A10": [["torch"], "bell", 12, 50, true, 0, "", 0],
	"A11": [["wire"], "south", 60, 50, true, 5500, "tool", 1],
	"A12": [["bypass"], "south", 0, 100, true, 0, "", 0],
	"A13": [["ledger"], "book", 30, 50, true, 0, "slot", 1],
	"A14": [["gate", "canal", "vertical"], "east", 30, 100, true, 6500, "", 0],
}
const KIT := {"lure": 1, "sleep": 1, "tool": 2, "rope": 1, "slot": 4,
	"mass": 0, "capacity": 10, "key": 1, "lock": 1, "gold": 0}
