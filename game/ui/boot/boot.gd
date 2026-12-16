extends Control

const Session = preload("res://sim/visit/heist_session.gd")
const Planner = preload("res://ui/plan/planner.gd")

var screen: Planner
var _session: Session


func _ready() -> void:
	var result := ProfileService.initialize()
	if result != OK:
		$Content/Status.text = "BOOT_ERROR"
		push_error("Profile initialization: %s" % error_string(result))
	elif SaveService.recovered:
		$Content/Status.text = "BOOT_RECOVERED"
	else:
		$Content/Status.text = ""
	EventBus.boot_finished.emit(result)
	$Content/Plan.disabled = result != OK
	$Content/Plan.pressed.connect(_open_plan, CONNECT_DEFERRED)
	$Content/Guide.pressed.connect(_open_guide, CONNECT_DEFERRED)


func _open_plan() -> void:
	if not $Content.visible:
		return
	if screen != null:
		$Content.hide()
		get_tree().quit_on_go_back = false
		screen.board.set_weather($Content.weather)
		screen.show()
		return
	var importer := preload("res://sim/input/scenario_import.gd").new()
	if not importer.import_file("res://data/castles/m0.json").is_empty():
		$Content/Status.text = importer.player_error_key
		return
	_session = Session.new(importer.snapshot())
	screen = Planner.new()
	screen.visit_requested.connect(_visit)
	screen.setup(importer.knowledge_view())
	screen.board.set_weather($Content.weather)
	$Content.hide()
	get_tree().quit_on_go_back = false
	add_child(screen)
	screen.closed.connect(func() -> void:
		screen.hide()
		get_tree().quit_on_go_back = true
		$Content.show()
	)


func _visit(draft: Dictionary, dry: bool, operation_id: int) -> void:
	var report := _session.play(draft, dry, operation_id)
	screen.show_report(report, _session.copy_plan())


func _open_guide() -> void:
	if not $Content.visible:
		return
	var guide := preload("res://ui/art/guide.gd").new()
	$Content.hide()
	get_tree().quit_on_go_back = false
	add_child(guide)
	guide.closed.connect(func() -> void:
		guide.queue_free()
		get_tree().quit_on_go_back = true
		$Content.show()
		$Content/Guide.grab_focus()
	, CONNECT_ONE_SHOT)
