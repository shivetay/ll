extends GutTest

const World = preload("res://sim/time/world_time.gd")


func test_midnight_dawn_and_week() -> void:
	assert_eq(World.at(1139).clock, 1439)
	assert_eq(World.at(1140).clock, 0)
	assert_eq(World.at(1140).day, 1)
	assert_eq(World.at(1439).city, "late_night")
	assert_eq(World.at(1440).city, "dawn")
	assert_eq(World.at(1440).day, 2)
	assert_eq(World.at(10079).week, 1)
	assert_eq(World.at(10080).week, 2)
	assert_eq(World.at(10080).day, 8)
	assert_eq(World.at(120).light, "day")
	assert_eq(World.at(120).city, "dawn")
	assert_eq(World.at(720).city, "evening")
	assert_eq(World.at(720).light, "day")
	assert_eq(World.at(960).city, "night")


func test_wait_window_and_deadlines() -> void:
	assert_eq(World.wait_until(960, 1260), 0)
	assert_eq(World.wait_until(960, 1260, true), 1440)
	assert_eq(World.wait_until(1139, 0), 1)
	assert_true(World.fits_window(960, 28799, 1200, 300))
	assert_false(World.fits_window(960, 28800, 1200, 300))
	assert_true(World.fits_window(1140, 1, 1200, 300))
	assert_false(World.fits_window(1440, 1, 1200, 300))
	for delta in [-1, 0, 1]:
		assert_eq(World.fits_block(960, 960, 90, 2400 + delta), delta >= 0)
	assert_false(World.fits_block(960, 1680, 1, 2400, true))


func test_intermediate_dawns_and_simultaneous_contracts() -> void:
	var events := World.timeline(8590, 10080, {"b": 10080, "a": 10080, "c": 9000}, ["a"])
	assert_eq_deep(events, [
		[8640, "day", ""], [8640, "open", ""], [9000, "expiry", "c"],
		[10080, "goal", "a"], [10080, "expiry", "b"], [10080, "day", ""],
		[10080, "week", ""], [10080, "open", ""],
	])


func test_recurring_city_events_and_midnight() -> void:
	assert_eq(World.city_events(6 * 1440 + 420), ["festival"])
	assert_eq(World.city_events(6 * 1440 + 960), [])
	assert_eq(World.city_events(11 * 1440 + 1140), ["masquerade"])
	assert_eq(World.city_events(11 * 1440 + 1260), [])
	assert_eq(World.city_events(29 * 1440 + 720), ["auction", "founder"])
	assert_eq(World.city_events(30 * 1440), [])


func test_founder_day_window_closes_at_the_next_dawn() -> void:
	var start := 29 * 1440
	assert_has(World.city_events(start), "founder")
	assert_true(World.fits_window(start, 86399, 300, 300))
	assert_false(World.fits_window(start, 86400, 300, 300))
	assert_true(World.fits_window(start + 1439, 59, 300, 300))
	assert_false(World.fits_window(start + 1439, 60, 300, 300))
	assert_false(World.fits_window(start, 1, 1200, 300))
