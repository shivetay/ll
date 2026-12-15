extends GutTest

const Rng = preload("res://core/rng.gd")


func test_streams_are_independent() -> void:
	var first := Rng.new(42, 54)
	var other := Rng.new(42, 55)
	var reference := Rng.new(42, 54)
	assert_ne(other.next_u32(), 0xa15c02b7)
	for index in range(16):
		other.next_u32()
		assert_eq(first.next_u32(), reference.next_u32(), "Próbka %d" % index)
