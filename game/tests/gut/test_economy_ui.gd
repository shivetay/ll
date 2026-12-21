extends GutTest

const Boot = preload("res://ui/boot/boot.tscn")
var old: String
var lang: String
var boot: Control
var hub: Control


func before_each() -> void:
	old = SaveService.directory
	lang = TranslationServer.get_locale()
	SaveService.directory = "user://workshop_%s_%s" % [OS.get_process_id(), Time.get_ticks_usec()]
	boot = Boot.instantiate()
	add_child_autofree(boot)
	assert_eq(ProfileService.change(["create","Runa",2,1],ProfileService.slots.store.token()), OK)
	boot._services()
	hub = boot.hub


func after_each() -> void:
	SaveService.directory = old
	TranslationServer.set_locale(lang)


func tap(key: String) -> void:
	var btn: Button = hub.sheet.get_node(key)
	assert_false(btn.disabled, key)
	btn.pressed.emit()


func test_purchase_confirmation_cancel_craft_and_pack() -> void:
	tap("Workshop")
	assert_true(hub.sheet.has_node("Recipes"))
	if not hub.sheet.has_node("Recipes"):
		return
	tap("Recipes")
	tap("Buy0")
	tap("Back")
	assert_eq(ProfileService.snapshot().gold, 90)
	tap("Buy0")
	tap("Confirm")
	assert_eq(ProfileService.snapshot().gold, 82)
	tap("Make0")
	tap("Confirm")
	assert_eq(ProfileService.snapshot().gold, 80)
	tap("Back")
	tap("Equip")
	tap("Confirm")
	assert_eq(ProfileService.slots.store.data.state.goods.selected, "1")
	tap("Back")
	tap("Table")
	tap("Castle")
	boot._open_plan(true)
	assert_eq(boot.screen.board.view.rules.hero.tests.A08, 1)
	assert_eq(boot.screen.board.view.rules.gold, 120)


func test_training_real_clock_and_localized_pages() -> void:
	tap("Training")
	assert_true(hub.sheet.has_node("Practice"))
	if not hub.sheet.has_node("Practice"):
		return
	tap("Practice")
	tap("Drill0")
	tap("Confirm")
	assert_true(hub.sheet.get_node("Drill0").disabled)
	var g: Dictionary = ProfileService.slots.store.data.state.goods
	ProfileService.Economy.starts[g.session.id] -= 900000
	boot._process(1.1)
	assert_eq(ProfileService.snapshot().xp, 0)
	assert_eq(ProfileService.slots.store.data.state.goods.form.card, "A08")
	for locale in ["pl","en"]:
		TranslationServer.set_locale(locale)
		for page in ["Workshop","Recipes","Practice","Training","Chest"]:
			hub._go(page)
			for node in hub.sheet.get_children():
				if node is Button or node is Label:
					assert_false(node.text.contains("HUB_"), node.text)
					assert_true(Rect2(0,0,1280,720).encloses(node.get_rect()), node.text)
					if node is Button:
						assert_gte(node.size.y, 110.0)


func test_checkpoint_preserves_confirmation_and_previous_slot_cannot_buy() -> void:
	tap("Training")
	tap("Practice")
	tap("Drill0")
	tap("Confirm")
	tap("Back")
	tap("Back")
	tap("Workshop")
	tap("Recipes")
	tap("Buy0")
	var g: Dictionary = ProfileService.slots.store.data.state.goods
	ProfileService.Economy.starts[g.session.id] -= 31000
	boot._process(1.0)
	assert_eq(hub.page, "Confirm")
	if hub.page != "Confirm":
		return
	tap("Confirm")
	assert_eq(ProfileService.snapshot().gold, 82)
	assert_eq(ProfileService.initialize(false,1), OK)
	assert_eq(ProfileService.change(["create","Runa",2,1],ProfileService.slots.store.token()), OK)
	tap("Buy0")
	if hub.page == "Confirm":
		tap("Confirm")
	assert_eq(ProfileService.snapshot().gold, 90)


func test_training_due_before_launch_requires_new_confirmation() -> void:
	tap("Training")
	tap("Practice")
	tap("Drill0")
	tap("Confirm")
	tap("Back")
	tap("Back")
	tap("Table")
	tap("Castle")
	boot._open_plan(true)
	var g: Dictionary = ProfileService.slots.store.data.state.goods
	ProfileService.Economy.starts[g.session.id] -= 900000
	boot._visit({},false,1)
	assert_null(boot.countdown)
	assert_eq(boot.screen.board.view.rules.hero.tests.A08, 3)
	assert_eq(ProfileService.recon.slots.store.data.visits.phase, "draft")
	boot._visit({},false,2)
	assert_not_null(boot.countdown)
