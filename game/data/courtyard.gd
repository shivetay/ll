extends RefCounted

## M1. Kierunek ruchu powietrza, czas w sekundach, zapach w tysięcznych.
const SAMPLE := 5
const DISTRACTION := 600
const DECAY := 20
const RANGE_CELLS := 4
const BARK := 800
const WALK := 5
const DOG_START := "east"
const GUEST_LIST := ["marta", "leon"]
const MEETING := {"host": "leon", "guest": "marta", "node": "registry"}
const PEOPLE := [
	{"id": "marta", "archetype": "maid", "role": "staff", "facing": Vector2i.LEFT,
		"blocks": [[0, "east", "work"], [40, "west", "break"], [200, "seal", "talk"], [260, "east", "work"]]},
	{"id": "leon", "archetype": "scribe", "role": "N20", "facing": Vector2i.LEFT,
		"blocks": [[0, "seal", "service"], [90, "west", "break"], [180, "seal", "service"]]},
	{"id": "ada", "archetype": "keeper", "role": "N23", "facing": Vector2i.UP,
		"blocks": [[0, "south", "check"], [90, "bell", "talk"], [150, "south", "check"]]}
]


@warning_ignore("integer_division")
static func wind(start_min: int, tick: int) -> Vector2i:
	var minute := start_min + tick / 60
	return Vector2i.RIGHT if (minute + 9) % 20 < 10 else Vector2i.LEFT
