extends Control

const Countdown = preload("countdown_panel.gd")
const Run = preload("res://core/offline/recon_run.gd")
const Services = preload("services.gd")
var hub: Services
var _read_id := ""
var _reader := {}
var _return_to_hub := false
var _study_return := {}
var countdown: Countdown
var _running: Run
var _shown := -1
var _training_elapsed := 0.0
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
	$Content/Services.pressed.connect(_services)
	$Content.visibility_changed.connect(_refresh_services)
	$Content/Guide.pressed.connect(_open_guide, CONNECT_DEFERRED)
	$Content/Recon.pressed.connect(_open_recon, CONNECT_DEFERRED)
	_start()


func _costume() -> void:
	if ProfileService.is_ready and ProfileService.slots.store.data.state.has("hero"):
		var look: int = ProfileService.slots.store.data.state.hero.look
		$Content.costume = preload("res://ui/player/sheet.gd").TINT[look]
		$Content.select($Content.weather)


func _refresh_services() -> void:
	$Content/Services.disabled = not ProfileService.is_ready
	var count := ProfileService.recon.unread() if ProfileService.recon != null else 0
	$Content/Services.text = tr("REC_BACK") + ("  ◆ %d" % count if count > 0 else "")
	if hub != null:
		hub.draw_page()


func _services() -> void:
	if not $Content.visible or not ProfileService.is_ready:
		return
	$Content.hide()
	get_tree().quit_on_go_back = false
	hub = Services.new()
	hub.navigate.connect(_service_target)
	add_child(hub)
	var bookmark := _study_return
	_study_return = {}
	if bookmark.get("owner") == ProfileService.slots.store.id and hub.run != null and not hub.running:
		var notes: Array = hub.run.panel().notes
		hub.study.open(hub,3,maxi(0,notes.find(bookmark.note)))


func _service_target(target: String, path: int) -> void:
	if hub == null:
		return
	if target == "Info" and hub.page == "Study" and hub.run != null:
		var notes: Array = hub.run.panel().notes
		if hub.study.index in range(notes.size()):
			_study_return = {"owner":ProfileService.slots.store.id,"note":notes[hub.study.index]}
	hub.hide()
	hub.queue_free()
	hub = null
	get_tree().quit_on_go_back = true
	$Content.show()
	if target == "Back":
		$Content/Services.grab_focus()
		return
	if target in ["Book","Skills","Trial"]:
		_player(target, path)
		_return_to_hub = not $Content.visible
		return
	_open_recon(false, true)
	if notebook == null:
		return
	if _running != null:
		if target == "Table":
			_open_plan(true)
		return
	match target:
		"Table": _open_plan(true)
		"Castle", "Yard", "Reset": notebook.show_offering(target == "Yard")
		"Reports":
			notebook._archive_to(0)
			notebook.refresh()


func _return_home() -> void:
	get_tree().quit_on_go_back = true
	$Content.show()
	if _return_to_hub:
		_return_to_hub = false
		_services()


func _player(target := "Book", path := -1) -> void:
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
		_return_home()
		_costume()
		if $Content.visible:
			$Content/Profile.grab_focus()
	)
	add_child(book)
	if book.state.has("hero"):
		if target == "Skills":
			book._go("skills")
		elif target == "Trial" and path in range(9) and book.state.ranks[path] == 5 and not book.state.hero.mastered[path]:
			book.path = path
			book._go("trial")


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
	var trained := ProfileService.is_ready and is_same(ProfileService.slots.store.data.state.get("trained"), true)
	## Niezależny profil M1 ma pierwszeństwo przed dialogiem odzysku M0.
	if FileAccess.file_exists(SaveService.directory.path_join("recon/v2/index.json")):
		if ProfileService.open_recon() == OK and ProfileService.recon.resumed_visit:
			var active := ProfileService.recon
			if active.journey.counting():
				_running = active
			_return_to_hub = trained
			_show_notebook(active)
			_open_plan(true)
	if trained and notebook == null:
		_services()
	_offer_restore()
	_costume()
	_refresh_services()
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


