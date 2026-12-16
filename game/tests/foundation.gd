extends SceneTree

var failures: int = 0
var boot_result: int = -1


func check(condition: bool, label: String) -> void:
	if not condition:
		failures += 1
		printerr("FAIL: ", label)


func _initialize() -> void:
	call_deferred("run")


func run() -> void:
	var clock := root.get_node_or_null("GameClock")
	var saves := root.get_node_or_null("SaveService")
	var profiles := root.get_node_or_null("ProfileService")
	var bus := root.get_node_or_null("EventBus")
	if not clock or not saves or not profiles or not bus:
		printerr("FAIL: missing core autoloads")
		quit(1)
		return

	var rng: GDScript = load("res://core/rng.gd")
	var first = rng.new(42, 54)
	var second = rng.new(42, 54)
	# Referencyjny wektor PCG32 XSH-RR dla initstate=42, initseq=54.
	for expected in [0xa15c02b7, 0x7b47f409, 0xba1d3330, 0x83d2f293, 0xbfa4784b]:
		check(first.next_u32() == expected, "PCG32 vector")
		check(second.next_u32() == expected, "repeat stream")
	clock.advance(60)
	check(clock.tick == 60 and clock.advance(-1) == ERR_INVALID_PARAMETER, "clock")
	clock.reset()
	check(clock.tick == 0, "reset")

	var folder := "user://test_%s_%s" % [OS.get_process_id(), Time.get_ticks_usec()]
	saves.directory = folder
	bus.boot_finished.connect(func(result: Error) -> void: boot_result = result)
	var boot: Node = load("res://ui/boot/boot.tscn").instantiate()
	root.add_child(boot)
	check(boot_result == OK, "boot event")
	var services := root.get_node("PlatformServices")
	check(services.auth.sign_in() == ERR_UNAVAILABLE, "offline auth")
	check(services.billing.purchase("test") == ERR_UNAVAILABLE, "offline purchase")
	check(services.backend.request(&"test", {}) == ERR_UNAVAILABLE, "offline backend")
	check(profiles.is_ready and profiles.snapshot().level == 1, "first boot")
	var state: Dictionary = profiles.snapshot()
	check(FileAccess.file_exists(folder.path_join("v2/index.json")), "published v2")
	## Sprawdź również czytnik starych zapisów, osobno od aktywnej generacji.
	saves.directory = folder.path_join("legacy")
	folder = saves.directory
	check(saves.write_slot(state) == OK, "seed v1")
	state.gold = 12
	check(profiles.snapshot().gold == 0, "snapshot isolation")
	check(saves.write_slot(state) == OK and saves.read_slot().gold == 12, "round trip")
	var path := folder.path_join("slot_0.json")
	var damaged := FileAccess.open(path, FileAccess.WRITE)
	damaged.store_string("{}")
	damaged.close()
	check(saves.read_slot().gold == 0, "backup recovery")
	check(saves.write_slot(state) == OK, "repair")
	check(saves.read_slot().gold == 12, "repaired save")
	var future := FileAccess.open(path, FileAccess.WRITE)
	future.store_string('{"schema":999}')
	future.close()
	check(saves.read_slot().is_empty() and saves.last_error == ERR_UNAVAILABLE, "future schema")
	check(saves.write_slot(state) != OK, "preserve newer save")
	DirAccess.remove_absolute(folder.path_join("slot_0.bak"))
	var broken := FileAccess.open(path, FileAccess.WRITE)
	broken.store_string('{"schema":1,"profile":{}}')
	broken.close()
	check(profiles.initialize() == ERR_FILE_CORRUPT, "no silent reset")
	check(not profiles.is_ready and saves.write_slot(state) == ERR_FILE_CORRUPT, "block overwrite")
	for locale in ["pl", "en"]:
		TranslationServer.set_locale(locale)
		check(boot.tr("BOOT_READY") == ("Gotowe" if locale == "pl" else "Ready"), locale)
	for file in ["slot_0.json", "slot_0.bak", "slot_0.tmp"]:
		DirAccess.remove_absolute(folder.path_join(file))
	DirAccess.remove_absolute(folder)
	print("Foundation failures: ", failures)
	quit(1 if failures else 0)
