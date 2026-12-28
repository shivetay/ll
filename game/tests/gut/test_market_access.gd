extends GutTest

const C = preload("res://solver/map_candidate.gd")
const Access = C.Profiles.Access
const Trials = Access.Trials
const STATE := {"minute":960,"fatigue":100,"profile":{"level":15,"gold":0,"reputation":300},
	"hero":{"guild":2,"kit":{}}}


func test_market_has_two_methods_and_a_free_path_without_equipment() -> void:
	var w := C.World.populate(C.Maps.new().build("market",1,41),1)
	var result := C.Profiles.compare(w,STATE,3120)
	assert_true(result.available)
	if not result.available:
		return
	assert_eq(result.reference.threshold.methods,4)
	assert_gte(result.reference.threshold.eligible,4)
	assert_eq(result.reference.plans.size(),5)
	assert_eq(result.player.cost,0)
	assert_eq(result.player.eligible,3)
	assert_eq(result.player.rejected[0].reason,"NO_LURE")
	for plan: Dictionary in result.player.plans:
		assert_eq(plan.method,"quiet")
		assert_eq(plan.samples.size(),32)
	assert_eq_deep(result,C.Profiles.compare(w,STATE,3120))


func test_lure_and_discretion_are_independent_of_lock_tools() -> void:
	var w := C.World.populate(C.Maps.new().build("market",1,41),1)
	for report: Dictionary in [Access.run_reference(w,false),Access.run_reference(w,true,true)]:
		assert_eq(report.code,"BELOW_THRESHOLD")
		assert_eq(report.missing,1)
		assert_eq(report.plans.size(),3)
		assert_has(["NO_LURE","DISCRETION"],report.rejected[0].reason)
	var state := STATE.duplicate(true)
	state.hero.kit.lure = 1
	var before := state.duplicate(true)
	var player: Dictionary = C.Profiles.compare(w,state,3120).player
	assert_eq(player.eligible,5)
	assert_eq_deep(state,before)
	assert_eq(player.plans[1].samples[0].lures,0)
	assert_eq(player.plans[0].samples[0].lures,1)
	assert_eq(player.plans[1].hp_after,0)
	for bad: Variant in [-1,4,true,"1"]:
		state.hero.kit.lure = bad
		assert_true(C.Profiles.snapshot(state).is_empty())
		assert_eq(Access.run(w,{"lures":bad}).code,"BAD_REQUEST")


func test_market_reserve_preserves_variant_and_limit_without_evidence() -> void:
	var request := {"profile_seed":41,"generation":0,"slot":0,"family":"market","k":10,
		"deadline_min":3120,"allow_scout":false}
	var failed := C.select(request,STATE)
	assert_eq(failed.code,"RESERVE_REQUIRED")
	assert_eq(failed.attempts.size(),8)
	assert_eq(failed.reserve.variant,Access.Market.VERSION)
	assert_eq(failed.reserve.k,10)
	for row: Dictionary in failed.attempts:
		assert_eq(row.code,"FACT_UNAVAILABLE")
	request.allow_scout = true
	var selected := C.select(request,STATE)
	assert_eq(selected.variant,Access.Market.VERSION)
	assert_eq(selected.code,"SELECTED")
	assert_eq(selected.candidate.comparison.reference.threshold.methods,3)
	assert_eq(selected.candidate.world.day,2)
	assert_eq_deep(selected,C.select(request,STATE))


func test_market_and_door_evidence_cannot_be_combined() -> void:
	var w := C.World.populate(C.Maps.new().build("market",1,41),1)
	var plans: Array = Access.run_reference(w).plans
	var doors: Array = Access.run_reference(C.World.populate(C.Maps.new().build("tavern",1,41),1)).plans
	assert_eq(Trials.summary(plans+doors,1).threshold.eligible,0)
	assert_eq(Trials.summary(doors+plans,1).threshold.eligible,0)
	assert_eq(Trials.summary(plans+plans,1).threshold.eligible,5)
