extends GutTest

const Bag = preload("res://sim/plan/loadout.gd")
const Model = preload("res://sim/plan/forecast.gd")
const Importer = preload("res://sim/input/scenario_import.gd")
const Castle = preload("res://sim/map/castle.gd")
const Heist = preload("res://sim/visit/heist.gd")


func test_common_cost_and_exclusive_branches() -> void:
	var plan := {"steps": [["A06", "offer"], ["A01", "limit"]], "backup": {"rules": [
		{"step": 1, "when": "TIMEOUT", "action": ["A06", "offer"]},
		{"step": 1, "when": "ALARM", "action": ["A06", "offer"]}]}}
	plan.bag = Bag.suggest(plan, 120)
	assert_eq(plan.bag.gold, 40)
	assert_eq(Bag.assess(plan, 120).suggested, 48)
	assert_eq(Bag.assess(plan, 120).error, "")
	plan.backup.rules = [{"step": 0, "when": "CARD_FAILED", "action": ["retry", 3]}]
	assert_eq(Bag.requirements(plan).need.gold, 60)
	assert_eq(Bag.assess(plan, 120).error, "BAG_GOLD")


func test_consumption_before_ledger_and_durability() -> void:
	var plan := {"steps": [["A04", "lure"], ["A13", "ledger"]], "bag": Bag.EMPTY.duplicate()}
	plan.bag.merge({"lure": 1, "tool": 2, "sleep": 1, "key": 1}, true)
	assert_eq(Bag.assess(plan, 120).max_slots, 4)
	plan.bag.lure = 2
	assert_eq(Bag.assess(plan, 120).error, "BAG_SLOTS")
	plan.steps = [["A08", "pick"]]
	plan.backup = {"rules": [{"step": 0, "when": "CARD_FAILED", "action": ["retry", 3]}]}
	assert_eq(Bag.assess(plan, 120).error, "BAG_NEED_TOOL")
	plan.bag.tool = 3
	assert_false(Bag.valid(plan.bag))


func test_load_boundaries_and_overweight() -> void:
	assert_eq(Bag.burden(6, 8), 0)
	assert_eq(Bag.burden(5, 6), 4)
	assert_eq(Bag.burden(10, 10), 4)
	assert_eq(Bag.burden(11, 10), 8)
	var plan := {"steps": [["A13", "ledger"]], "bag": Bag.EMPTY.duplicate()}
	plan.bag.merge({"rope": 2, "tool": 2, "lure": 3}, true)
	assert_eq(Bag.assess(plan, 120).error, "HEAVY")


func test_both_variants_forecast_and_execute_packed_gear() -> void:
	var importer := Importer.new()
	assert_eq(importer.import_file("res://data/castles/m1.json"), [])
	var data := importer.snapshot()
	data.location.patrol_version = 1
	data.plan.bag = Bag.EMPTY.duplicate()
	data.plan.bag.merge({"rope": 2, "key": 1}, true)
	for yard in [false, true]:
		if yard:
			data.location.courtyard = 1
		var snapshot := Castle.project(data).snapshot()
		var trial := Model.sample(snapshot, data.plan, 0)
		var actual := Heist.execute(data)
		assert_eq(trial.kit.peak, 8)
		if yard:
			assert_eq(actual.unfinished.action, "A13")
			assert_eq(actual.kit.peak, 5)
			assert_eq(actual.kit.slot, 2)
			assert_eq(actual.fatigue, 16)
		else:
			assert_eq(actual.kit.peak, 8)
			assert_eq(actual.kit.slot, 1)
			assert_eq(actual.fatigue, 20)
		assert_eq(actual.digest, Heist.execute(data).digest)


func test_caught_still_releases_unspent_purse() -> void:
	var importer := Importer.new()
	assert_eq(importer.import_file("res://data/castles/m1.json"), [])
	var data := importer.snapshot()
	data.location.patrol_version = 1
	data.world.minute = 1680
	data.plan.start_min = 1687
	data.plan.backup = {"stance": "bold", "rules": []}
	data.plan.steps = [["run", "bell"], ["wait", 30]] + data.plan.steps
	data.plan.bag = Bag.EMPTY.duplicate()
	data.plan.bag.gold = 24
	var actual := Heist.execute(data)
	assert_eq(actual.code, "CAUGHT")
	assert_eq(actual.kit.refund, 24)
	assert_eq(actual.kit.gold, 120)


func test_unreachable_failure_on_wait_does_not_reserve_bribe() -> void:
	var plan := {"steps": [["wait", 10]], "backup": {"rules": [
		{"step": 0, "when": "CARD_FAILED", "action": ["A06", "offer"]}]}}
	assert_eq(Bag.requirements(plan).need.gold, 0)


func test_failed_disarm_does_not_skip_later_attempt() -> void:
	var plan := {"steps": [["A11", "wire"], ["A11", "wire"]], "backup": {"rules": [
		{"step": 0, "when": "CARD_FAILED", "action": ["A04", "lure"]}]}}
	assert_eq(Bag.requirements(plan).need.tool, 2)


func test_copy_stage_needs_receipt_and_sheet_separately() -> void:
	var required := {"receipt": 1, "sheet": 1}
	assert_eq(Bag.missing({"receipt": 1}, required), "sheet")
	assert_eq(Bag.missing({"sheet": 2}, required), "receipt")
	assert_eq(Bag.missing({"receipt": 1, "sheet": 1}, required), "")
