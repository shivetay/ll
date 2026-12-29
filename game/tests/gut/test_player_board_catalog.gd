extends GutTest

const Offers = preload("res://meta/player_offers.gd")


func test_catalog_coverage_and_equipment_do_not_depend_on_the_editor() -> void:
	var seeds := {}
	var layouts := {}
	var families := {}
	for k in range(1,31):
		for family: String in Offers.Catalog.ROWS[k]:
			families[family] = true
			for row: Array in Offers.Catalog.ROWS[k][family]:
				assert_false(seeds.has(row[0]))
				seeds[row[0]] = true
				assert_false(layouts.has(row[2]))
				layouts[row[2]] = true
	assert_eq(families.size(),12)
	assert_eq(seeds.size(),454)


func test_levels_guild_caps_storm_and_selected_tool() -> void:
	var force := 0
	for level in range(1,31):
		for guild in 6:
			var s := {"profile":{"level":level,"gold":0,"reputation":0,"heat":0},
				"hero":{"guild":guild,"kit":{"picks":1}},"office_ii":true,
				"billing":{"losses":5,"accepted_random":3}}
			var cards := Offers.compose(s,927,"0",false,-1)
			assert_eq(cards.size(),6 if guild >= 4 else 5)
			s.board = {"cards":cards}
			s.goods = Offers.Gear.stock(s)
			s.goods.selected = "1"
			var equipped := Offers.compose(s,927,"0",false,-1)
			var seen := {}
			for i in cards.size():
				var c: Dictionary = cards[i]
				assert_false(seen.has(c.family))
				seen[c.family] = true
				assert_lte(c.k,mini(level+3,Offers.Settlement.Player.OFFER[guild]))
				assert_false(c.price.protected)
				assert_ne(c.method,"force")
				assert_eq(c.signature,equipped[i].signature)
				force += int(equipped[i].method == "force")
	assert_gt(force,0)
