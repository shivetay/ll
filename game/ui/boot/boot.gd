extends Control

const Planner = preload("res://ui/plan/planner.gd")

const Notebook = preload("res://ui/recon/notebook.gd")
var notebook: Notebook
var screen: Planner
var _original: Planner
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
	$Content/Recon.pressed.connect(_open_recon, CONNECT_DEFERRED)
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


func _open_recon(confirm := false) -> void:
	if not $Content.visible:
		return
	var result := ProfileService.open_recon(confirm)
	if result != OK:
		if ProfileService.recon.slots.can_restore and not confirm:
			var dialog := ConfirmationDialog.new()
			dialog.title = tr("SAVE_TITLE")
			dialog.dialog_text = tr("SAVE_RESTORE")
			dialog.ok_button_text = tr("SAVE_CONFIRM")
			dialog.cancel_button_text = tr("SAVE_CANCEL")
			add_child(dialog)
			dialog.confirmed.connect(_open_recon.bind(true), CONNECT_ONE_SHOT)
			dialog.popup_centered()
		else:
			$Content/Status.text = "BOOT_NEWER" if result == ERR_UNAVAILABLE else "BOOT_ERROR"
		return
	$Content.hide()
	get_tree().quit_on_go_back = false
	notebook = Notebook.new()
	notebook.run = ProfileService.recon
	notebook.plan.connect(_open_plan.bind(true))
	notebook.closed.connect(_close_recon)
	add_child(notebook)


func _close_recon() -> void:
	notebook.hide()
	notebook.queue_free()
	notebook = null
	get_tree().quit_on_go_back = true
	$Content.show()


func _open_plan(practice := false) -> void:
	if screen != null:
		return
	if practice:
		notebook.hide()
	elif not $Content.visible or not ProfileService.is_ready:
		return
	$Content.hide()
	get_tree().quit_on_go_back = false
	if not practice and _original != null:
		screen = _original
		screen.board.set_weather($Content.weather)
		screen.show()
		return
	var active := ProfileService.active(practice)
	screen = Planner.new()
	screen.visit_requested.connect(_visit)
	screen.setup(active.view)
	screen.practice = practice
	screen.restore(active.store.data.state.draft, active.report())
	screen.closed.connect(_close_plan)
	add_child(screen)
	screen.draft_changed.connect(_schedule)
	screen.board.set_weather($Content.weather)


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
	if screen.practice:
		screen.queue_free()
	else:
		_original = screen
	screen = null
	if notebook != null:
		notebook.show()
		notebook.refresh()
		return
	get_tree().quit_on_go_back = true
	$Content.show()


func _flush() -> Error:
	_timer.stop()
	if _pending.is_empty():
		return OK
	var result := ProfileService.active(notebook != null).save_draft(_pending)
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
	var active := ProfileService.active(screen.practice)
	if active.store.data.visits.phase == "revealed" and _flush() != OK:
		return
	var result := ProfileService.visit(draft, dry, screen.practice)
	if result != OK:
		if active.store.data.visits.phase == "intent" or result == ERR_BUSY:
			_timer.stop()
			_pending = {}
			_failure(ERR_BUSY)
		else:
			_failure(result)
		return
	_timer.stop()
	_pending = {}
	screen.show_report(active.report(), draft)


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
