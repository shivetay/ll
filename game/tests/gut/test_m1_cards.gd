extends GutTest

const Card = preload("res://ui/art/action_card.gd")
const Icons = preload("res://ui/art/icons.gd")


func test_unknown_removes_previous_content_and_blocked_explains_why() -> void:
	var icons := Icons.new()
	var card := Card.new()
	add_child_autofree(card)
	card.present("A13", icons.get_icon("A13"), Card.BLOCKED, "ART_FULL")
	assert_true(card.disabled)
	assert_true(card.text.contains(tr("ART_FULL")))
	card.present("A13", icons.get_icon("A13"), Card.UNKNOWN)
	assert_true(card.disabled)
	assert_false(card.text.contains("A13"))
	assert_null(card.icon)
	assert_eq(card.text, tr("ART_UNKNOWN"))
	card.present("A01", icons.get_icon("A01"), Card.NORMAL)
	assert_false(card.disabled)
	assert_eq(card.text, "A01")
	assert_same(card.icon, icons.get_icon("A01"))


func test_selected_conflict_keeps_both_markers_until_reused() -> void:
	var card := Card.new()
	add_child_autofree(card)
	card.present("3", null, Card.CONFLICT, "", true)
	assert_eq(card._state, Card.CONFLICT)
	assert_true(card._selected)
	card.present("4", null, Card.UNKNOWN)
	assert_false(card._selected)
