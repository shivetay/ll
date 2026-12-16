extends Sprite2D

const Motion = preload("motion.gd")


func _init() -> void:
	texture = preload("res://assets/art/m1/hero_motion.png")
	hframes = Motion.COLUMNS
	vframes = 16
	centered = false
	offset = -Motion.FEET
	scale = Vector2.ONE * 0.5
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func pose(clip: int, direction: int, seconds: float, duration := 0.0) -> void:
	frame = Motion.frame(clip, direction, Motion.phase_at(clip, seconds, duration))
