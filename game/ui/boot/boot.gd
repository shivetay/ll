extends CenterContainer

const Planner = preload("res://ui/plan/planner.gd")

var screen: Planner


func _ready() -> void:
	var result := ProfileService.initialize()
	if result != OK:
		$Content/Status.text = "BOOT_ERROR"
		push_error("Profile initialization: %s" % error_string(result))
	elif SaveService.recovered:
		$Content/Status.text = "BOOT_RECOVERED"
	else:
		$Content/Status.text = "BOOT_READY"
	EventBus.boot_finished.emit(result)
	$Content/Plan.disabled = result != OK
	$Content/Plan.pressed.connect(_open_plan, CONNECT_DEFERRED)


func _open_plan() -> void:
	if screen != null:
		$Content.hide()
		get_tree().quit_on_go_back = false
		screen.show()
		return
	var importer := preload("res://sim/input/scenario_import.gd").new()
	if not importer.import_file("res://data/castles/m0.json").is_empty():
		$Content/Status.text = importer.player_error_key
		return
	screen = Planner.new()
	screen.setup(importer.knowledge_view())
	$Content.hide()
	get_tree().quit_on_go_back = false
	add_child(screen)
	screen.closed.connect(func() -> void:
		screen.hide()
		get_tree().quit_on_go_back = true
		$Content.show()
	)
