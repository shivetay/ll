extends GutTest

const Importer = preload("res://sim/input/scenario_import.gd")
const Preview = preload("res://sim/plan/plan_preview.gd")
const Canonical = preload("res://sim/canonical.gd")
const View = preload("res://sim/recon/knowledge_view.gd")

var importer: Importer
var data: Dictionary


func before_each() -> void:
	importer = Importer.new()
	assert_eq(importer.import_file("res://data/castles/m0.json"), [])
	data = importer.snapshot()


func _outputs(view: View) -> String:
	var preview := Preview.new(view)
	var steps := {}
	for id: String in view.points:
		steps[id] = [preview.available(id), preview.available(id, true)]
	var result := preview.evaluate("west", 960, data.plan.steps)
	assert_eq(result.errors, [])
	var encoded := Canonical.encode([view.snapshot(), steps, result])
	assert_false(encoded.is_empty())
	return encoded


func test_private_changes_leave_all_outputs_identical() -> void:
	var original := _outputs(importer.knowledge_view())
	var hidden := data.duplicate(true)
	hidden.location.guards[1].id = "sentinel"
	hidden.location.guards[1].shift = [70, 165]
	hidden.location.objects[2].id = "secret_trap"
	hidden.location.points.loft = [2, 0]
	hidden.location.grid[0] = "##.####"
	hidden.location.entries.append("plate")
	hidden.location.blocked.erase("plate")
	hidden.world.rev += 1
	hidden.seed = "1234567890abcdef"
	assert_eq(importer.import_text(JSON.stringify(hidden), "other.json"), [])
	var changed := _outputs(importer.knowledge_view())
	assert_eq(changed, original)
	print("LL010 ", Engine.get_architecture_name(), " ", changed.sha256_text())
	for secret in ["tower", "loft", "plate", "tile", "guards", "blocked", "sentinel",
			"secret_trap", "g1", "g2", "seed", "profile", "location"]:
		assert_false(changed.contains('"' + secret + '"'), secret)


func test_disclosing_geometry_does_not_disclose_other_layers() -> void:
	var fog := importer.knowledge_view()
	assert_eq(fog.rows, ["##?##?#", ".......", "#.##?##"])
	data.knowledge.visible_rows[0] = "##.##.#"
	data.knowledge.rev += 1
	assert_eq(importer.import_text(JSON.stringify(data), "discovered.json"), [])
	var revealed := importer.knowledge_view()
	assert_ne(revealed.rows, fog.rows)
	assert_eq(revealed.rows[2], "#.##?##")
	assert_eq_deep(revealed.points, fog.points)
	assert_eq_deep(revealed.objects, fog.objects)
	assert_eq(revealed.graph().route("west", "loft").code, "TARGET_UNAVAILABLE")


func test_projection_preview_and_resume_are_detached() -> void:
	var view := importer.knowledge_view(3)
	var saved := view.snapshot()
	var restored := View.new()
	restored.resume(saved)
	var preview := Preview.new(view)
	var original := _outputs(restored)
	saved.rows[1] = "#######"
	view.points.seal[0] = 0
	view.objects.clear()
	view.entries.clear()
	view.rules.move = 50
	view.window[1] = 1
	assert_eq(_outputs(restored), original)
	assert_eq(_outputs(importer.knowledge_view(3)), original)
	assert_eq(preview.evaluate("west", 960, data.plan.steps).forecast.end_s, 90)
	assert_eq_deep(importer.snapshot(), data)
	assert_eq(restored.notes.status("f2", 1200), "rumour")
	assert_eq(restored.notes.status("f2", 2400), "expired")


func test_validity_changes_invalidate_an_existing_projection() -> void:
	var view := importer.knowledge_view()
	var preview := Preview.new(view)
	assert_true(preview.is_current(importer.knowledge_view()))
	assert_false(preview.is_current(importer.knowledge_view(3)))
	view.minute = 1200
	assert_false(preview.is_current(view))
	var current := Preview.new(view).evaluate("west", 1200, data.plan.steps)
	assert_eq(current.errors[0].code, "DEADLINE")


func test_not_yet_observed_facts_are_not_serialized() -> void:
	data.world.minute = 959
	assert_eq(importer.import_text(JSON.stringify(data), "earlier.json"), [])
	assert_eq(importer.knowledge_view().snapshot().facts, {})


func test_library_grant_survives_reimport_only_for_the_same_observation() -> void:
	data.contract.deadline_min = 3000
	assert_eq(importer.import_text(JSON.stringify(data), "first.json"), [])
	var granted := importer.knowledge_view(3)
	assert_eq(granted.notes.status("f2", 1200), "rumour")
	granted.notes.resume({})
	data.world.minute = 1200
	data.plan.start_min = 1200
	data.knowledge.rev += 1
	assert_eq(importer.import_text(JSON.stringify(data), "later.json"), [])
	var later := importer.knowledge_view(3)
	assert_eq(later.notes.status("f2", 2639), "rumour")
	assert_eq(later.notes.status("f2", 2640), "expired")
	data.knowledge.facts[1].target = "seal"
	assert_eq(importer.import_text(JSON.stringify(data), "replacement.json"), [])
	assert_eq(importer.knowledge_view(3).notes.status("f2", 1200), "expired")


func test_failed_import_preserves_grant_and_new_contract_starts_clean() -> void:
	var saved := importer.knowledge_view(3).snapshot()
	data.world.minute = 1200
	data.plan.start_min = 1200
	data.contract.id = "c2"
	data.contract.deadline_min = 3000
	assert_false(importer.import_text(JSON.stringify(data), "invalid.json").is_empty())
	assert_eq_deep(importer.knowledge_view().snapshot(), saved)
	data.plan.contract = "c2"
	assert_eq(importer.import_text(JSON.stringify(data), "other.json"), [])
	assert_eq(importer.knowledge_view(3).notes.status("f2", 1200), "expired")
