extends GutTest

const Dog = preload("res://sim/ai/scent_dog.gd")
const Profile = preload("res://data/courtyard.gd")
const ROWS := [".....", "....."]


func test_wind_reverses_at_minute_boundary_and_respects_walls() -> void:
	var dog := Dog.new(ROWS, Vector2i(4, 0))
	assert_eq(Profile.wind(960, 59), Vector2i.RIGHT)
	assert_eq(Profile.wind(960, 60), Vector2i.LEFT)
	assert_eq(Profile.wind(961, 0), Vector2i.LEFT)
	assert_false(dog.advance(4, Vector2i.ZERO, Vector2i.RIGHT))
	assert_false(dog.advance(5, Vector2i.ZERO, Vector2i.LEFT))
	assert_true(dog.advance(10, Vector2i.ZERO, Vector2i.RIGHT))
	assert_eq(dog.cell, Vector2i(3, 0))
	var blocked := Dog.new(["..#.."], Vector2i(4, 0))
	assert_false(blocked.advance(5, Vector2i.ZERO, Vector2i.RIGHT))


func test_gradient_decay_rain_and_water() -> void:
	var dog := Dog.new(ROWS, Vector2i(2, 0))
	dog.mark(Vector2i(1, 0), 0)
	dog.mark(Vector2i(3, 0), 4)
	assert_true(dog.advance(5, Vector2i(4, 1), Vector2i.ZERO))
	assert_eq(dog.cell, Vector2i(3, 0))
	assert_eq(dog.strength(Vector2i(1, 0), 60), 980)
	assert_eq(dog.strength(Vector2i(1, 0), 60, true), 960)
	assert_eq(dog.strength(Vector2i(1, 0), 3000), 0)
	dog.mark(Vector2i(3, 0), 6, true)
	assert_eq(dog.strength(Vector2i(3, 0), 6), 0)


func test_a21_suspends_only_target_for_exactly_600_seconds() -> void:
	var dog := Dog.new(ROWS, Vector2i(4, 0))
	var other := Dog.new(ROWS, dog.cell)
	dog.distract(5)
	assert_true(other.advance(5, Vector2i.ZERO, Vector2i.RIGHT))
	for tick in range(5, 605):
		assert_false(dog.advance(tick, Vector2i.ZERO, Vector2i.RIGHT))
	assert_eq(dog.cell, Vector2i(4, 0))
	assert_true(dog.advance(605, Vector2i.ZERO, Vector2i.RIGHT))
