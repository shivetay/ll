extends SceneTree

## Offline: model stawowy w osiach X (w bok), Y (wysokość), Z (przód).
## Elipsoidy i odcinki w buforze głębi, dwa źródła światła, stała kamera.
const Motion = preload("res://ui/castle/motion.gd")
const CLOTH := Color("51443d")
const HOOD := Color("38414b")
const LEATHER := Color("69432d")
const BOOT := Color("392821")
const SKIN := Color("b67853")
const BRASS := Color("dd9c50")
const SCARF := Color("873c2d")
var image: Image
var depth := PackedFloat32Array()
var angle := 0.0


func _initialize() -> void:
	var atlas := Image.create(1280, 1536, false, Image.FORMAT_RGBA8)
	depth.resize(64 * 96)
	for clip in Motion.CLIPS.size():
		for direction in 4:
			for phase in Motion.COUNT[clip]:
				image = Image.create(64, 96, false, Image.FORMAT_RGBA8)
				depth.fill(-100.0)
				var index := Motion.frame(clip, direction, phase)
				_pose(Motion.CLIPS[clip], direction, phase, Motion.COUNT[clip])
				var coords := Vector2i(index % Motion.COLUMNS, index / Motion.COLUMNS)
				atlas.blit_rect(image, Rect2i(0, 0, 64, 96), coords * Motion.CELL)
	quit(atlas.save_png("res://assets/art/m1/hero_motion.png"))


func _oval(p: Vector3, width: float, height: float, base: Color) -> void:
	var v := p.rotated(Vector3.UP, angle)
	var cx := 32.0 + v.x
	var cy := 94.0 - v.y
	for y in range(maxi(0, floori(cy - height)), mini(95, ceili(cy + height))):
		for x in range(maxi(0, floori(cx - width)), mini(64, ceili(cx + width))):
			var u := (x + 0.5 - cx) / width
			var w := (y + 0.5 - cy) / height
			var sq := 1.0 - u * u - w * w
			if sq <= 0:
				continue
			var n := sqrt(sq)
			var z := v.z + n * width
			var k := y * 64 + x
			if z < depth[k]:
				continue
			depth[k] = z
			var light := 0.35 + 0.64 * n + 0.42 * u - 0.38 * w
			var rim := maxf(-u - 0.53, 0.0)
			var grain := posmod(17 * x + 13 * y + x * y, 11) * 0.014
			var color := base * (light + grain) + Color(0.35, 0.58, 0.84) * rim
			color += Color(0.24, 0.115, 0.025) * maxf(u - w - 0.54, 0.0)
			color.a = 1
			image.set_pixel(x, y, color)


func _limb(a: Vector3, b: Vector3, r: float, tip: float, color: Color) -> void:
	var steps := maxi(1, ceili(a.distance_to(b) / 1.7))
	for i in steps + 1:
		var t := float(i) / steps
		var radius := lerpf(r, tip, t)
		_oval(a.lerp(b, t), radius, radius, color)


