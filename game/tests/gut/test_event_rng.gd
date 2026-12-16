extends GutTest

const Streams = preload("res://sim/event_rng.gd")
const Canonical = preload("res://sim/canonical.gd")


func test_stream_key_and_reference_samples() -> void:
	var key := [1, "execution", "g1", "notice", 0]
	assert_eq(Streams.stream_id(key), 3524477809423028294)
	var stream := Streams.open("000000000000002a", key)
	for sample in [3649199032, 3292534285, 1281225858, 1683401326]:
		assert_eq(stream.next_u32(), sample)
	var replay := Streams.open("000000000000002a", key)
	for domain in ["generator", "schedule", "preview", "cosmetic"]:
		var other := [1, domain, "g1", "notice", 0]
		assert_ne(Streams.stream_id(other), Streams.stream_id(key))
		Streams.open("000000000000002a", other).next_u32()
	assert_eq(replay.next_u32(), 3649199032)
	assert_ne(Streams.stream_id([1, "execution", "g1", "notice", 1]), Streams.stream_id(key))
	assert_eq(Streams.seed_bits("ffffffffffffffff"), -1)
	assert_null(Streams.open("42", key))


func test_canonical_json() -> void:
	assert_eq(Canonical.encode({"ż": 1, "a": ["\n\t", "a\"\\", true, null]}),
		'{"a":["\\u000a\\u0009","a\\"\\\\",true,null],"ż":1}')
	assert_eq(Canonical.encode({"x": 0.5}), "")
	assert_eq(Canonical.encode({1: true}), "")


func test_string_name_domain_uses_the_same_canonical_key() -> void:
	var execution := [1, &"execution", "g1", "notice", 0]
	var preview := [1, &"preview", "g2", "notice", 1]
	assert_eq(Streams.stream_id(execution), 3524477809423028294)
	assert_ne(Streams.stream_id(execution), Streams.stream_id(preview))
	assert_eq(Streams.stream_id(preview), Streams.stream_id([1, "preview", "g2", "notice", 1]))
	assert_eq(typeof(execution[1]), TYPE_STRING_NAME)
	assert_eq(Streams.stream_id([1, &"unknown", "g1", "notice", 0]), -1)
