extends SceneTree

## Pakowanie arkuszy źródłowych poza uruchomieniem gry.
const SOURCE := "res://assets/art/sources/"
const OUTPUT := "res://assets/art/m1/"


func _initialize() -> void:
	var actions := Image.load_from_file(SOURCE + "actions.png")
	var stats := Image.load_from_file(SOURCE + "stats.png")
	var controls := Image.load_from_file(SOURCE + "controls.png")
	for size: int in [32, 64]:
		var atlas := Image.create(size * 8, size * 8, false, Image.FORMAT_RGBA8)
		for index in 14:
			_pack(actions, index, atlas, index, size)
		for index in 12:
			_pack(stats, index, atlas, index + 40, size)
			_pack(controls, index, atlas, index + 52, size)
		var filename := "icons.png" if size == 32 else "icons_large.png"
		if atlas.save_png(OUTPUT + filename) != OK:
			quit(1)
			return
	## But i pieczęć M0 nie zajmują pól A15–A40.
	var extra := Image.create(96, 48, false, Image.FORMAT_RGBA8)
	_pack(actions, 14, extra, 0, 48)
	_pack(actions, 15, extra, 1, 48)
	quit(extra.save_png(OUTPUT + "commands.png"))


func _pack(source: Image, index: int, atlas: Image, cell: int, size: int) -> void:
	var pitch := source.get_width() / 4.0
	var left := roundi((index % 4) * pitch)
	var top := roundi((index / 4) * pitch)
	var edge := floori(pitch)
	var sprite := source.get_region(Rect2i(left, top, edge, edge))
	sprite.convert(Image.FORMAT_RGBA8)
	sprite.fix_alpha_edges()
	sprite.resize(size - 2, size - 2, Image.INTERPOLATE_LANCZOS)
	var position := Vector2i(cell % 8, cell / 8) * size + Vector2i.ONE
	atlas.blit_rect(sprite, Rect2i(Vector2i.ZERO, sprite.get_size()), position)
