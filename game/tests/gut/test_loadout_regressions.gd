extends GutTest

const Bag = preload("res://sim/plan/loadout.gd")
const Castle = preload("res://sim/map/castle.gd")
const Importer = preload("res://sim/input/scenario_import.gd")
const Model = preload("res://sim/plan/forecast.gd")
const Heist = preload("res://sim/visit/heist.gd")
const Planner = preload("res://ui/plan/planner.gd")
var data: Dictionary
var plan: Dictionary


func before_each() -> void:
	var importer := Importer.new()
	assert_eq(importer.import_file("res://data/castles/m1.json"), [])
	data = importer.snapshot()
	data.location.patrol_version = 1
	plan = data.plan
	plan.selected = -1
	plan.bag = Bag.EMPTY.duplicate()


func _screen() -> CanvasLayer:
	var screen := Planner.new()
	var view := Castle.project(data)
	view.rules.inventory = true
	screen.setup(view)
	screen.restore(plan, {})
	add_child_autofree(screen)
	return screen


func _rule(index: int, reason: String, action: Array) -> void:
	plan.backup = {"stance": "bold", "rules": [
		{"id": 1, "step": index, "when": reason, "action": action}]}


func test_vertical_exit_uses_packed_mass_in_card_and_timeline() -> void:
	plan.steps[-1] = ["A14", "vertical"]
	plan.bag.rope = 2
	plan.bag.key = 1
	var screen := _screen()
	var state = screen.editor.context(plan.steps.size() - 1).state
	assert_eq(state.quote(plan.steps[-1]).chance, 6500)
	assert_eq(screen.editor.result.trial[-1].chance, 6500)
	assert_eq(Model.sample(screen.board.view.snapshot(), plan, 0).timeline[-1].chance, 6500)
	assert_eq(Heist.execute(data).timeline[-1].chance, 6500)
	screen.packing.choice = plan.bag.duplicate()
	screen.packing.choice.rope = 1
	screen._refresh()
	assert_eq(screen.editor.result.trial[-1].chance, 0)


func test_forced_return_ignores_later_bribe_and_ledger() -> void:
	plan.steps = [["A01", 971], ["move", "bell"], ["A06", "offer"]] + plan.steps
	var screen := _screen()
	assert_true(screen.forecast.can_evaluate())
	var result := Heist.execute(data)
	assert_eq(result.code, "RETREAT")
	assert_eq(result.get("tick"), 605)


func test_short_watch_replaces_bribe_before_payment() -> void:
	plan.steps = [["move", "bell"], ["A06", "offer"]] + plan.steps
	_rule(1, "SHIFT_END", ["A04", "lure"])
	plan.bag.lure = 1
	var screen := _screen()
	assert_true(screen.forecast.can_evaluate())
	var result := Heist.execute(data)
	assert_eq(result.code, "SUCCESS")
	if result.has("kit"):
		assert_eq(result.kit.spent, 0)
		assert_eq(result.kit.lure, 0)


func test_light_climb_cannot_trigger_failed_roll() -> void:
	plan.entry = "south"
	plan.steps[0] = ["A09", "rope"]
	_rule(0, "CARD_FAILED", ["A04", "lure"])
	plan.bag.rope = 1
	var screen := _screen()
	assert_true(screen.forecast.can_evaluate())
	assert_eq(Heist.execute(data).code, "SUCCESS")


func test_explicit_timeout_exit_ignores_remaining_items() -> void:
	plan.steps = [["A01", "limit"], ["A04", "lure"]] + plan.steps
	_rule(0, "TIMEOUT", ["return", "east"])
	var screen := _screen()
	assert_true(screen.forecast.can_evaluate())
	assert_eq(Heist.execute(data).get("tick"), 35)


func test_full_watch_and_heavy_climb_still_require_resources() -> void:
	plan.steps = [["A01", "shift"], ["move", "bell"], ["A06", "offer"]] + plan.steps
	_rule(2, "SHIFT_END", ["A04", "lure"])
	var view := Castle.project(data)
	var suggested := Bag.suggest(plan, 120, view)
	assert_eq(suggested.gold, 20)
	assert_eq(suggested.lure, 0)
	plan.entry = "south"
	plan.steps = [["A09", "rope"]] + plan.steps.slice(4)
	_rule(0, "CARD_FAILED", ["A04", "lure"])
	plan.bag.merge({"rope": 2, "tool": 2, "sleep": 1, "key": 1}, true)
	assert_eq(Bag.assess(plan, 120, view).need.lure, 1)


func test_overweight_ledger_cannot_disappear_from_reservation() -> void:
	plan.bag.merge({"lure": 3, "rope": 2, "tool": 2}, true)
	assert_eq(Bag.assess(plan, 120, Castle.project(data)).error, "HEAVY")
	assert_false(_screen().forecast.can_evaluate())


func test_auto_pack_does_not_replace_packed_stack_with_full_stock() -> void:
	plan.erase("bag")
	plan.steps.push_front(["A04", "lure"])
	var screen := _screen()
	var draft: Dictionary = screen.draft()
	assert_eq(draft.bag.lure, 1)
	assert_eq(screen.editor.result.forecast.remaining.lure, 0)
	assert_eq(screen.editor.result.forecast.remaining.slot, 3)
	assert_eq(screen.editor.context(1).state.kit.lure, 0)
	assert_eq(screen.editor.context(1).state.kit.mass, 0)
