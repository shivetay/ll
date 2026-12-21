extends GutTest

const City = preload("res://meta/city.gd")
const Player = preload("res://meta/player.gd")
var s: Dictionary


func before_each() -> void:
	s = {"identity":"technical","minute":960,"fatigue":0,"trained":true,
		"profile":Player.Profile.initial(),"ranks":[0,0,0,0,0,0,0,0,0]}
	assert_true(Player.create(s,"Runa",2,0))

const Echo = preload("res://meta/echoes.gd")


func report() -> Dictionary:
	return {"visit_id":"a","contract":"ACTIVE","outcome":"CAUGHT","number":1,"peak_alarm":3,
		"courtyard":true,"security":[{"kind":"ALARM"},{"kind":"ALARM"}],"effects":{}}


func test_incidents_are_once_only_and_forecast_pure() -> void:
	var r := report()
	Echo.record(s,r)
	Echo.record(s,r)
	var saved := s.duplicate(true)
	assert_eq(Echo.alert(s,"a",960),65)
	assert_eq(Echo.alert(s,"a",1440),65)
	assert_eq(Echo.alert(s,"a",2880),55)
	assert_eq(Echo.alert(s,"a",4320),45)
	assert_eq(Echo.alert(s,"other",4320),0)
	assert_eq_deep(s,saved)
	var second := report()
	second.merge({"visit_id":"b","contract":"FAILED","number":2,"peak_alarm":0},true)
	s.minute += 1440
	Echo.record(s,second,"a")
	assert_eq(s.echoes.b.alert,65)
	assert_eq(Echo.alert(s,"b",9000),65)
	assert_eq(s.echoes.a.alert,65)


func test_private_details_and_repeated_events_do_not_change_echo() -> void:
	var r := report()
	r.effects = {"door":true,"dark":true,"trace":true}
	r.outcome = "ESCAPE"
	r.security.append({"kind":"BROKEN"})
	var copy := s.duplicate(true)
	Echo.record(s,r)
	r.secret = "unknown"
	r.security.append({"kind":"BROKEN"})
	Echo.record(copy,r)
	assert_eq_deep(s,copy)
	assert_eq(s.echoes.a.alert,55)


func test_personal_story_is_not_a_deputy_memory_and_has_one_origin() -> void:
	Echo.record(s,report())
	assert_false(Echo.tell(s,"a","Wiktor"))
	assert_true(Echo.tell(s,"a","Borys"))
	s.minute += 5
	assert_false(Echo.tell(s,"a","Borys"))
	assert_true(Echo.remembers(s,"a","Borys",5279))
	assert_false(Echo.remembers(s,"a","Borys",5280))
	assert_true(Player.valid(s))
	s.echoes.a.people.Borys = "wrong"
	assert_false(Player.valid(s))


func test_broken_pick_is_not_a_forced_door() -> void:
	var r := report()
	r.peak_alarm = 0
	r.outcome = "ESCAPE"
	r.security = [{"kind":"BROKEN"}]
	Echo.record(s,r)
	assert_eq(s.echoes.a.alert,0)
	r.visit_id = "forced"
	r.effects = {"door":true,"trace":true}
	Echo.record(s,r)
	assert_eq(s.echoes.forced.alert,25)


func test_tavern_rumour_keeps_original_expiry_without_loop() -> void:
	s.minute = 720
	Echo.record(s,report())
	assert_true(Echo.tell(s,"a","Wiktor"))
	assert_true(Echo.remembers(s,"a","Borys",2159))
	assert_false(Echo.remembers(s,"a","Borys",2160))
	assert_true(Echo.remembers(s,"a","Wiktor",2160))
	assert_false(Echo.remembers(s,"a","Miedzianek",750))
	assert_true(Player.valid(s))


func test_closed_case_cannot_become_parent_of_another_character_visit() -> void:
	var r := report()
	r.contract = "DONE"
	r.outcome = "PARTIAL"
	Echo.record(s,r)
	r.number = 2
	r.visit_id = "other"
	r.peak_alarm = 0
	r.outcome = "SUCCESS"
	Echo.record(s,r,"a")
	assert_eq(s.echoes.other.root,"other")
	assert_eq(s.echoes.other.alert,0)


func test_forecast_does_not_change_with_copied_private_state() -> void:
	var r := report()
	r.erase("effects")
	Echo.record(s,r)
	assert_eq(Echo.snapshot(s,"a",2).forecast,55)
	s.echoes.a.root = "missing"
	assert_false(Player.valid(s))
