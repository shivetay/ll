extends GutTest

const Run = preload("res://core/offline/signature_run.gd")
const C = Run.C
var s: Dictionary


func before_each() -> void:
	s = {"trained":true,"hero":{"guild":1,"origin":2},"ranks":[0,0,0,0,0,0,0,0,0],
		"profile":{"level":4,"gold":300},"minute":960,"fatigue":0}
	assert_true(C.apply(s,"accept","K4.1","slot-1"))
	assert_true(C.apply(s,"scout","slot-1",""))
	assert_true(Run.choose(s,"slot-1",true,"test"))


func caught(proof: bool) -> Dictionary:
	return {"stage":"signature","code":"CAUGHT","peak_alarm":3,"entry_min":1920,
		"return_min":3120,"tick":79,"visit_id":"slot-1/visit/1","conversation":[4,14],
		"effects":{"signature":true,"door":true,"dark":true} if proof else {}}


func test_caught_after_signature_keeps_proof_and_raises_alert_once() -> void:
	var r := caught(true)
	assert_true(Run.resolve(s,r))
	assert_eq(r.contract,"ACTIVE")
	assert_false(Run.resolve(s,r))
	assert_eq(s.k4.vigilance,40)
	assert_eq(s.contract.proofs.size(),1)
	var next := Run.view(s,"test")
	assert_eq(next.rules.vigilance,40)
	assert_eq(next.rules.k4,"copy")
	assert_eq(next.rules.carried,["door","dark"])
	assert_eq(next.notes.status("leon",s.minute),"expired")
	assert_false(next.rules.has("observed"))
	assert_false(next.rules.has("wind_known"))
	assert_true(s.contract.receipt.is_empty())


func test_capture_before_proof_closes_and_returns_same_key() -> void:
	assert_true(Run.resolve(s,caught(false)))
	assert_eq(s.contract.status,"failed")
	assert_eq(s.contract.receipt,s.contract.key)
	assert_eq(s.minute,3120)
	assert_eq(s.k4.vigilance,40)
	assert_false(Run.resolve(s,caught(false)))


func test_conversation_checks_entire_service_interval() -> void:
	var plan := Run.plan(s,"test")
	var data := Run.scenario(s,"test")
	assert_true(Run.Session.new(data).play(plan,true,1).effects.has("signature"))
	plan.steps.push_front(["wait",80])
	var report := Run.Session.new(data).play(plan,false,1)
	assert_false(report.is_empty())
	assert_false(report.effects.has("signature"))
	plan.steps.pop_front()
	plan.start_min = 1980
	report = Run.Session.new(data).play(plan,false,2)
	assert_true(report.is_empty())
	plan.start_min = 2040
	assert_true(Run.Session.new(data).play(plan,false,3).is_empty())


func test_deterministic_visit_and_late_draft() -> void:
	var plan := Run.plan(s,"test")
	var data := Run.scenario(s,"test")
	var first := Run.Session.new(data)
	var second := Run.Session.new(data)
	assert_eq(first.play(plan,false,1),second.play(plan,false,1))
	assert_false(first.archive_trace().is_empty())
	assert_eq(first.archive_trace(),second.archive_trace())
	plan.start_min = s.minute + 1440
	assert_false(Run.change(s,"test",s.contract.id,"launch",plan))
	assert_false(Run.pending(s))
	assert_eq(s.minute,1680)


func test_survey_expires_at_exact_boundary_and_forecast_is_read_only() -> void:
	var before := s.duplicate(true)
	var known := Run.view(s,"test")
	assert_eq(known.notes.status("leon",s.minute),"confirmed")
	var plan := Run.plan(s,"test")
	var forecast := preload("res://sim/plan/forecast.gd")
	var first := forecast.sample(known.snapshot(),plan,0)
	assert_false(first.is_empty())
	assert_eq(forecast.sample(known.snapshot(),plan,0),first)
	assert_eq(s,before)
	s.minute += 1439
	assert_true(Run.survey(s))
	s.minute += 1
	assert_false(Run.survey(s))
