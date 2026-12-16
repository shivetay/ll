extends RefCounted

const Canonical = preload("canonical.gd")
const Rng = preload("res://core/rng.gd")
const DOMAINS := ["generator", "schedule", "preview", "execution", "cosmetic"]


## Klucz [wersja, domena, aktor, rodzaj testu, numer wystąpienia].
static func stream_id(key: Array) -> int:
	if key.size() != 5 or not key[0] is int or key[0] < 1 or key[1] not in DOMAINS \
			or not key[2] is String or key[2].is_empty() or not key[3] is String \
			or key[3].is_empty() or not key[4] is int or key[4] < 0:
		return -1
	## StringName przechodzi porównanie z domeną String, lecz nie należy do JSON.
	var encoded := Canonical.encode([key[0], String(key[1]), key[2], key[3], key[4]])
	if encoded.is_empty():
		return -1
	var digest := encoded.sha256_buffer()
	var id := digest[0] & 127
	for i in range(1, 8):
		id = (id << 8) | digest[i]
	return id


static func seed_bits(seed_hex: String) -> int:
	var bits := 0
	for byte in seed_hex.hex_decode():
		bits = (bits << 8) | byte
	return bits


## Ponowne otwarcie odtwarza próbki od początku zdarzenia.
static func open(seed_hex: String, key: Array) -> Rng:
	var id := stream_id(key)
	if id < 0 or RegEx.create_from_string(r"\A[0-9a-f]{16}\z").search(seed_hex) == null:
		return null
	return Rng.new(seed_bits(seed_hex), id)
