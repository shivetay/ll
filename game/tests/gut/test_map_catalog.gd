extends GutTest

const Kit = preload("res://sim/maps/catalog.gd")


func test_all_masks_and_rotations_preserve_clear_aisles() -> void:
	var kit := Kit.new()
	assert_eq(kit.cards.size(),48)
	for id: String in kit.cards:
		for variant in ["A","B"]:
			for mask: String in kit.cards[id]["masks"+variant]:
				for turn in 4:
					var ports := Kit.rotate_mask(mask,turn)
					var room := kit.room(id,variant,turn,ports)
					assert_false(room.is_empty(),id)
					assert_eq(room.rows.size(),12)
					assert_gte(4-mask.count("-"),int(kit.cards[id].min))
					for side in 4:
						var width := 0
						for x in 12:
							var p := Kit.rotate(Vector2i(x,0),side)
							width += int(room.rows[p.y][p.x] == ".")
						assert_eq(width,{"-":0,"I":2,"X":2,"P":2,"R":4,"A":4}[ports[side]])
					for p: Vector2i in room.stations:
						assert_eq(room.rows[p.y][p.x],".")
					for i in range(1,11):
						assert_eq(room.rows[5][i],".")
						assert_eq(room.rows[i][5],".")


func test_rotation_and_variant_constraints() -> void:
	var kit := Kit.new()
	assert_true(kit.room("E01","A",0,"II--").is_empty())
	assert_true(kit.room("L06","B",0,"I--I").is_empty())
	var room := kit.room("E01","B",1,"X-I-")
	assert_eq(room.stations[0],Vector2i(8,8))
	assert_eq(room.rows[1][10],"#")
	assert_eq(room.rows[0].count("."),2)
	assert_eq(kit.room("D02","B",0,"I---").stations[0],Vector2i(3,3))
