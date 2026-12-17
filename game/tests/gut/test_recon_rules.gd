extends GutTest

const Recon = preload("res://sim/recon/recon.gd")


func test_quote_rounds_once_and_observes_heat_and_discount_caps() -> void:
	assert_eq(Recon.price(10, 2, 50, 2), 94)
	assert_eq(Recon.price(1, 1, 0, 0), 7)
	assert_eq(Recon.price(1, 3, 0, 0), 21)
	assert_eq(Recon.price(1, 2, 49, 0), 16)
	assert_eq(Recon.price(1, 2, 50, 0), 28)
	assert_eq(Recon.price(1, 2, 75, 12, true), 15)


func test_duplicate_origins_never_refresh_or_confirm_a_rumour() -> void:
	var book := Recon.initial(960, 3840)
	var original: Dictionary = book.notes.back()
	var copy := original.duplicate(true)
	copy.source = "TAVERN"
	copy.until = 3840
	Recon.record(book, copy)
	assert_eq(book.notes.back().until, original.until)
	assert_eq(Recon.status(book, "wire", 960), "RUMOUR")
	copy.origin = "other"
	Recon.record(book, copy)
	assert_eq(Recon.status(book, "wire", 960), "AGREE")
	copy.origin = "third"
	copy.value = "SOUTH"
	Recon.record(book, copy)
	assert_eq(Recon.status(book, "wire", 960), "DISPUTE")
	copy.origin = "register"
	copy.proof = true
	Recon.record(book, copy)
	assert_eq(Recon.status(book, "wire", 960), "PROOF")
	assert_eq(Recon.status(book, "wire", 3840), "EXPIRED")


func test_scout_reserves_return_and_checks_half_open_event() -> void:
	assert_true(Recon.fits(1680, 3840))
	assert_false(Recon.fits(1681, 3840))
	assert_false(Recon.seen(10, 40, 40, 60))
	assert_false(Recon.seen(26, 55, 10, 40))
	assert_true(Recon.seen(25, 55, 10, 40))


func test_observation_order_duration_and_return_fit() -> void:
	assert_eq(Recon.itinerary(["book", "bell"], 120, 45),
		[{"site": "book", "start": 150, "end": 195}, {"site": "bell", "start": 225, "end": 270}])
	assert_eq(Recon.itinerary(["south", "south"], 0, 60), [])
	assert_eq(Recon.itinerary(["hidden"], 0, 60), [])
	assert_eq(Recon.itinerary(["book"], 0, 35), [])
	assert_eq(Recon.itinerary(["book", "bell", "south"], 75, 180), [])
	assert_eq(Recon.itinerary(["book", "bell", "south"], 60, 180).size(), 3)


func test_wait_cannot_wrap_the_clock() -> void:
	assert_eq(Recon.itinerary(["south"], 9223372036854775800, 60), [])
	assert_eq(Recon.itinerary(["south"], 630, 30).size(), 1)
	assert_eq(Recon.itinerary(["south"], 645, 30), [])
