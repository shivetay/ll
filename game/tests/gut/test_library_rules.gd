extends GutTest

const Library = preload("res://meta/city_library.gd")
var s: Dictionary


func before_each() -> void:
	s = {"trained":true,"hero":{"trust":{}},"ranks":[0,0,0,0,0,0,0,0,0],
		"minute":720,"profile":{"gold":200,"heat":0,"reputation":100}}


func test_service_and_contact_hours_are_independent() -> void:
	s.minute = 1260
	assert_false(Library.present(s,"Helena"))
	assert_eq(Library.next_open(s,"Helena"),1620)
	assert_true(Library.apply(s,"history",true))
	assert_false(Library.apply(s,"job",true))
	assert_eq(Library.next_open(s,"Hugo"),2160)
	s.minute = 2160
	assert_true(Library.apply(s,"job",true))


func test_heat_is_applied_once_and_current_reputation_gates_new_offers() -> void:
	s.profile.reputation = 99
	assert_false(Library.apply(s,"rumour",true))
	assert_false(Library.apply(s,"job",false))
	s.profile.reputation = 100
	for heat in [50,75,100]:
		s.profile.heat = heat
		assert_eq(Library.quote(s,"rumour",false).delta,-40)
	assert_true(Library.apply(s,"rumour",false))
	s.minute += 720
	assert_eq(Library.status(s,"rumour"),"expired")
	assert_true(Library.valid(s))
	s.library.rumour_castle.until += 1
	assert_false(Library.valid(s))


func test_late_return_never_restores_deposit() -> void:
	assert_true(Library.apply(s,"loan",false))
	s.minute += 2880
	assert_false(Library.apply(s,"return",false))
	assert_eq(s.profile.gold,100)
	assert_true(Library.apply(s,"loan",false))
	assert_true(Library.apply(s,"return",false))
	assert_eq(s.profile.gold,100)


func test_wrong_site_late_visit_and_partial_success_do_not_pay() -> void:
	assert_true(Library.apply(s,"job",true))
	Library.settle(s,{"outcome":"SUCCESS","courtyard":false})
	assert_eq(Library.status(s,"job"),"active")
	Library.settle(s,{"outcome":"PARTIAL","courtyard":true,"contract":"DONE"})
	assert_eq(Library.status(s,"job"),"failed")
	assert_false(Library.apply(s,"job",true))
	s.minute += 1440
	assert_true(Library.apply(s,"job",true))
	s.minute += 2880
	Library.settle(s,{"outcome":"SUCCESS","courtyard":true})
	assert_eq(Library.status(s,"job"),"expired")
	assert_eq(s.profile.gold,200)
	assert_false(Library.archive(s))
	s.hero.trust.Helena = 60
	assert_true(Library.archive(s))
