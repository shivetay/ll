extends SceneTree

## Każda trójka szesnastkowa to jeden wiersz 12 pikseli, od lewej.
## Zostaw po dwie jednostki na kontur oraz margines w komórce 32 × 32.
const MASKS := {
	"A01": "7fe 7fe 402 5fa 2f4 168 090 168 234 4fa 7fe 7fe",
	"A02": "0f0 1f8 30c 606 6f6 c03 c63 c03 606 3fc 1f8 7fe",
	"A03": "01c 036 03e 03e 01c 018 380 6c0 7c0 7c0 380 180",
	"A04": "004 022 111 311 722 fe4 fc4 720 300 180 1c0 0c0",
	"A05": "0f0 1c0 380 704 70e 604 600 703 386 1fc 0f8 000",
	"A06": "07c 0fe 082 0fe 7c2 ffe 822 ffe 822 ffe 7fc 000",
	"A07": "060 264 168 0f0 7fe 0f0 168 264 060 000 390 00e",
	"A08": "000 380 7c0 c60 c60 c7f 7ff 396 016 010 000 000",
	"A09": "206 306 3fe 306 306 3fe 306 306 3fe 306 306 304",
	"A10": "083 106 18c 3d8 3b0 760 6c0 180 37e 630 c30 030",
	"A11": "000 801 c03 e07 f0f dbb 999 801 fff 7fe 060 060",
	"A12": "030 078 0fc 030 1f0 300 600 600 300 1fc 00c 00c",
	"A13": "396 1fc 0f8 1fc 30e 666 c63 ce3 c63 606 7fe 3fc",
	"A14": "3fc 7fe 603 603 633 61b 7ff 61b 633 603 603 603",
	"U01": "060 0f6 1fe 3fc 7fe fff 606 606 666 666 666 7fe",
	"U02": "0c6 1ef 3fb 72b e29 a29 a29 a2b e2e 7fc 398 110",
	"U03": "0f0 3fc 606 663 c63 c63 c33 c1b 603 606 3fc 0f0",
	"U04": "0f0 3fc 706 663 cc3 cc3 cc3 cc3 663 706 3fc 0f0",
	"U05": "402 606 6f6 7fe 7fe 7fe 3fc 000 3fc 3fc 000 000",
	"U06": "000 000 1f8 3fc 666 cf3 cf3 666 3fc 1f8 000 000",
	"U07": "000 39c 7fe fff f3f e7f fcf 79e 33c 1f8 0f0 060",
	"U08": "000 78e fdf c63 c63 c63 c63 c63 fef 7fe 060 000",
	"U09": "000 18c 39e 39e 18c 000 39e 7ff 7ff 7ff 000 000",
	"U10": "000 1e0 3f0 7fc ffe fff 7fe 000 222 444 000 000",
	"U11": "0f0 1f8 1f8 1f8 0f0 060 000 1f8 3fc 7fe 7fe 7fe",
	"U12": "060 666 7fe 3fc 798 f0f f0f 798 3fc 7fe 666 060",
	"U13": "060 060 264 36c 1f8 fff fff 1f8 36c 264 060 060",
	"U14": "060 0f0 198 30c 666 c63 c63 666 30c 198 0f0 060",
	"U15": "000 603 707 38e 1dc 0f8 0f8 1dc 38e 707 603 000",
	"U16": "0f0 1f8 30c 30c 30c 7fe 7fe 79e 79e 7be 7fe 7fe",
	"U17": "1f8 3fc 70e 606 00e 03c 078 060 060 000 060 060",
	"U18": "000 000 003 007 00e 41c e38 770 3e0 1c0 080 000",
	"U19": "003 007 00f 19b 318 630 660 3c0 180 180 180 180",
	"U20": "0f0 1f8 330 630 c30 c3f c3f c30 630 330 1f8 0f0",
	"U21": "000 39c 39c 39c 39c 39c 39c 39c 39c 39c 39c 000",
	"U22": "000 300 3c0 3f0 3fc 3ff 3ff 3fc 3f0 3c0 300 000",
	"U23": "000 020 060 0e0 fe9 fe6 fe6 fe9 0e0 060 020 000",
	"U24": "000 7fe fff c03 c03 ddb ddb c03 fff 7fe 180 100",
}


func _initialize() -> void:
	var atlas := Image.create(256, 256, false, Image.FORMAT_RGBA8)
	for id: String in MASKS:
		var cell := id.substr(1).to_int() - 1 + (40 if id[0] == "U" else 0)
		var origin := Vector2i(cell % 8, cell / 8) * 32 + Vector2i(4, 4)
		var rows := str(MASKS[id]).split(" ")
		assert(rows.size() == 12)
		var base := Color("cb9055")
		if id in ["U15", "U07", "A10", "U23"]:
			base = Color("c46549")
		elif id in ["U18", "U10", "U08", "A03", "A05"]:
			base = Color("77a99c")
		for layer in 2:
			for y in 12:
				for x in 12:
					if not (rows[y].hex_to_int() & (1 << (11 - x))):
						continue
					var p := origin + Vector2i(x, y) * 2
					if layer == 0:
						atlas.fill_rect(Rect2i(p - Vector2i(2, 2), Vector2i(6, 6)), Color("100f10"))
					else:
						var edge := y == 0 or not (rows[y - 1].hex_to_int() & (1 << (11 - x)))
						var color := base.lightened(0.52) if edge else base.darkened(0.14 * y / 12)
						atlas.fill_rect(Rect2i(p, Vector2i(2, 2)), color)
	quit(atlas.save_png("res://assets/art/m1/icons.png"))