func _pose(clip: String, direction: int, phase: int, count: int) -> void:
	var t := float(phase) / count
	var beat := cos(t * TAU)
	var arc := sin(PI * phase / (count - 1)) if clip not in ["walk", "sneak", "idle"] else 0.0
	var walking := clip in ["walk", "sneak", "exit"]
	var stride := (8.5 if clip == "sneak" else 12.0) if walking else 0.0
	var bend := 0.0
	var lean := 0.0
	var reach := 0.0
	var raise := 0.0
	var turn := 0.0
	match clip:
		"sneak":
			bend = 8.0
			lean = 6.0
		"reach":
			reach = arc * 17.0
			raise = arc * 13.0
			lean = arc * 4.0
		"turn":
			turn = phase / 3.0
		"crouch":
			bend = 17 * arc
			lean = 6 * arc
		"inspect":
			lean = 10 * arc
			bend = 4 * arc
			reach = 12 * arc
			raise = 14 * arc
		"read":
			raise = 18 * arc
			reach = 13 * arc
		"pack":
			bend = 9 * arc
			lean = 7 * arc
			reach = 10 * arc
		"talk":
			raise = 15 * arc
			reach = 10 * arc
		"exit":
			lean = 4 * t
			reach = 12 * arc
			raise = 10 * arc
		"interrupt":
			lean = -6 * t
			bend = phase * 3.0
			raise = 12 * t
			reach = 11 * t
	angle = -PI * 0.5 * (direction + turn)
	var hip := Vector3(0, 42 - bend - (absf(beat) * 2 if walking else 0.0), 0)
	var chest := hip + Vector3(0, 21 - absf(lean) * 0.32 + (beat if clip == "idle" else 0.0), lean)
	for side: int in [-1, 1]:
		var lift := maxf(0, sin(t * TAU) * side) * 6 if walking else 0.0
		var ankle := Vector3(side * 5, 5 + lift, side * (stride * beat + 1))
		var thigh := hip + Vector3(side * 4, 0, 0)
		var knee := (thigh + ankle) / 2 + Vector3(side * bend * 0.17, 0, 2 + bend * 0.63 + lift)
		_limb(thigh, knee, 5.2, 4, CLOTH)
		_limb(knee, ankle, 4, 3, BOOT)
		_oval(knee + Vector3.DOWN * 3, 4.6, 2, LEATHER)
		_oval(ankle + Vector3(0, -1.5, 2.4), 4.6, 3.6, LEATHER)
		_oval(ankle + Vector3(0, -3.1, 2.4), 4.8, 1.9, BOOT)
	_limb(hip, chest, 8, 10.1, CLOTH)
	_oval(hip, 10, 7, LEATHER)
	_oval(hip + Vector3.UP * 5, 10.3, 3.4, BOOT)
	_oval(hip + Vector3(0, 5, 10), 2.5, 2, BRASS)
	_limb(chest + Vector3(-7, 5, 7), hip + Vector3(7, 5, 9), 2, 2, LEATHER)
	_oval(hip + Vector3(9, 0, 3), 5, 6, LEATHER)
	_oval(hip + Vector3(10, 1, 7), 1.2, 1.5, BRASS)
	var sway := cos((phase - 1.0) * TAU / count) * (1.0 if walking else 0.3)
	for fold in range(-2, 3):
		var hem := hip + Vector3(fold * 5 + sway * 1.8, -14 + abs(fold) * 2 + sway,
			-14 - stride * 0.47 + sway * 3 + abs(fold) * 2)
		_limb(chest + Vector3(fold * 3, 2, -6), hem, 6.5, 2.8, HOOD.darkened(0.09 * (fold + 2)))
		_limb(hem, hem + Vector3(-1, -3 - posmod(fold, 3), -1), 2.8, 0.7, HOOD.darkened(0.25))
	for side: int in [-1, 1]:
		var shoulder := chest + Vector3(side * 9, 0, 0)
		var gesture := 1.0 if side == 1 or clip in ["read", "pack", "interrupt"] else 0.2
		var hand := shoulder + Vector3(side * (1 - 6 * arc * gesture), -25 + raise * gesture,
			3 - side * stride * beat * 0.78 + reach * gesture)
		if clip == "pack":
			hand = hand.lerp(hip + Vector3(9, 3 + 3 * beat, 7), arc)
		var elbow := (shoulder + hand) / 2 + Vector3(side * 2, -raise * 0.25, -3)
		_limb(shoulder, elbow, 4.8, 3.6, CLOTH)
		_oval(shoulder, 5.5, 5.4, HOOD)
		_limb(elbow, hand, 3.4, 2.5, LEATHER)
		_oval(hand, 3, 3.8, BOOT)
		if side == 1 and clip == "read" and arc > 0.3:
			_limb(hand, hand + Vector3(-9, 0, 0), 2, 2, Color("d6bb87"))
	var head := chest + Vector3(0, 14 - absf(lean) * 0.25, 1 + lean * 0.4)
	_oval(head, 8.6, 10.2, HOOD)
	_limb(head + Vector3(0, 3, -2), head + Vector3(0, -6, -10), 7.1, 3.4, HOOD)
	for side: int in [-1, 1]:
		_limb(head + Vector3(side * 6, 3, 5), head + Vector3(side * 8, -9, 0),
			2.9, 3.2, HOOD.darkened(0.25))
	_oval(head + Vector3(0, -1, 5), 6.4, 8, BOOT)
	_oval(head + Vector3(0, -1, 7), 5.4, 6, SKIN)
	_oval(head + Vector3(0, -4, 8), 4.7, 4, Color("503225"))
	_oval(head + Vector3(0, -1, 12), 1.3, 1.8, SKIN)
	for side: int in [-1, 1]:
		_oval(head + Vector3(side * 2.4, 0.7, 11.6), 1.5, 0.9, BOOT)
	_oval(head + Vector3(0, 5.2, 5), 7.7, 4.3, HOOD)
	_limb(head + Vector3(0, 5, 8), head + Vector3(0, 3.4, 13), 4, 1.2, HOOD)
	for side: int in [-1, 1]:
		_limb(head + Vector3(0, 3.5, 12), head + Vector3(side * 6, 1.8, 7),
			1.3, 2.2, HOOD.darkened(0.25))
		_limb(chest + Vector3(side * 6, 3, -2), chest + Vector3(side * 12, -6, -2),
			5, 3.2, HOOD)
	_oval(chest + Vector3(0, 5, 2), 9.8, 4.4, SCARF)
	_limb(chest + Vector3(0, 5, 8), chest + Vector3(5, -4, 10), 3.2, 1.6, SCARF)
