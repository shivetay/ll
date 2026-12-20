extends Control

const Countdown = preload("countdown_panel.gd")
const Run = preload("res://core/offline/recon_run.gd")
var countdown: Countdown
var _running: Run
var _shown := -1
var _restore_m0: ConfirmationDialog

const Planner = preload("res://ui/plan/planner.gd")

const Notebook = preload("res://ui/recon/notebook.gd")
var notebook: Notebook
var screen: Planner
var _original: Planner
var _timer: Timer
var _pending := {}
const VisitAudio = preload("res://ui/audio/visit_audio.gd")
var sound: VisitAudio


func _ready() -> void:
	sound = VisitAudio.new()
	add_child(sound)
	sound.theme("M10")
	$Content/Audio.pressed.connect(_settings, CONNECT_DEFERRED)
	_timer = Timer.new()
	_timer.one_shot = true
	_timer.wait_time = 2.0
	add_child(_timer)
	_timer.timeout.connect(_flush)
	$Content/Plan.pressed.connect(_home_pressed)
	$Content/Profile.pressed.connect(_player)
	$Content/Guide.pressed.connect(_open_guide, CONNECT_DEFERRED)
	$Content/Recon.pressed.connect(_open_recon, CONNECT_DEFERRED)
	_start()


func _costume() -> void:
	if ProfileService.is_ready and ProfileService.slots.store.data.state.has("hero"):
		var look: int = ProfileService.slots.store.data.state.hero.look
		$Content.costume = preload("res://ui/player/sheet.gd").TINT[look]
		$Content.select($Content.weather)


func _player() -> void:
	if not $Content.visible or _running != null or not ProfileService.is_ready:
		return
	var status := ProfileService.collect()
	if status != OK:
		_failure(status)
		return
	var book := preload("res://ui/player/book.gd").new()
	book.name = "PlayerBook"
	$Content.hide()
	get_tree().quit_on_go_back = false
	book.closed.connect(func() -> void:
		get_tree().quit_on_go_back = true
		$Content.show()
		_costume()
		$Content/Profile.grab_focus()
	)
	add_child(book)


func _settings() -> void:
	if not $Content.visible or has_node("SoundSettings"):
		return
	var panel := preload("res://ui/audio/sound_panel.gd").new()
	panel.name = "SoundSettings"
	panel.sound = sound
	get_tree().quit_on_go_back = false
	$Content.hide()
	add_child(panel)
	panel.closed.connect(func() -> void:
		get_tree().quit_on_go_back = true
		$Content.show()
		$Content/Audio.grab_focus()
		_offer_restore()
	)


func _start(confirm := false) -> void:
	var result := ProfileService.initialize(confirm)
	$Content/Plan.disabled = result != OK
	$Content/Profile.disabled = result != OK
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
			_restore_m0 = dialog
	else:
		$Content/Status.text = "BOOT_RECOVERED" if confirm else ""
		## Wyłącznie dla testu aktualizacji AAB. Potwierdź odczyt danych z pamięci gry.
		if OS.has_feature("ll031_probe") and not confirm and ProfileService.is_ready:
			var store := ProfileService.slots.store
			var proof := JSON.stringify([store.id, store.rev, ProfileService.snapshot()]).sha256_text()
			var marker := FileAccess.open("user://ll031.ready", FileAccess.WRITE)
			if marker != null:
				marker.store_string(proof)
				marker.close()
	## Niezależny profil M1 ma pierwszeństwo przed dialogiem odzysku M0.
	if FileAccess.file_exists(SaveService.directory.path_join("recon/v2/index.json")):
		if ProfileService.open_recon() == OK and ProfileService.recon.resumed_visit:
			var active := ProfileService.recon
			if active.journey.counting():
				_running = active
			_show_notebook(active)
			_open_plan(true)
	_offer_restore()
	_costume()
	EventBus.boot_finished.emit(result)


func _offer_restore() -> void:
	if _restore_m0 != null and $Content.visible and _running == null:
		_restore_m0.popup_centered.call_deferred()
		_restore_m0 = null


