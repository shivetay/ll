extends Control

const Countdown = preload("countdown_panel.gd")
const Run = preload("res://core/offline/recon_run.gd")
var countdown: Countdown
var _running: Run
var _shown := -1
var _failed := false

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
		## Tylko istniejący profil M1. Nie twórz go przy pierwszym starcie M0.
		if FileAccess.file_exists(SaveService.directory.path_join("recon/v2/index.json")):
			if ProfileService.open_recon() == OK and ProfileService.recon.resumed_visit:
				var active := ProfileService.recon
				if active.journey.counting():
					_running = active
				_show_notebook(active)
				_open_plan(true)
	EventBus.boot_finished.emit(result)


func _open_recon(confirm := false) -> void:
	if not $Content.visible:
		return
	if _running != null:
		_show_notebook(_running)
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
	if ProfileService.recon.journey.counting():
		_running = ProfileService.recon
	_show_notebook(ProfileService.recon)


func _show_notebook(active: Run) -> void:
	if $Content/Status.text == "TIMER_READY":
		$Content/Status.text = ""
	$Content.hide()
	get_tree().quit_on_go_back = false
	notebook = Notebook.new()
	notebook.run = active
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
	if screen != null or countdown != null or (practice and notebook == null):
		return
	if _running != null:
		if notebook == null:
			if not $Content.visible:
				return
			_show_notebook(_running)
		_show_countdown()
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
	if active.counting():
		_running = notebook.run
		_close_plan()
		_show_countdown()
		return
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


func _show_countdown() -> void:
	notebook.hide()
	countdown = Countdown.new()
	countdown.back.connect(_leave_countdown)
	add_child(countdown)
	_shown = -1
	_tick()


func _leave_countdown() -> void:
	if countdown == null:
		return
	countdown.hide()
	countdown.queue_free()
	countdown = null
	notebook.show()
	notebook.refresh()


func _process(_delta: float) -> void:
	if _running != null and not _failed and _running.journey.remaining() != _shown:
		_tick()


func _tick() -> void:
	var left := _running.journey.remaining()
	var total: int = _running.slots.store.data.visits.duration_s
	_shown = left
	if countdown != null:
		countdown.display(left, total)
	Countdown.bar($Content/Plan, left, total)
	if notebook != null and notebook.sheet.has_node("Plan"):
		Countdown.bar(notebook.sheet.get_node("Plan"), left, total)
	if left > 0 or _failed:
		return
	var id: String = _running.slots.store.data.visits.id
	var status := _running.journey.resume()
	if status == ERR_BUSY:
		## Zapis mógł się udać mimo braku odpowiedzi. Porównaj tożsamość wizyty.
		var fresh := Run.new()
		if fresh.open(SaveService) == OK and fresh.complete() and fresh.slots.store.data.visits.id == id:
			Countdown.Clock.finish(id)
			ProfileService.recon = fresh
			if notebook != null:
				notebook.run = fresh
			status = OK
	if status != OK:
		_failed = true
		_failure(status)
		return
	_running = null
	$Content/Plan.text = "PLAN_OPEN"
	$Content/Plan.accessibility_name = ""
	var progress := $Content/Plan.get_node("Progress")
	$Content/Plan.remove_child(progress)
	progress.queue_free()
	if countdown != null:
		_leave_countdown()
		_open_plan(true)
	elif notebook != null:
		notebook.refresh()
	else:
		$Content/Status.text = "TIMER_READY"
