extends GutTest

const Importer = preload("res://sim/input/scenario_import.gd")
const FILE := "res://data/castles/m0.json"

var importer: Importer
var data: Dictionary


func before_each() -> void:
	importer = Importer.new()
	assert_eq(importer.import_file(FILE), [])
	data = importer.snapshot()


func _validate() -> Array[Dictionary]:
	return importer.import_text(JSON.stringify(data), FILE)


func test_hidden_and_unknown_are_indistinguishable() -> void:
	data.plan.steps[0][1] = "tower"
	var hidden := _validate()
	data.plan.steps[0][1] = "unknown"
	assert_eq_deep(_validate(), hidden)
	assert_eq(hidden[0].code, "TARGET_UNAVAILABLE")
	data.plan.steps[0][1] = "seal"
	data.knowledge.visible_rows[1] = "..?...."
	assert_eq(_validate()[0].code, "NO_ROUTE")


func test_plan_a_and_half_open_window() -> void:
	data.plan.steps.push_front(["wait", 89])
	assert_eq(_validate(), [])
	data.plan.steps[0][1] = 90
	assert_eq(_validate()[0].code, "WINDOW_CLOSED")
	data.plan.steps.remove_at(0)
	data.plan.steps.remove_at(1)
	assert_eq(_validate(), [])
	data.plan.steps.pop_back()
	assert_eq(_validate()[0].code, "MISSING_EXIT")


func test_deadline_and_goal_required() -> void:
	data.plan.start_min += 1
	assert_eq(_validate()[0].code, "DEADLINE")
	data.contract.deadline_min += 1
	assert_eq(_validate(), [])
	data.plan.steps.remove_at(3)
	assert_eq(_validate()[0].code, "INVALID_EXIT")


func test_typed_references_and_grid() -> void:
	data.plan.profile = "P1"
	data.contract.location = "p1"
	data.location.guards[0].point = "missing"
	data.knowledge.facts[1].target = "missing"
	data.location.grid[2] = "#"
	var paths: Array[String] = []
	for error in _validate():
		paths.append(error.path)
	assert_has(paths, "/plan/profile")
	assert_has(paths, "/contract/location")
	assert_has(paths, "/location/guards/0/point")
	assert_has(paths, "/knowledge/facts/1/target")
	assert_has(paths, "/location/grid/2")


func test_trap_cannot_be_used_as_stamp() -> void:
	data.location.objects[0].kind = "trap"
	var errors := _validate()
	assert_false(errors.is_empty())
	if not errors.is_empty():
		assert_eq(errors[0].path, "/location/objects/0/kind")