func _home_pressed() -> void:
	## Zachowaj znaczenie przycisku z chwili dotknięcia, również przy 00:00.
	var id: String = _running.slots.store.data.visits.id if _running != null else ""
	_open_home_target.call_deferred(id)


func _open_home_target(id: String) -> void:
	if not $Content.visible:
		return
	if id.is_empty():
		if _running == null:
			_open_plan()
		return
	var active := ProfileService.recon
	if active == null or active.slots.store.data.visits.get("id") != id:
		return
	if active.journey.counting() or active.complete():
		_show_notebook(active)
		_open_plan(true)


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
	notebook.archived.connect(_open_archive)
	notebook.closed.connect(_close_recon)
	add_child(notebook)


func _close_recon() -> void:
	notebook.hide()
	notebook.queue_free()
	notebook = null
	get_tree().quit_on_go_back = true
	$Content.show()
	_offer_restore()


func _open_archive(id: String) -> void:
	if notebook != null and _running == null:
		_open_plan(true, id)


func _revise(id: String, step: int) -> void:
	var result := notebook.run.revise(id, step)
	if result != OK:
		_failure(result)
		return
	notebook._archive_page = -1
	_close_plan()
	_open_plan(true)


func _open_plan(practice := false, archive_id := "") -> void:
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
	if practice:
		screen.sound = sound
		sound.theme("M07")
	screen.visit_requested.connect(_visit)
	var report := active.report() if archive_id.is_empty() else active.archived(archive_id)
	var view := active.view
	if not archive_id.is_empty():
		view = active.View.new()
		view.resume(active.view.snapshot())
		if report.has("rows"):
			view.rows = report.rows.duplicate()
		elif not report.is_empty():
			## Starszy wpis nie zawiera historycznej mgły.
			report.erase("track")
	screen.setup(view)
	screen.practice = practice
	screen.revision_requested.connect(_revise)
	screen.log_panel.can_revise = practice and report.get("contract") == "ACTIVE" \
		and notebook.run.complete() and active.store.data.visits.id == report.get("visit_id")
	if archive_id.is_empty():
		screen.restore(active.store.data.state.draft, report)
	else:
		screen.show_report(report, {})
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
		sound.stop_effects()
		sound.theme("M10")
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
	sound.counting = true
	sound.stop_effects()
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
	if _running != null and _running.journey.remaining() != _shown:
		_tick()


func _tick() -> void:
	var left := _running.journey.remaining()
	var total: int = _running.slots.store.data.visits.duration_s
	_shown = left
	if countdown != null:
		countdown.display(left, total)
	$Content/Plan.disabled = false
	$Content/Profile.disabled = true
	Countdown.bar($Content/Plan, left, total)
	if notebook != null and notebook.sheet.has_node("Plan"):
		Countdown.bar(notebook.sheet.get_node("Plan"), left, total)
	if left > 0:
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
		_offer_retry(id)
		return
	_running = null
	sound.counting = false
	if ProfileService.is_ready:
		var collected := ProfileService.collect()
		if collected != OK:
			_failure(collected)
	$Content/Plan.disabled = not ProfileService.is_ready
	$Content/Profile.disabled = not ProfileService.is_ready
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
		_offer_restore()


func _offer_retry(id: String) -> void:
	var dialog := ConfirmationDialog.new()
	dialog.name = "RetryReveal"
	dialog.title = tr("SAVE_TITLE")
	dialog.dialog_text = tr("SAVE_FAILED")
	dialog.ok_button_text = tr("SAVE_RETRY")
	dialog.cancel_button_text = tr("SAVE_CANCEL")
	add_child(dialog)
	dialog.confirmed.connect(_retry_reveal.bind(id), CONNECT_ONE_SHOT)
	dialog.close_requested.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	dialog.confirmed.connect(dialog.queue_free)
	dialog.popup_centered()


func _retry_reveal(id: String) -> void:
	if _running != null and _running.slots.store.data.visits.id == id:
		_tick()