func _open_recon(confirm := false, from_hub := false) -> void:
	if not $Content.visible:
		return
	if _running != null:
		_return_to_hub = from_hub
		_show_notebook(_running)
		return
	var result := ProfileService.open_recon(confirm)
	if result != OK:
		if ProfileService.recon_can_restore and not confirm:
			var dialog := ConfirmationDialog.new()
			dialog.title = tr("SAVE_TITLE")
			dialog.dialog_text = tr("SAVE_RESTORE")
			dialog.ok_button_text = tr("SAVE_CONFIRM")
			dialog.cancel_button_text = tr("SAVE_CANCEL")
			add_child(dialog)
			dialog.confirmed.connect(_open_recon.bind(true, from_hub), CONNECT_ONE_SHOT)
			if from_hub:
				dialog.canceled.connect(_services, CONNECT_ONE_SHOT)
			dialog.confirmed.connect(dialog.queue_free)
			dialog.canceled.connect(dialog.queue_free)
			dialog.popup_centered()
		elif from_hub:
			_services()
			if ProfileService.recon_error == OK:
				_failure(result)
		else:
			$Content/Status.text = "BOOT_NEWER" if result == ERR_UNAVAILABLE else "BOOT_ERROR"
		return
	_return_to_hub = from_hub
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
	_return_home()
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
		if archive_id.is_empty() and notebook.run.slots.store.data.visits.phase == "draft" and not ProfileService.active(true).can_edit():
			var dialog := AcceptDialog.new()
			dialog.dialog_text = tr("ECHO_OWNER")
			add_child(dialog)
			dialog.confirmed.connect(dialog.queue_free)
			dialog.canceled.connect(dialog.queue_free)
			dialog.popup_centered()
			return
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
	if practice and ProfileService.is_ready and not report.is_empty() and not report.dry:
		_reader = ProfileService.slots.store.token()
		_read_id = archive_id if not archive_id.is_empty() else active.store.data.visits.id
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
		and active.owns_report(report) and notebook.run.complete() and active.store.data.visits.id == report.get("visit_id")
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
		_training(true)


func _close_plan() -> void:
	if _flush() != OK:
		return
	if not _read_id.is_empty():
		var status := ProfileService.mark_read(_read_id, _reader)
		_reader = {}
		_read_id = ""
		if status != OK:
			_failure(status)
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
	if screen.practice and _training(false, true):
		return
	var draft := screen.draft()
	var active := ProfileService.active(screen.practice)
	if active.store.data.visits.phase == "revealed" and _flush() != OK:
		return
	var confirmed := ProfileService.slots.store.token() if screen.practice and ProfileService.is_ready else {}
	var result := ProfileService.visit(draft, dry, screen.practice, confirmed)
	if result == ERR_ALREADY_IN_USE and screen.practice and ProfileService.Player.Contract.active(ProfileService.slots.store.data.state):
		var dialog := AcceptDialog.new()
		dialog.dialog_text = tr("K4_BUSY")
		dialog.visibility_changed.connect(func() -> void:
			if not dialog.visible:
				dialog.queue_free())
		add_child(dialog)
		dialog.popup_centered()
		return
	if result == ERR_SKIP:
		screen.tools.open_bag()
		screen._refresh()
		return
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
	if screen.practice and ProfileService.is_ready and not dry:
		_reader = ProfileService.slots.store.token()
		_read_id = active.store.data.visits.id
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


func _training(checkpoint := false, launching := false) -> bool:
	if not ProfileService.is_ready:
		return false
	var store := ProfileService.slots.store
	var session: Dictionary = store.data.state.get("goods",{}).get("session",{})
	if session.is_empty():
		return false
	var left := ProfileService.Economy.left(session)
	if left > 0 and not checkpoint and session.ms - left < 30000:
		if hub != null:
			hub.shop.update(hub)
		return false
	var base := store.token()
	var book := get_node_or_null("PlayerBook")
	var status := ProfileService.training_tick(true)
	if status != OK:
		if not has_node("TrainingError"):
			var dialog := AcceptDialog.new()
			dialog.name = "TrainingError"
			dialog.dialog_text = tr("SAVE_FAILED")
			add_child(dialog)
			dialog.confirmed.connect(dialog.queue_free)
			dialog.popup_centered()
		return true
	var active := ProfileService.slots.store
	if active.rev != base.rev:
		var finished: bool = active.data.state.goods.session.is_empty()
		if _reader == base:
			_reader = active.token()
		if book != null and book.expected == base:
			book.expected = active.token()
			book.state = active.data.state
			if finished and book.page != "create":
				book.draw_page()
		if hub != null:
			if hub.signature.screen != null and hub.signature.token == base:
				hub.signature.token = active.token()
			if hub.page == "Confirm" and finished:
				hub._back()
			elif hub.page == "Confirm" and hub.shop.expected == base:
				hub.shop.expected = active.token()
				hub.state = active.data.state
			else:
				hub.draw_page()
		if finished and screen != null and screen.practice and (screen._report.is_empty() or screen._memory_trial):
			ProfileService.active(true)
			if screen._report.is_empty():
				if launching or screen.tools.panel == "confirm_launch":
					screen.tools.open_bag()
				screen._refresh()
			return true
	if hub != null:
		hub.shop.update(hub)
	return false


func _process(_delta: float) -> void:
	_training_elapsed += _delta
	if _training_elapsed >= 1.0:
		_training_elapsed = 0.0
		_training()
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
	if hub != null:
		hub.tick(left, total)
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
			if ProfileService.is_ready:
				fresh.journey.attach(ProfileService.slots.store)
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
	_refresh_services()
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
