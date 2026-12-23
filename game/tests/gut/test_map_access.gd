extends GutTest

const World = preload("res://sim/maps/world.gd")
const Access = preload("res://sim/maps/approaches.gd")
const Trials = preload("res://sim/maps/trials.gd")


func test_all_families_require_an_interior_door_and_keep_geometry() -> void:
	var gen := World.Maps.new()
	for family: String in gen.FAMILIES:
		var k: int = gen.FAMILIES[family].get("min",1)
		var w := World.populate(gen.build(family,k,41),1)
		var original := w.duplicate(true)
		var report := Access.run(w,{"scout":true,"uses":1})
		assert_eq_deep(w,original)
		if family == "market":
			assert_eq(report.code,"NO_DOOR")
			assert_true(report.plans.is_empty())
			continue
		if family in ["inn","warehouse"]:
			assert_eq(report.plans.size(),4)
			assert_eq(report.rejected.size(),2)
			for item: Dictionary in report.rejected:
				assert_eq(item.entry,Vector2i(3,1))
				assert_eq(item.reason,"NO_PLAN")
		else:
			assert_eq(report.plans.size(),mini(5,2*w.map.entries.size()),family)
		assert_eq(report.threshold.methods,maxi(1,4-k/10))
		var unique := {}
		for plan: Dictionary in report.plans:
			var pair: String = str(plan.entry)+plan.method
			assert_false(unique.has(pair))
			unique[pair] = true
			assert_eq(plan.samples.size(),32)
			assert_has(["key","force"],plan.method)
		print("LL041 A08 ",family," K",k," plans=",report.plans.size()," missing=",report.missing,
			" rejected=",report.rejected)


func test_distinct_methods_count_only_once_per_gate() -> void:
	var w := World.populate(World.Maps.new().build("tavern",1,41),1)
	var before := Trials.run(w,{"scout":true})
	var result := Access.run(w,{"scout":true,"uses":1})
	assert_eq(result.missing,0)
	assert_eq(result.plans.size(),5)
	assert_eq(result.rejected.size(),1)
	assert_eq(result.rejected[0].reason,"SEARCH_LIMIT")
	assert_eq_deep(result,Access.run(w,{"scout":true,"uses":1}))
	var a: Dictionary = result.plans[0]
	var b: Dictionary = result.plans[1]
	assert_eq(a.entry,b.entry)
	assert_ne(a.method,b.method)
	assert_eq(Trials.summary([a,b,a,b],1).threshold.eligible,2)
	assert_eq(before.missing,1)
	assert_eq_deep(before,Trials.run(w,{"scout":true}))


func test_rejections_do_not_relax_threshold_or_charge_equipment() -> void:
	var w := World.populate(World.Maps.new().build("tavern",1,41),1)
	assert_eq(Access.run(w,{"uses":1}).code,"FACT_UNAVAILABLE")
	var request := {"scout":true,"uses":1,"discreet":true}
	var result := Access.run(w,request)
	assert_eq(result.missing,1)
	assert_eq(result.rejected[0].reason,"DISCRETION")
	assert_eq(request.uses,1)
	request.discreet = false
	request.uses = 0
	request.key_version = 2
	result = Access.run(w,request)
	assert_true(result.plans.is_empty())
	assert_eq(result.missing,4)
	assert_eq(result.rejected[0].reason,"BAD_KEY")
	assert_eq(result.rejected[1].reason,"NO_TOOL")


func test_editor_modes_report_rejections_and_keep_door_out_of_sketch() -> void:
	for locale in ["pl","en"]:
		var panel: Variant = preload("res://addons/ll_levels/maps/preview.gd").new()
		panel.lang = load("res://data/localization/editor/%s.po" % locale)
		add_child_autofree(panel)
		var original: String = panel.world.signature
		for i in [1,2,3]:
			panel.access.select(i)
			panel.access.item_selected.emit(i)
			assert_eq(panel.plan.door_cells.size(),2)
			assert_eq(panel.plan.key_zone,panel.door_report.source)
			await get_tree().process_frame
			assert_true(panel.notes.text.contains("A08"))
			var reason: String = ["","SEARCH_LIMIT","DISCRETION","NO_TOOL"][i]
			var label: String = panel.lang.get_message("ED_MAP_"+reason)
			assert_false(label.is_empty())
			assert_true(panel.notes.text.contains(label))
			assert_false(panel.route.visible)
		panel.mode.select(1)
		panel.refresh_view()
		assert_false(panel.notes.text.contains("A08"))
		assert_true(panel.plan.door_cells.is_empty())
		assert_null(panel.plan.key_zone)
		panel.mode.select(0)
		panel.access.select(0)
		panel.generate()
		assert_eq(panel.world.signature,original)
		assert_true(panel.plan.door_cells.is_empty())
		assert_null(panel.plan.key_zone)
		assert_true(panel.route.visible)
