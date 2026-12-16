extends GutTest

const Slots = preload("res://core/offline/slots.gd")
const Save = preload("res://core/save_service.gd")
const Profile = preload("res://core/profile.gd")
var legacy: Save


func before_each() -> void:
	legacy = Save.new()
	legacy.directory = "user://migration_%s_%s" % [OS.get_process_id(), Time.get_ticks_usec()]


func after_each() -> void:
	legacy.free()


func test_import_once_preserves_seven_counters_and_isolates_slots() -> void:
	var old := Profile.initial()
	old.gold = 127
	old.xp = 54
	assert_eq(legacy.write_slot(old), OK)
	var slots := Slots.new(legacy)
	assert_eq(slots.open(0), OK)
	if is_failing():
		return
	var first: String = slots.store.id
	assert_eq(slots.store.data.state.profile, old)
	assert_eq(slots.store.data.state.identity, "incomplete")
	assert_eq(slots.store.data.state.minute, 960)
	assert_eq(slots.store.data.state.ranks.size(), 9)
	assert_eq(slots.open(1), OK)
	assert_ne(slots.store.id, first)
	assert_eq(slots.store.data.state.identity, "technical")
	assert_eq(slots.open(2), OK)
	assert_ne(slots.store.id, first)
	assert_eq(slots.open(3), ERR_INVALID_PARAMETER)
	var again := Slots.new(legacy)
	assert_eq(again.open(0), OK)
	assert_eq(again.store.id, first)
	assert_eq(again.store.rev, 1)
	assert_eq(again.store.data.state.profile, old)
	assert_eq(legacy.read_slot(), old)
	assert_eq(again.erase(0, first), OK)
	assert_eq(again.open(0), OK)
	assert_ne(again.store.id, first)
	assert_eq(again.store.data.state.profile.gold, 0)
	assert_eq(again.erase(0, first), ERR_INVALID_PARAMETER)


func test_interrupted_import_and_delete_cannot_resurrect_legacy_data() -> void:
	var old := Profile.initial()
	old.gold = 95
	assert_eq(legacy.write_slot(old), OK)
	var slots := Slots.new(legacy)
	slots.cut = "create"
	assert_ne(slots.open(0), OK)
	assert_eq(legacy.read_slot(), old)
	slots = Slots.new(legacy)
	assert_eq(slots.open(0), OK)
	var id := slots.store.id
	var stale := slots.store
	slots.cut = "deleted"
	assert_eq(slots.erase(0, id), ERR_BUSY)
	assert_ne(stale.commit(1, {"stale": 1}, stale.snapshot(), {}), OK)
	slots = Slots.new(legacy)
	assert_eq(slots.open(0), OK)
	assert_ne(slots.store.id, id)
	assert_eq(slots.store.data.state.profile.gold, 0)
	assert_false(DirAccess.dir_exists_absolute(stale.path))
	assert_false(FileAccess.file_exists(legacy.directory + "/slot_0.json"))


func test_damaged_legacy_needs_consent_and_no_extra_grants() -> void:
	var old := Profile.initial()
	old.level = 8
	old.skill_points = 3
	assert_eq(legacy.write_slot(old), OK)
	assert_eq(legacy.write_slot(Profile.initial()), OK)
	var file := FileAccess.open(legacy.directory + "/slot_0.json", FileAccess.WRITE)
	file.store_string("broken")
	file.close()
	var slots := Slots.new(legacy)
	assert_eq(slots.open(0), ERR_FILE_CORRUPT)
	assert_true(slots.can_restore)
	assert_eq(slots.open(0, true), OK)
	assert_eq(slots.store.data.state.profile, old)
	assert_eq(slots.open(0), OK)
	assert_eq(slots.store.data.state.profile, old)


func test_other_profile_parts_are_rejected_even_with_matching_revision() -> void:
	var slots := Slots.new(legacy)
	assert_eq(slots.open(0), OK)
	var first := slots.store
	assert_eq(slots.open(1), OK)
	var second := slots.store
	assert_eq(DirAccess.copy_absolute(first.path + "/1/state.json", second.path + "/1/state.json"), OK)
	assert_eq(slots.open(1), ERR_FILE_CORRUPT)
	assert_false(slots.can_restore)
	assert_eq(slots.open(0), OK)
	assert_eq(slots.store.id, first.id)
