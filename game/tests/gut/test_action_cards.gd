extends GutTest

const Actions = preload("res://sim/plan/actions.gd")
const Importer = preload("res://sim/input/scenario_import.gd")
const View = preload("res://sim/recon/knowledge_view.gd")
var view: View


func before_each() -> void:
	var importer := Importer.new()
	assert_eq(importer.import_file("res://data/castles/m1.json"), [])
	view = importer.knowledge_view()


## Oczekiwania z katalogu i profilu zamku. Jeden wiersz na kartę.
func test_requirements_cost_time_signal_and_effect() -> void:
	var cases := [
		["A01", "shift", "west", 60, 0, "", 0, "time"],
		["A02", "30s", "west", 30, 50, "", 0, "hidden"],
		["A03", "bell", "west", 4, 50, "", 0, "bell"],
		["A04", "lure", "west", 6, 600, "lure", 1, "lure"],
		["A05", "sleep", "bell", 30, 50, "sleep", 1, "sleep"],
		["A06", "offer", "bell", 60, 0, "gold", 20, "offer"],
		["A07", "stun", "bell", 12, 150, "", 0, "stun"],
		["A08", "pick", "seal", 120, 0, "tool", 1, "door"],
		["A09", "rope", "south", 120, 100, "rope", 1, "seal"],
		["A10", "torch", "bell", 12, 50, "", 0, "dark"],
		["A11", "wire", "south", 60, 50, "tool", 1, "safe"],
		["A12", "bypass", "south", 3, 100, "", 0, "seal"],
		["A13", "ledger", "book", 30, 50, "slot", 1, "ledger"],
		["A14", "gate", "east", 30, 100, "", 0, "exit"],
	]
	for c: Array in cases:
		var step := c.slice(0, 2)
		var state := Actions.new(view, c[2], 960)
		assert_ne(state.quote([c[0], "invalid"]).error, "", c[0])
		var blocked := Actions.new(view, "east", 960)
		if c[0] == "A01":
			step = ["A01", "invalid"]
		if c[0] == "A04":
			blocked.kit.lure = 0
		if c[0] == "A03":
			blocked.position = "bell"
		var bad := blocked.quote(step)
		assert_ne(bad.error, "", c[0])
		var prior := blocked.kit.duplicate()
		blocked.begin(bad)
		assert_eq(blocked.kit, prior)
		assert_eq(blocked.attempts, {})
		state.wire = true
		if c[0] == "A14":
			state.effects = {"ledger": true, "stamp": true}
		if c[0] == "A06":
			state.tick = 60
		var start := state.tick
		var q := state.quote(c.slice(0, 2))
		assert_eq(q.error, "", c[0])
		assert_eq([q.end_s - start, q.noise, q.resource, q.amount], c.slice(3, 7), c[0])
		var stock: int = state.kit.get(q.resource, 0)
		state.begin(q)
		assert_eq(state.kit.get(q.resource, 0), stock - c[6])
		if c[7] == "hidden":
			assert_true(state.effects.has("hidden"))
		elif c[7] not in ["time", "exit"]:
			assert_false(state.effects.has(c[7]))
		var result := state.finish(q)
		assert_eq(state.tick - start, c[3])
		match c[7]:
			"exit": assert_eq(result, "SUCCESS")
			"hidden": assert_false(state.effects.has("hidden"))
			"time": assert_eq(state.tick, 60)
			"bell", "seal": assert_eq(state.position, c[7])
			_: assert_true(state.effects.has(c[7]), c[0])


func test_conditional_rolls_and_wear() -> void:
	var state := Actions.new(view, "seal", 960)
	var key := state.quote(["A08", "key"])
	assert_eq([key.end_s, key.chance, key.noise, key.amount], [30, 0, 200, 0])
	state.kit.lock = 2
	assert_eq(state.quote(["A08", "key"]).error, "KEY")
	var force := state.quote(["A08", "force"])
	assert_eq([force.end_s, force.chance, force.noise, force.amount], [60, 0, 700, 1])
	for signal_q in [100, 300]:
		var pick := state.quote(["A08", "pick"])
		state.begin(pick)
		pick.roll = 6000
		assert_eq(state.finish(pick), "CARD_FAILED")
		assert_false(state.effects.has("door"))
		assert_eq(pick.noise, signal_q)
	assert_eq(state.quote(["A08", "pick"]).error, "NEED_TOOL")
	state.position = "south"
	assert_eq(state.quote(["A09", "rope"]).chance, 0)
	state.kit.mass = 8
	assert_eq(state.quote(["A09", "rope"]).chance, 6500)
	state.position = "east"
	state.effects["ledger"] = true
	var vertical := state.quote(["A14", "vertical"])
	assert_eq([vertical.chance, vertical.amount, vertical.resource, vertical.end_s - state.tick], [6500, 1, "rope", 120])
	assert_eq(state.quote(["A14", "canal"]).end_s - state.tick, 60)


func test_fatigue_freezes_at_start_and_strict_threshold() -> void:
	for roll in [5499, 5500]:
		var state := Actions.new(view, "south", 960)
		state.wire = true
		state.fatigue = 75
		assert_eq(state.quote(["A11", "wire"]).chance, 4900)
		assert_eq(state.quote(["A11", "wire"]).end_s, 66)
		state.effects["potion"] = 1
		var q := state.quote(["A11", "wire"])
		assert_eq([q.chance, q.end_s], [5500, 60])
		state.begin(q)
		q.roll = roll
		state.finish(q)
		assert_eq(state.effects.has("safe"), roll == 5499)
		assert_eq(state.kit.tool, 1)
		assert_eq(state.active, 60)


func test_shift_limit_skip_and_sleep_boundaries() -> void:
	var state := Actions.new(view, "bell", 960)
	var sleep := state.quote(["A05", "sleep"])
	state.begin(sleep)
	state.finish(sleep)
	assert_false(state.asleep(59))
	assert_true(state.asleep(60))
	assert_false(state.asleep(1860))
	assert_eq(state.finish(state.quote(["A01", "limit"])), "")
	assert_eq(state.tick, 60)
	assert_eq(state.quote(["A01", "shift"]).end_s, 60)
	state.finish(state.quote(["A10", "torch"]))
	var skip := state.quote(["A10", "torch"])
	assert_eq([skip.skip, skip.end_s, skip.noise], [true, state.tick, 0])
	assert_eq(state.quote(["A03", "book"]).chance, 0)
	var timed := Actions.new(view, "west", 960)
	assert_eq(timed.finish(timed.quote(["A01", "limit"])), "TIMEOUT")
	assert_eq(timed.quote(["A01", 965]).end_s, 300)
	assert_eq(timed.quote(["A01", 990]).error, "TARGET_UNAVAILABLE")
	assert_eq(timed.quote(["A02", "shift"]).end_s, 60)
