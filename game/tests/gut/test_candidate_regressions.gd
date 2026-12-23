extends GutTest

const C = preload("res://solver/map_candidate.gd")
const P = C.Profiles
const STATE := {"minute":960,"fatigue":0,"profile":{"level":2,"gold":0,"reputation":0},
	"hero":{"guild":0,"kit":{}}}
const REQUEST := {"profile_seed":41,"generation":0,"slot":0,"family":"tavern","k":1,
	"deadline_min":3120,"allow_scout":true}


func test_winner_replays_with_actual_visit_staff_and_proof_after_dawn() -> void:
	var winner: Dictionary = C.select(REQUEST,STATE).candidate
	var world: Dictionary = winner.world
	var player: Dictionary = winner.comparison.player
	assert_eq(player.start_min,1680)
	assert_eq(world.day,2)
	assert_eq_deep(world.staff,C.World.populate(world.map,2).staff)
	assert_eq_deep(world.facts,[C.World.gate_at(world,1680)])
	var door := P.Access.Door.new(world.map,{"fatigue":player.fatigue},"key")
	var visit := P.Access.Trials.Visit.new(world,{"scout":true,"keys":door.keys()},player.start_min)
	visit.door = door
	assert_eq(visit.gate_from,0)
	assert_eq(visit.gate_until,86400)
	var plan: Dictionary = player.plans[0]
	for sample: Dictionary in plan.samples:
		var repeat := visit.sample(plan,sample.seed)
		assert_eq(repeat.code,sample.code)
		assert_eq(repeat.tick,sample.tick)
		assert_eq_deep(repeat.offsets,sample.offsets)


func test_direct_snapshot_rejects_bad_rank_and_inconsistent_tool() -> void:
	var w := C.World.populate(C.Maps.new().build("castle",30,41),1)
	var profile := P.snapshot(STATE)
	profile.level = 30
	for patch: Dictionary in [{"guild":-1},{"guild":5},{"guild":5,"reputation":3000,"hp":100}]:
		var report := P.compare_snapshot(w,profile.merged(patch,true),3120,{},true)
		assert_false(report.available)
		assert_eq(report.player.code,"BAD_PROFILE")
