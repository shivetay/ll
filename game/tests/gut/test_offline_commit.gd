extends GutTest

const Slots = preload("res://core/offline/slots.gd")
const Save = preload("res://core/save_service.gd")
var legacy: Save


func before_each() -> void:
	legacy = Save.new()
	legacy.directory = "user://commit_%s_%s" % [OS.get_process_id(), Time.get_ticks_usec()]


func after_each() -> void:
	legacy.free()


func test_cut_at_each_boundary_never_mixes_revisions() -> void:
	for point in ["before", "state", "visits", "ledger", "manifest", "previous", "current", "response"]:
		legacy.directory = legacy.directory.get_base_dir().path_join(point + str(Time.get_ticks_usec()))
		var slots := Slots.new(legacy)
		assert_eq(slots.open(0), OK)
		var store := slots.store
		var change := store.snapshot()
		change.state.profile.gold = 125
		change.state.profile.level = 2
		change.state.profile.skill_points = 1
		change.state.minute = 990
		change.ledger.rights["training"] = "claimed"
		store.cut = point
		var request := {"grant": "training"}
		assert_ne(store.commit(1, request, change, {"gold": 125}), OK)
		var fresh := Slots.new(legacy)
		assert_eq(fresh.open(0), OK)
		var committed: bool = point in ["current", "response"]
		var recovered := fresh.store
		assert_eq(recovered.rev, 2 if committed else 1, point)
		assert_eq(recovered.data.state.profile.gold, 125 if committed else 0)
		assert_eq(recovered.data.state.profile.skill_points, 1 if committed else 0)
		assert_eq(recovered.data.state.minute, 990 if committed else 960)
		assert_eq(recovered.data.ledger.rights.has("training"), committed)
		assert_eq(recovered.commit(1, request, change, {"gold": 125}), OK)
		assert_eq(recovered.rev, 2)
		assert_eq(recovered.receipt, {"gold": 125})
		assert_eq(recovered.commit(1, {"grant": "other"}, change, {}), ERR_ALREADY_EXISTS)
		assert_eq(recovered.rev, 2)


func test_bad_current_requires_confirmation_and_future_schema_blocks_restore() -> void:
	var slots := Slots.new(legacy)
	assert_eq(slots.open(0), OK)
	var store := slots.store
	assert_eq(store.commit(1, {"test": 1}, store.snapshot(), {}), OK)
	var path := store.path + "/current.json"
	var original := FileAccess.get_file_as_string(path)
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string('{"schema":999}')
	file.close()
	assert_eq(slots.open(0, true), ERR_UNAVAILABLE)
	assert_eq(FileAccess.get_file_as_string(path), '{"schema":999}')
	file = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(original.left(40))
	file.close()
	assert_eq(slots.open(0), ERR_FILE_CORRUPT)
	assert_true(slots.can_restore)
	assert_eq(FileAccess.get_file_as_string(path), original.left(40))
	assert_eq(slots.open(0, true), OK)
	assert_eq(slots.store.rev, 1)
	assert_eq(slots.store.commit(1, {"test": 2}, slots.store.snapshot(), {}), OK)


func test_stale_writer_and_modified_part_are_rejected() -> void:
	var slots := Slots.new(legacy)
	assert_eq(slots.open(0), OK)
	var stale := slots.store
	assert_eq(slots.open(0), OK)
	var writer := slots.store
	assert_eq(writer.commit(1, {"first": 1}, writer.snapshot(), {}), OK)
	assert_eq(stale.commit(1, {"other": 1}, stale.snapshot(), {}), ERR_BUSY)
	var file := FileAccess.open(writer.path + "/2/state.json", FileAccess.READ_WRITE)
	file.seek_end()
	file.store_string(" ")
	file.close()
	assert_eq(slots.open(0), ERR_FILE_CORRUPT)
	assert_true(slots.can_restore)


