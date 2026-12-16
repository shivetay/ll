extends GutTest

const Clock = preload("res://sim/time/visit_clock.gd")
const World = preload("res://sim/time/world_time.gd")
const Solo = preload("res://sim/time/solo_time.gd")
const Streams = preload("res://sim/event_rng.gd")
const Canonical = preload("res://sim/canonical.gd")
const Importer = preload("res://sim/input/scenario_import.gd")
const EXPECTED := "436ebac3b6ea97bf0fc8fbdb9ed85843fc9cb3a64f7c71dd4e055c92a560ab52"


## Wektor zegara oparty na długości planu B, bez wykonywania jego kart.
func _run(data: Dictionary) -> Clock:
	var clock := Clock.new()
	var state := Solo.new(8160, 40, 10, 3)
	state.act("scout")
	state.act("meal")
	while clock.tick <= 90:
		for phase in range(1, 8):
			var changes := []
			var terminal := clock.tick == 90 and phase == 2
			if clock.tick == 0 and phase == 1:
				changes.append([0, "input", 0, Canonical.encode(data).sha256_text()])
			if phase == 4:
				var key := [data.sim, "execution", "g1", "notice", clock.tick]
				changes.append([0, "g1", clock.tick, Streams.open(data.seed, key).next_u32()])
			if terminal:
				state.visit(3, 1800, 800)
				changes.append([0, "solo", 0, [World.at(state.minute), state.minute,
					state.fatigue, state.physical(40)]])
			if not clock.record(phase, changes, terminal):
				fail_test("Niepoprawna faza")
				return clock
			if terminal:
				return clock
	return clock


func test_reference_trace_on_current_cpu() -> void:
	var importer := Importer.new()
	assert_eq(importer.import_file("res://data/castles/m0.json"), [])
	var a := _run(importer.snapshot())
	var b := _run(importer.snapshot())
	assert_eq_deep(a.first_difference(b), [])
	assert_eq(a.digest(), EXPECTED)
	var arch := Engine.get_architecture_name()
	print("LL007 ", arch, " ", a.digest())
	if OS.has_environment("LL_EXPECT_ARCH"):
		assert_eq(arch, OS.get_environment("LL_EXPECT_ARCH"))
