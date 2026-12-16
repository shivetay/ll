extends RefCounted

## Miniatury kart na siatce 12 × 12.
const COLORS := {"#": Color("231729"), "g": Color("f1ac35"), "w": Color("fff7ca"),
	"b": Color("5982ad"), "r": Color("a33232"), "s": Color("80503a")}
const ICONS := {
	"wait": [
		".##########.", ".#gggggggg#.", "..#wbbbbw#..", "..#wggggb#..",
		"...#bggb#...", "....#gg#....", "....#wb#....", "...#wggb#...",
		"..#wggggb#..", "..#gggggg#..", ".#gggggggg#.", ".##########."],
	"move": [
		"....######..", "....#bbbb#..", "....#bwwb#..", "....#bbbb#..",
		"....#gggg#..", "....#ssgs#..", "...#sssss#..", "..#ssrrss#..",
		".#ssrrsss#..", "#sssss###...", "######......", "............"],
	"use": [
		"....####....", "...#rwwr#...", "...#rrrr#...", "....#rr#....",
		"....#ss#....", "...#ssss#...", "..########..", ".#ggwwgggg#.",
		".##########.", "............", "..#rrrrrr#..", ".##########."],
	"take": [
		"...########.", "..#wwwwwww#.", ".##########.", ".#s#rrrrrr#.",
		".#g#rrggrr#.", ".#s#rgwwgr#.", ".#s#rrggrr#.", ".#g#rrrrrr#.",
		".#s########.", ".##wwwwwww#.", ".##########.", ".......rr..."],
	"exit": [
		"...######...", "..#bwwwwb#..", ".#bw####wb#.", ".#b#ssss#b#.",
		".#b#ssss#b#.", ".#b#sssg#b#.", ".#b#ssggggg#", ".#b#sssg#b#.",
		".#b#ssss#b#.", ".#b#ssss#b#.", ".#b#ssss#b#.", "############"]
}


static func texture(verb: String) -> Texture2D:
	var image := Image.create(48, 48, false, Image.FORMAT_RGBA8)
	for y in 12:
		for x in 12:
			var pixel: String = ICONS[verb][y][x]
			if COLORS.has(pixel):
				image.fill_rect(Rect2i(x * 4, y * 4, 4, 4), COLORS[pixel])
	return ImageTexture.create_from_image(image)
