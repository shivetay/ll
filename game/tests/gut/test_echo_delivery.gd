extends GutTest

const City = preload("res://meta/city.gd")
const Player = preload("res://meta/player.gd")
var s: Dictionary


func before_each() -> void:
	s = {"identity":"technical","minute":960,"fatigue":0,"trained":true,
		"profile":Player.Profile.initial(),"ranks":[0,0,0,0,0,0,0,0,0]}
	assert_true(Player.create(s,"Runa",2,0))

const Stock = preload("res://meta/delivery.gd")


func test_delivery_is_stable_and_excludes_reserved_item() -> void:
	var twin := s.duplicate(true)
	Stock.sync(s,"seed")
	Stock.sync(twin,"seed")
	assert_eq_deep(s,twin)
	assert_eq(s.delivery.items.size(),2)
	var held: String = s.delivery.items[0]
	var cost: int = -Stock.quote(s,"buy",held).delta
	var fee: int = (cost+9)/10
	assert_true(Stock.apply(s,"hold",held))
	assert_eq(s.profile.gold,90-fee)
	assert_false(Stock.apply(s,"hold",s.delivery.items[0]))
	assert_false(Stock.apply(s,"buy",held))
	for i in 6:
		City.return_home(s,{"contract":"DONE","active":10})
		Stock.sync(s,"seed")
		if i < 5:
			assert_eq(s.delivery.held,held)
			assert_false(held in s.delivery.items)
	assert_eq(s.delivery.held,"")
	assert_eq(s.delivery.cycle,2)
	assert_eq(s.profile.gold,90-fee)


func test_purchase_after_hold_charges_current_price_once() -> void:
	Stock.sync(s,"seed")
	var id: String = s.delivery.items[0]
	s.hero.trust.Miedzianek = 60
	assert_true(Stock.apply(s,"hold",id))
	assert_eq(s.profile.gold,90)
	s.profile.heat = 75
	var price: int = -Stock.quote(s,"claim",id).delta
	assert_true(Stock.apply(s,"claim",id))
	assert_eq(s.profile.gold,90-price)
	assert_false(Stock.apply(s,"claim",id))
	assert_lt(Stock.quote(s,"hold",s.delivery.items[0]).delta,0)
	assert_true(Player.valid(s))


func test_rank_loss_blocks_high_stock_without_reroll() -> void:
	s.hero.guild = 1
	Stock.sync(s,"seed")
	var original: Array = s.delivery.items.duplicate()
	s.hero.guild = 0
	Stock.sync(s,"seed")
	assert_eq(s.delivery.items,original)
	assert_false(Stock.apply(s,"buy",original[0]))
	assert_eq(s.profile.gold,90)


func test_deputy_keeps_existing_hold_but_cannot_sell_or_reserve_shipment() -> void:
	Stock.sync(s,"seed")
	var id: String = s.delivery.items[0]
	assert_true(Stock.apply(s,"hold",id))
	s.minute = 1260
	assert_false(Stock.apply(s,"claim",id))
	assert_false(Stock.apply(s,"buy",s.delivery.items[0]))
	assert_eq(s.delivery.held,id)
	assert_false(City.offer(s,"pick").is_empty())


func test_sale_cannot_repeat_or_reroll_before_next_batch() -> void:
	Stock.sync(s,"seed")
	var id: String = s.delivery.items[0]
	assert_true(Stock.apply(s,"buy",id))
	var before := s.duplicate(true)
	assert_false(Stock.apply(s,"buy",id))
	Stock.sync(s,"seed")
	assert_eq_deep(s,before)
	for i in 3:
		City.return_home(s,{"contract":"FAILED","active":10})
		Stock.sync(s,"seed")
	assert_eq(s.delivery.cycle,1)
	assert_eq(s.delivery.items.size(),2)
	for item: String in s.delivery.items:
		assert_false(item in before.delivery.batch)
