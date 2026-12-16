extends RefCounted

## Brzeg wycinany schodkowo. Środek rozciąga się niezależnie od narożników.
static func frame(fill: Color, bright: bool, inset := 0) -> StyleBoxTexture:
	var metal := Color("efbc73") if bright else Color("ad8051")
	var tile := Image.create(48, 48, false, Image.FORMAT_RGBA8)
	for y in 48:
		for x in 48:
			var u := mini(x, 47 - x)
			var v := mini(y, 47 - y)
			var edge := mini(mini(u, v), (u / 2 + v / 2 - 6) * 2)
			if edge < 0:
				continue
			var color := fill
			if edge < 2:
				color = Color("100c0a")
			elif edge < 5:
				color = metal.lightened(0.26) if y < 4 else metal.darkened(0.32 if y > 24 else 0.0)
			elif edge < 8:
				color = Color("27190f")
			elif edge == 8:
				color = metal.darkened(0.4)
			elif v < 18:
				color = fill.lightened(0.055) if y < 24 else fill.darkened(0.22)
			if absi(u - 13) + absi(v - 13) <= 2:
				color = metal
			tile.set_pixel(x, y, color)
	var style := StyleBoxTexture.new()
	style.texture = ImageTexture.create_from_image(tile)
	style.set_texture_margin_all(20)
	style.set_content_margin_all(22)
	style.expand_margin_top = -inset
	style.expand_margin_bottom = -inset
	return style
