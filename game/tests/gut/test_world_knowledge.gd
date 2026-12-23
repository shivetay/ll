extends GutTest

const World = preload("res://sim/maps/world.gd")
const Maps = preload("res://sim/maps/generator.gd")


func test_player_has_no_hidden_door_or_schedule_before_scouting() -> void:
	var w := World.populate(Maps.new().build("market",1,41),1)
	var initial := World.player(w,0)
	var other := w.duplicate(true)
	other.map.rooms[w.map.hidden].ports = "----"
	other.staff.clear()
	assert_eq_deep(initial,World.player(other,0))
	assert_false(initial.has("signature"))
	assert_false(initial.has("routes"))
	assert_false(initial.entries.has(w.map.hidden))
	assert_true(initial.staff.is_empty())
	var proof := World.scout(w)
	assert_eq_deep(initial,World.player(w,720))
	assert_eq_deep(initial,World.player(w,719,proof))
	var scouted := World.player(w,720,proof)
	assert_true(scouted.entries.has(w.map.hidden))
	assert_false(scouted.staff.is_empty())
	var tomorrow := World.populate(w.map,2)
	var remaining := World.player(tomorrow,1440,proof)
	assert_true(remaining.entries.has(w.map.hidden))
	assert_true(remaining.staff.is_empty())
	assert_eq_deep(initial,World.player(tomorrow,2160,proof))


func test_editor_modes_filter_data_and_preserve_layout() -> void:
	var screen: Variant = add_child_autofree(preload("res://addons/ll_levels/workspace.gd").new())
	screen.show_maps()
	var panel: Variant = screen.maps
	assert_eq(panel.family.item_count,12)
	for i in 12:
		panel.family.select(i)
		panel.generate()
		assert_false(panel.world.is_empty())
		var signature: String = panel.world.signature
		panel.mode.select(1)
		panel.refresh_view()
		assert_false(panel.route.visible)
		assert_false(panel.plan.world.has("rooms"))
		assert_false(panel.status.text.contains(signature.left(16)))
		panel.mode.select(2)
		panel.refresh_view()
		assert_eq(panel.plan.world.entries.size(),panel.world.entries.size())
		assert_eq(panel.plan.world.staff.size(),1)
		panel.mode.select(0)
		panel.refresh_view()
		assert_eq(panel.plan.world.signature,signature)
		await get_tree().process_frame
