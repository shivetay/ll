extends GutTest

const Notes = preload("res://sim/recon/fact_book.gd")


func test_source_and_confidence_are_independent() -> void:
	var book := Notes.new()
	book.add("f1", "desk", "client", 500, 960, 2400)
	book.add("f2", "bell", "rumour", 1000, 960, 1200)
	assert_eq(book.status("f1", 960), "confirmed")
	assert_eq(book.status("f2", 960), "rumour")
	assert_eq(book.status("missing", 960), "unknown")
	assert_eq(book.status("f2", 959), "unknown")
	assert_eq(book.status("f2", 1199), "rumour")
	assert_eq(book.status("f2", 1200), "expired")
	assert_eq(book.entries(1200).size(), 2)
	assert_eq(book.entries(959), [])
	assert_true(book.covers("f1", 2399 * 60, 2400 * 60))
	assert_false(book.covers("f1", 2399 * 60, 2400 * 60 + 1))
	assert_false(book.covers("f1", 2400 * 60, 2400 * 60))


func test_library_bonus_once_even_after_resume_and_hard_limits() -> void:
	var book := Notes.new()
	book.add("f", "bell", "rumour", 500, 960, 1200)
	book.add("limited", "desk", "client", 1000, 960, 1200, 1250)
	book.add("old", "desk", "client", 1000, 960, 1000)
	book.add("instance", "desk", "client", 1000, 960, 2000)
	book.extend_library(1000, 3000)
	var saved := book.snapshot()
	var restored := Notes.new()
	restored.resume(saved)
	restored.extend_library(1100, 3000)
	assert_eq_deep(restored.snapshot(), saved)
	assert_eq(restored.status("f", 2639), "rumour")
	assert_eq(restored.status("f", 2640), "expired")
	assert_eq(restored.status("limited", 1250), "expired")
	assert_eq(restored.status("old", 1000), "expired")
	assert_eq(restored.status("instance", 3000), "expired")
	saved.clear()
	assert_eq(restored.status("f", 2000), "rumour")
