extends GutTest

const Motion = preload("res://ui/castle/motion.gd")
const Actor = preload("res://ui/castle/actor.gd")


func test_all_frames_fit_and_turn_keeps_foot_anchor() -> void:
	var actor := Actor.new()
	add_child_autofree(actor)
	var sheet := actor.texture.get_image()
	var index := 0
	assert_eq(Motion.CLIPS.size(), 12)
	for clip in Motion.CLIPS.size():
		for direction in 4:
			var poses := {}
			for phase in Motion.COUNT[clip]:
				assert_eq(Motion.frame(clip, direction, phase), index)
				var origin := Vector2i(index % 20, index / 20) * Motion.CELL
				var pixels := sheet.get_region(Rect2i(origin, Motion.CELL))
				var bounds := pixels.get_used_rect()
				assert_true(bounds.has_area())
				assert_eq(bounds.end.y, 94, "%d/%d/%d" % [clip, direction, phase])
				assert_gt(bounds.position.x, 0)
				assert_lt(bounds.end.x, Motion.CELL.x)
				poses[pixels.get_data().hex_encode()] = true
				index += 1
			assert_gt(poses.size(), 1, Motion.CLIPS[clip])
			actor.pose(clip, direction, 0)
			assert_eq(actor.offset * actor.scale, Vector2(-16, -47))
	assert_eq(index, 316)


func test_contact_and_end_frames_are_stable_after_seek() -> void:
	assert_eq(Motion.phase_at(1, 0.5), 4)
	assert_eq(Motion.phase_at(2, 0.5), 3)
	assert_eq(Motion.phase_at(3, 0.25, 0.5), 4)
	assert_true(Motion.phase_at(3, 5, 10) in [3, 4])
	assert_eq(Motion.phase_at(3, 10, 10), 7)
	assert_eq(Motion.phase_at(11, 20), 2)
