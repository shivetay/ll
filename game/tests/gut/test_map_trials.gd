extends GutTest

const Trials = preload("res://sim/maps/trials.gd")
const World = preload("res://sim/maps/world.gd")


func test_all_families_sample_each_approach_independently() -> void:
	var gen := World.Maps.new()
	for family: String in gen.FAMILIES:
		var k: int = gen.FAMILIES[family].get("min",1)
		var w := World.populate(gen.build(family,k,41),1)
		var report := Trials.run(w,{"scout":true})
		assert_eq(report.plans.size(),w.map.entries.size())
		assert_eq(report.threshold.methods,maxi(1,4-k/10))
		assert_eq(report.threshold.minutes,maxi(1,5-k/8))
		var hits := []
		for plan: Dictionary in report.plans:
			assert_eq(plan.samples.size(),32)
			var seeds := {}
			var successes := 0
			for sample: Dictionary in plan.samples:
				seeds[sample.seed] = true
				if sample.code == "SUCCESS":
					successes += 1
					assert_true(sample.taken)
					assert_eq(sample.cell,plan.path.front())
					assert_gte(sample.tick,plan.elapsed_s)
			assert_eq(seeds.size(),32)
			assert_eq(plan.hits,successes)
			hits.append(plan.hits)
		if k == 1:
			assert_gte(report.missing,1)
			assert_false(report.threshold.met)
		print("LL041 trials ",family," K",k," seed=41 hits/32=",hits," missing=",report.missing,
			" required_margin_min=",report.threshold.minutes)


func test_sampling_repeats_and_restricting_entry_preserves_results() -> void:
	var w := World.populate(World.Maps.new().build("market",1,0),1)
	var before := w.duplicate(true)
	var report := Trials.run(w,{"scout":true})
	assert_eq_deep(report,Trials.run(w,{"scout":true}))
	var plan: Dictionary = report.plans.back()
	var single := Trials.run(w,{"scout":true,"entry":plan.entry})
	assert_eq_deep(single.plans[0],plan)
	assert_eq_deep(w,before)
	assert_eq(Trials.run(w,{"entry":w.map.hidden}).code,"FACT_UNAVAILABLE")


func test_threshold_never_pools_hits_and_margin_is_in_seconds() -> void:
	var plans := [{"hits":22,"margin_s":900},{"hits":22,"margin_s":900},
		{"hits":23,"margin_s":239},{"hits":23,"margin_s":240}]
	for i in plans.size():
		plans[i].entry = Vector2i(i,0)
	var summary := Trials.summary(plans,10)
	assert_eq(summary.threshold.eligible,1)
	assert_eq(summary.missing,2)
	assert_false(summary.threshold.met)


func test_threshold_can_pass_without_relaxing_k_or_inventing_approaches() -> void:
	var w := World.populate(World.Maps.new().build("castle",30,41),1)
	var report := Trials.run(w,{"scout":true})
	assert_eq(report.code,"THRESHOLD_MET")
	assert_eq(report.threshold.methods,1)
	assert_eq(report.missing,0)
	assert_eq(report.threshold.minutes,2)


func test_editor_only_shows_trial_results_to_author_in_both_languages() -> void:
	for locale in ["pl","en"]:
		var panel: Variant = preload("res://addons/ll_levels/maps/preview.gd").new()
		panel.lang = load("res://data/localization/editor/%s.po" % locale)
		add_child_autofree(panel)
		var heading := "Brakuje podejść" if locale == "pl" else "Approaches missing"
		assert_true(panel.notes.text.contains(heading))
		assert_true(panel.notes.text.contains("23/32"))
		assert_true(panel.notes.text.contains("32/32"))
		for i in [1,2]:
			panel.mode.select(i)
			panel.refresh_view()
			assert_false(panel.notes.text.contains(heading))
		panel.mode.select(0)
		panel.family.select(11)
		panel.generate()
		panel.rank.value = 30
		assert_true(panel.notes.text.contains(heading+" 0"))
