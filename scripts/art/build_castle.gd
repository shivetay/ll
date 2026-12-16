extends SceneTree

const SIZE := 16
var atlas := Image.create(128, 64, false, Image.FORMAT_RGBA8)
var offset: Vector2i


func _initialize() -> void:
	for id in 32:
		offset = Vector2i(id % 8, id / 8) * SIZE
		if id < 4:
			_floor(id)
		elif id < 20:
			_wall(id - 4)
		elif id < 24:
			_wall([3, 6, 12, 9][id - 20])
			_block(4, 4, 8, 8, Color("7d7262"))
		else:
			_detail(id)
	quit(atlas.save_png("res://assets/art/m1/f12.png"))


func _rect(x: int, y: int, w: int, h: int, color: Color) -> void:
	atlas.fill_rect(Rect2i(offset + Vector2i(x, y), Vector2i(w, h)), color)


func _block(x: int, y: int, w: int, h: int, base: Color) -> void:
	_rect(x, y, w, h, Color("10161a"))
	for yy in range(y, y + h - 1):
		for xx in range(x, x + w - 1):
			var grain := posmod(xx * 67 + yy * 31 + xx * yy * 7 + offset.x, 23)
			var color := base.darkened(grain / 118.0)
			if yy == y or xx == x:
				color = color.lightened(0.19)
			elif yy == y + h - 2 or xx == x + w - 2 or grain == 0:
				color = color.darkened(0.38)
			_rect(xx, yy, 1, 1, color)


func _floor(id: int) -> void:
	var stone := Color("465055").darkened(id * 0.045)
	_block(0, 0, 16, 16, stone)
	if id == 1:
		_block(0, 0, 8, 16, stone)
	if id == 2:
		_block(0, 0, 16, 8, stone)
	if id == 3:
		for i in 8:
			_rect(i, 3 + i / 2, 1, 1, Color("1d2729"))
			_rect(9 + i / 2, 11 + i / 4, 2, 1, Color("6b7876"))


func _wall(mask: int) -> void:
	var high := Color("796f60")
	var low := Color("464039")
	_rect(0, 0, 16, 16, Color("121518"))
	if mask & 1:
		_block(3, 0, 10, 7, high)
	if mask & 2:
		_block(9, 6, 7, 9, low)
		_block(9, 3, 7, 8, high)
	if mask & 4:
		_block(3, 9, 10, 7, low)
	if mask & 8:
		_block(0, 6, 7, 9, low)
		_block(0, 3, 7, 8, high)
	_block(3, 5, 10, 9, low)
	_block(3, 3, 10, 8, high)


func _detail(id: int) -> void:
	match id:
		24:
			_block(0, 5, 16, 6, Color("8c7354"))
		25, 26:
			for x in [0, 13]:
				_block(x, 0, 3, 16, Color("987451"))
			if id == 25:
				for x in [3, 8]:
					_block(x, 1, 5, 14, Color("694124"))
				_rect(10, 8, 2, 2, Color("ffcb83"))
		27:
			for i in 16:
				_rect(0, i, 16, 1, Color(0, 0, 0, (16 - i) / 22.0))
		28, 29:
			for i in 4:
				_block(0, i * 4, 16, 4, Color("837a67").darkened((i if id == 28 else 3 - i) * 0.17))
		30:
			for x in [0, 15]:
				_rect(x, 0, 1, 16, Color("efbb73"))
				_rect(0, x, 16, 1, Color("efbb73"))
		31:
			_rect(0, 0, 16, 16, Color("141f26"))
			for i in 16:
				_rect(i, 15 - i, 1, 1, Color("304047"))