func test_eleven_traces_retain_previous_and_drop_older_files() -> void:
	var slots := Slots.new(legacy)
	assert_eq(slots.open(0), OK)
	var store := slots.store
	for i in range(1, 13):
		assert_eq(store.commit(i, {"seq": i}, store.snapshot(), {}, "[%d]" % i), OK)
	assert_eq(store.data.visits.traces.size(), 10)
	assert_eq(DirAccess.get_files_at(store.path + "/traces").size(), 11)
	assert_false(FileAccess.file_exists(store.path + "/traces/" + "[1]".sha256_text() + ".json"))
	assert_eq(store.data.ledger.seq, 12)


func test_one_right_cannot_pay_twice_even_under_different_commands() -> void:
	var slots := Slots.new(legacy)
	assert_eq(slots.open(0), OK)
	var store := slots.store
	var initial := store.snapshot()
	initial.state.profile.gold = 100
	initial.ledger.rights["r1"] = {"gold": 25, "claimed": false}
	assert_eq(store.commit(1, {"grant": "r1"}, initial, {}), OK)
	assert_eq(store.claim(2, "r1"), OK)
	assert_eq(store.data.state.profile.gold, 125)
	assert_eq(slots.open(0), OK)
	store = slots.store
	assert_eq(store.claim(2, "r1"), OK)
	assert_eq(store.claim(2, "r2"), ERR_ALREADY_EXISTS)
	assert_eq(store.claim(3, "r1"), ERR_ALREADY_IN_USE)
	assert_eq(store.data.state.profile.gold, 125)
	assert_eq(store.rev, 3)


func test_reward_is_atomic_at_all_save_boundaries() -> void:
	for point in ["before", "state", "visits", "ledger", "manifest", "previous", "current", "response"]:
		legacy.directory = "user://reward_%s_%s" % [OS.get_process_id(), Time.get_ticks_usec()]
		var slots := Slots.new(legacy)
		assert_eq(slots.open(0), OK)
		var initial := slots.store.snapshot()
		initial.state.profile.gold = 100
		initial.ledger.rights["r1"] = {"gold": 25, "claimed": false}
		assert_eq(slots.store.commit(1, {"grant": "r1"}, initial, {}), OK)
		slots.store.cut = point
		assert_ne(slots.store.claim(2, "r1"), OK)
		assert_eq(slots.open(0), OK)
		var paid: bool = point in ["current", "response"]
		assert_eq(slots.store.data.state.profile.gold, 125 if paid else 100)
		assert_eq(slots.store.data.ledger.rights.r1.claimed, paid)
		assert_eq(slots.store.claim(2, "r1"), OK)
		assert_eq(slots.store.data.state.profile.gold, 125)
		assert_eq(slots.store.rev, 3)


func test_commit_rejects_foreign_or_stale_snapshot_at_same_sequence() -> void:
	var slots := Slots.new(legacy)
	assert_eq(slots.open(0), OK)
	var foreign := slots.store.snapshot()
	foreign.state.profile.gold = 90
	assert_eq(slots.open(1), OK)
	var store := slots.store
	assert_ne(store.commit(1, {"draft": 1}, foreign, {}), OK)
	assert_eq(store.rev, 1)
	assert_eq(store.data.state.profile.gold, 0)
	var wrong_generation := store.snapshot()
	wrong_generation.base.generation += 1
	assert_eq(store.commit(1, {"draft": 1}, wrong_generation, {}), ERR_INVALID_DATA)
	var stale := store.snapshot()
	assert_eq(store.commit(1, {"local": 1}, store.snapshot(), {}), OK)
	stale.ledger.seq = 1
	assert_ne(store.commit(2, {"draft": 2}, stale, {}), OK)
	assert_eq(slots.open(1), OK)
	assert_eq(slots.store.data.state.profile.gold, 0)


func test_future_format_is_blocked_before_integer_only_validation() -> void:
	var slots := Slots.new(legacy)
	assert_eq(slots.open(0), OK)
	var store := slots.store
	assert_eq(store.commit(1, {"test": 1}, store.snapshot(), {}), OK)
	var path := store.path + "/current.json"
	var future := '{"newfield":0.25,"schema":3}'
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(future)
	file.close()
	assert_eq(slots.open(0), ERR_UNAVAILABLE)
	assert_false(slots.can_restore)
	assert_eq(slots.open(0, true), ERR_UNAVAILABLE)
	assert_eq(FileAccess.get_file_as_string(path), future)
