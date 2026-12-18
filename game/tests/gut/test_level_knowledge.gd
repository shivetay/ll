extends GutTest

const Level = preload("res://addons/ll_levels/level.gd")
const Recon = Level.Recon
var data: Dictionary


func before_each() -> void:
	data = Level.template()


func _wire_proof() -> bool:
	var layer := Level.preview(data, 2, 0, 2)
	assert_false(layer.is_empty())
	return layer.get("facts", []).any(func(fact: Dictionary) -> bool:
		return fact.target == "wire" and fact.status == "confirmed")


func test_wire_proof_requires_actual_south_trap() -> void:
	assert_true(_wire_proof())
	data.design.event.value = "NORTH"
	assert_false(_wire_proof())
	data.design.event.value = "SOUTH"
	data.location.objects[3].point = "bell"
	assert_false(_wire_proof())
	data.location.objects.remove_at(3)
	assert_false(_wire_proof())
	var book := Recon.initial(data.world.minute, data.contract.deadline_min)
	Recon.purchase(data, book, Level.config(data), "FILE", 0)
	assert_ne(Recon.status(book, "wire", data.world.minute), "PROOF")
	assert_false("FILE" in book.owned)


func test_reserved_report_ids_rejected_before_projection_and_export() -> void:
	data.knowledge.facts[0].id = "recon_2"
	var errors := Level.validate(data)
	assert_true(errors.any(func(e: Dictionary) -> bool:
		return e.path == "/knowledge/facts/0/id" and e.code == "RESERVED_ID"))
	assert_eq(Level.preview(data, 1, 0), {})
	assert_false(Level.Importer.new().import_text(JSON.stringify(data), "collision.json").is_empty())


func test_visible_object_facts_keep_their_ids_and_action_aliases() -> void:
	for id in ["torch", "hide", "lock_1"]:
		data.knowledge.facts.append({"id": "about_" + id, "target": id,
			"source": "client", "confidence": 1000, "expires_min": 3840})
	assert_eq(Level.validate(data), [])
	var layer := Level.preview(data, 1, 0)
	for id in ["torch", "hide", "lock_1"]:
		assert_true(layer.get("facts", []).any(func(f: Dictionary) -> bool: return f.target == id))
		assert_true(layer.get("objects", []).any(func(o: Dictionary) -> bool: return o.id == id))
	assert_eq(Level.Castle.project(data).objects.light, "bell")
	data.location.objects[4].point = "tower"
	assert_true(Level.validate(data).any(func(e: Dictionary) -> bool: return e.code == "UNKNOWN_TARGET"))


func test_hidden_patrol_split_does_not_change_player_snapshot() -> void:
	data.world.minute = 1020
	data.plan.start_min = 1020
	var before := Level.Castle.project(data).snapshot()
	var route: Array = data.design.routes[0]
	route[0].duration_s = 50
	route.insert(1, {"point": "tower", "duration_s": 30, "face": "E"})
	assert_eq(Level.validate(data), [])
	assert_eq(Level.Castle.project(data).snapshot(), before)
	assert_eq(route.size(), 6)
	assert_eq(Level.preview(data, 0, 55).guard.face, Vector2i.RIGHT)
