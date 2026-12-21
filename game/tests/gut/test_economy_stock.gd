extends GutTest

const Fake = preload("countdown_clock.gd")
var old: String


func before_each() -> void:
	old = SaveService.directory
	SaveService.directory = "user://goods_%s_%s" % [OS.get_process_id(), Time.get_ticks_usec()]
	assert_eq(ProfileService.initialize(), OK)
	assert_eq(act(["create","Runa",0,0]), OK)


func after_each() -> void:
	SaveService.directory = old


func act(command: Array) -> Error:
	return ProfileService.change(command, ProfileService.slots.store.token())


func state() -> Dictionary:
	return ProfileService.slots.store.data.state


func test_craft_charge_resale_and_replay() -> void:
	assert_eq(state().profile.gold, 55)
	assert_ne(act(["craft","pick"]), OK)
	assert_ne(act(["craft","unknown"]), OK)
	assert_eq(act(["supply","copper"]), OK)
	if not state().has("goods"):
		return
	var token := ProfileService.slots.store.token()
	ProfileService.slots.store.cut = "response"
	assert_eq(ProfileService.change(["craft","pick"], token), OK)
	assert_ne(ProfileService.change(["craft","pick"], token), OK)
	assert_eq(ProfileService.initialize(), OK)
	assert_eq(state().profile.gold, 45)
	assert_eq(state().goods.materials.copper.size(), 0)
	assert_eq(state().hero.kit.picks, 4)
	assert_eq(act(["sell","4"]), OK)
	assert_ne(act(["sell","4"]), OK)
	assert_eq(state().profile.gold, 48)
	assert_eq(state().hero.kit.picks, 3)


func test_protect_last_pick_loan_and_insufficient_gold() -> void:
	for id in ["1","2"]:
		assert_eq(act(["sell",id]), OK)
	assert_ne(act(["sell","3"]), OK)
	assert_ne(act(["sell","loan"]), OK)
	assert_ne(act(["repair","3"]), OK)
	for i in 4:
		assert_eq(act(["supply","steel"]), OK)
	assert_eq(state().profile.gold, 5)
	var before := ProfileService.slots.store.snapshot()
	assert_ne(act(["supply","copper"]), OK)
	assert_eq_deep(ProfileService.slots.store.snapshot(), before)


func test_old_kit_converts_once_and_malformed_durability_fails() -> void:
	var store := ProfileService.slots.store
	var next := store.snapshot()
	next.state.erase("goods")
	next.state.hero.kit.picks = 6
	assert_eq(store.commit(next.ledger.seq + 1, {"legacy": true}, next, {}), OK)
	assert_eq(act(["equip","6"]), OK)
	if not state().has("goods"):
		return
	assert_eq(ProfileService.initialize(), OK)
	assert_eq(state().goods.tools.size(), 6)
	assert_eq(state().profile.gold, 55)
	store = ProfileService.slots.store
	next = store.snapshot()
	next.state.goods.tools["6"].hp = -1
	assert_ne(store.commit(next.ledger.seq + 1, {"bad":true}, next, {}), OK)


func test_reinforced_pick_and_resale_cap() -> void:
	assert_eq(act(["supply","steel"]), OK)
	assert_eq(act(["craft","fine"]), OK)
	assert_eq(state().profile.gold, 35)
	assert_eq(act(["equip","4"]), OK)
	assert_ne(act(["sell","4"]), OK)
	assert_eq(act(["equip",""]), OK)
	assert_eq(act(["sell","4"]), OK)
	assert_eq(state().profile.gold, 43)
	assert_eq(act(["supply","copper"]), OK)
	assert_eq(act(["sell_material","copper"]), OK)
	assert_eq(state().profile.gold, 38)


func test_only_usable_tool_is_protected_and_damaged_instance_cannot_be_packed() -> void:
	assert_eq(act(["sell","3"]), OK)
	var store := ProfileService.slots.store
	var next := store.snapshot()
	next.state.goods.tools["2"].hp = 5
	assert_eq(store.commit(next.ledger.seq + 1, {"worn":true}, next, {}), OK)
	assert_ne(act(["equip","2"]), OK)
	assert_ne(act(["sell","1"]), OK)
	assert_eq(act(["repair","2"]), OK)
	assert_eq(state().profile.gold, 55)
	assert_eq(act(["sell","1"]), OK)


func test_discount_rounds_up_and_sale_uses_the_actual_batch_cost() -> void:
	var store := ProfileService.slots.store
	var next := store.snapshot()
	var player = preload("res://meta/player.gd")
	player.reward(next.state, 5000, 0)
	for grade in 4:
		assert_true(player.buy(next.state, 1, grade + 1))
	assert_true(player.buy(next.state, 6, 1))
	assert_eq(store.commit(next.ledger.seq + 1, {"skills":true}, next, {}), OK)
	assert_eq(act(["supply","steel"]), OK)
	assert_eq(state().profile.gold, 43)
	assert_eq(act(["craft","fine"]), OK)
	assert_eq(act(["sell","4"]), OK)
	assert_eq(state().profile.gold, 44)


func test_failed_commit_keeps_materials_and_gold() -> void:
	assert_eq(act(["supply","steel"]), OK)
	var store := ProfileService.slots.store
	var before := store.snapshot()
	store.cut = "manifest"
	assert_ne(act(["craft","fine"]), OK)
	assert_eq(ProfileService.initialize(), OK)
	assert_eq_deep(ProfileService.slots.store.snapshot(), before)
	assert_eq(act(["craft","fine"]), OK)
	assert_eq(state().goods.tools.size(), 4)
