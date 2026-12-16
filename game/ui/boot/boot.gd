extends Control

const Planner = preload("res://ui/plan/planner.gd")

var screen: Planner
var _timer: Timer
var _pending := {}


func _ready() -> void:
	_timer = Timer.new()
	_timer.one_shot = true
	_timer.wait_time = 2.0
	add_child(_timer)
	_timer.timeout.connect(_flush)
	$Content/Plan.pressed.connect(_open_plan, CONNECT_DEFERRED)
	$Content/Guide.pressed.connect(_open_guide, CONNECT_DEFERRED)
	_start()


func _start(confirm := false) -> void:
	var result := ProfileService.initialize(confirm)
	$Content/Plan.disabled = result != OK
	if result != OK:
		$Content/Status.text = "BOOT_NEWER" if result == ERR_UNAVAILABLE else "BOOT_ERROR"
		if ProfileService.slots.can_restore and not confirm:
			var dialog := ConfirmationDialog.new()
			dialog.title = tr("SAVE_TITLE")
			dialog.dialog_text = tr("SAVE_RESTORE")
			if ProfileService.slots.restore_rev > 0:
				var phase := tr("SAVE_" + ProfileService.slots.restore_phase.to_upper())
				dialog.dialog_text += "\n" + tr("SAVE_STAGE") % [ProfileService.slots.restore_rev, phase]
			dialog.ok_button_text = tr("SAVE_CONFIRM")
			dialog.cancel_button_text = tr("SAVE_CANCEL")
			add_child(dialog)
			dialog.confirmed.connect(_start.bind(true), CONNECT_ONE_SHOT)
			dialog.popup_centered.call_deferred()
	else:
		$Content/Status.text = "BOOT_RECOVERED" if confirm else ""
	EventBus.boot_finished.emit(result)


func _open_plan() -> void:
	if not $Content.visible or not ProfileService.is_ready:
		return
	$Content.hide()
	get_tree().quit_on_go_back = false
	if screen == null:
		screen = Planner.new()
		screen.visit_requested.connect(_visit)
		screen.setup(ProfileService.journey.view)
		screen.restore(ProfileService.draft(), ProfileService.journey.report())
		screen.closed.connect(_close_plan)
		add_child(screen)
		screen.draft_changed.connect(_schedule)
	screen.board.set_weather($Content.weather)
	screen.show()


func _schedule(draft: Dictionary) -> void:
	_pending = draft.duplicate(true)
	_timer.start()


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_CLOSE_REQUEST] and is_node_ready():
		_flush()


func _close_plan() -> void:
	if _flush() != OK:
		return
	screen.hide()
	get_tree().quit_on_go_back = true
	$Content.show()


func _flush() -> Error:
	_timer.stop()
	if _pending.is_empty():
		return OK
	var result := ProfileService.journey.save_draft(_pending)
	if result == OK:
		_pending = {}
	else:
		_failure(result)
	return result


func _failure(result: Error) -> void:
	var dialog := AcceptDialog.new()
	dialog.title = tr("SAVE_TITLE")
	dialog.dialog_text = tr("SAVE_UNKNOWN" if result == ERR_BUSY else "SAVE_FAILED")
	add_child(dialog)
	dialog.confirmed.connect(dialog.queue_free)
	dialog.popup_centered()


func _visit(_draft: Dictionary, dry: bool, _operation_id: int) -> void:
	var draft := screen.draft()
	if ProfileService.slots.store.data.visits.phase == "revealed" and _flush() != OK:
		return
	var result := ProfileService.visit(draft, dry)
	if result != OK:
		if ProfileService.slots.store.data.visits.phase == "intent" or result == ERR_BUSY:
			_timer.stop()
			_pending = {}
			_failure(ERR_BUSY)
		else:
			_failure(result)
		return
	_timer.stop()
	_pending = {}
	screen.show_report(ProfileService.journey.report(), draft)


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
