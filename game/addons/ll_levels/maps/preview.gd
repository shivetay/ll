@tool
extends VBoxContainer

const Maps = preload("res://sim/maps/generator.gd")
const Canvas = preload("plan.gd")
const World = preload("res://sim/maps/world.gd")
const Check = preload("res://sim/maps/validation.gd")
const Trials = preload("res://sim/maps/trials.gd")
const Access = preload("res://sim/maps/approaches.gd")
const NAMES := ["tavern","merchant","workshop","market","inn","warehouse","guild",
	"manor","townhall","exchange","palace","castle"]
const SLOT_MODE := 5
const BOARD_MODE := 6
const Session = preload("res://solver/board_session.gd")
var board_job: Session
var board := preload("board_fields.gd").new()
const Candidate = preload("res://solver/map_candidate.gd")
var job: Candidate
var slot_panel := preload("slot_fields.gd").new()
var selection := {}
var access := OptionButton.new()
var door_report := {}
var comparison := {}
var profiles := preload("profile_fields.gd").new()
var mode := OptionButton.new()
var clock := HSlider.new()
var day := SpinBox.new()
var time := Label.new()
var legend := Label.new()
var notes := RichTextLabel.new()
var instance := {}
var entry_min := -1
var validation := ""
var chosen := Vector2i.ZERO
var generator := Maps.new()
var family := OptionButton.new()
var route := OptionButton.new()
var rank := SpinBox.new()
var number := SpinBox.new()
var close := Button.new()
var plan := Canvas.new()
var status := Label.new()
var world := {}
var lang: Translation


func _t(key: String) -> String:
	return lang.get_message("ED_MAP_"+key)


func _ready() -> void:
	set_process(false)
	visibility_changed.connect(func() -> void:
		if not is_visible_in_tree() and (job != null or board_job != null):
			_stop_search()
			refresh_view())
	size_flags_vertical = SIZE_EXPAND_FILL
	var tools := HFlowContainer.new()
	add_child(tools)
	close.text = _t("CLOSE")
	tools.add_child(close)
	for id: String in NAMES:
		family.add_item(_t(id.to_upper()))
	tools.add_child(family)
	rank.prefix = "K"
	rank.min_value = 1
	rank.max_value = 10
	tools.add_child(rank)
	number.prefix = _t("SEED")
	number.max_value = 2147483647
	number.value = 41
	number.custom_minimum_size.x = 205
	number.get_line_edit().expand_to_text_length = true
	tools.add_child(number)
	var next := Button.new()
	next.text = _t("NEXT")
	tools.add_child(next)
	for key in ["NONE","DIRECT","DETOUR"]:
		route.add_item(_t(key))
	tools.add_child(route)
	route.item_selected.connect(func(i: int) -> void:
		plan.route_index = i-1
		plan.queue_redraw())
	next.pressed.connect(func() -> void: number.value = (int(number.value)+1)%2147483648)
	family.item_selected.connect(func(_i: int) -> void: generate())
	for field in [rank,number]:
		field.value_changed.connect(func(_n: float) -> void: generate())
	for key in ["AUTHOR","PLAYER","SCOUT"]:
		mode.add_item(_t(key))
	tools.add_child(mode)
	mode.item_selected.connect(func(_i: int) -> void: refresh_view())
	for key in ["BASE_MAP","DOOR","DISCREET","NO_KIT","PROFILES","SLOT_MODE","BOARD_MODE"]:
		access.add_item(_t(key))
	tools.add_child(access)
	access.item_selected.connect(func(_i: int) -> void: generate())
	day.prefix = _t("DAY")
	day.max_value = 9999
	day.min_value = 1
	tools.add_child(day)
	day.value_changed.connect(func(_n: float) -> void: generate())
	profiles.setup(lang)
	add_child(profiles)
	profiles.changed.connect(generate)
	slot_panel.setup(lang)
	add_child(slot_panel)
	slot_panel.changed.connect(generate)
	slot_panel.search.pressed.connect(_search_slot)
	board.setup(lang)
	add_child(board)
	board.changed.connect(generate)
	board.search.pressed.connect(_search_board)
	board.picked.connect(_show_card)
	board.archive.compare.pressed.connect(_compare_trial)
	board.archive.restored.connect(_load_trial)
	board.archive.accepted.connect(_show_contract)
	board.refresh.started.connect(func() -> void:
		board.archive.lock(true)
		board_job = board.refresh.session
		board.search.disabled = true
		set_process(true))
	board.refresh.cancelled.connect(_stop_search)
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(status)
	var body := HBoxContainer.new()
	body.size_flags_vertical = SIZE_EXPAND_FILL
	add_child(body)
	body.add_child(plan)
	plan.size_flags_horizontal = SIZE_EXPAND_FILL
	plan.picked.connect(func(p: Vector2i) -> void:
		chosen = p
		refresh_view())
	body.add_child(notes)
	notes.custom_minimum_size.x = 280
	notes.selection_enabled = true
	var bar := HBoxContainer.new()
	add_child(bar)
	bar.add_child(time)
	bar.add_child(clock)
	clock.size_flags_horizontal = SIZE_EXPAND_FILL
	clock.max_value = 86399
	clock.step = 1
	clock.value = 18000
	clock.value_changed.connect(func(_n: float) -> void: refresh_view())
	legend.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(legend)
	generate()


func generate() -> void:
	_stop_search()
	var id: String = NAMES[family.selected]
	board.clear()
	profiles.lure.visible = id == "market" or access.selected == BOARD_MODE
	access.set_item_text(1,_t("OPEN" if id == "market" else "DOOR"))
	rank.set_block_signals(true)
	rank.min_value = 1
	rank.max_value = Maps.FAMILIES[id].limit
	rank.min_value = Maps.FAMILIES[id].get("min",1)
	rank.set_block_signals(false)
	entry_min = -1
	validation = ""
	door_report = {}
	comparison = {}
	selection = {}
	if access.selected in [SLOT_MODE,BOARD_MODE]:
		world = {}
		instance = {}
		refresh_view()
		return
	world = generator.build(id,int(rank.value),int(number.value))
	instance = World.populate(world,int(day.value))
	if not instance.is_empty() and access.selected == 4:
		chosen = world.target
		comparison = profiles.compare(instance)
		door_report = comparison.reference
		validation = _comparison_lines(comparison)
	elif not instance.is_empty() and access.selected > 0:
		chosen = world.target
		door_report = Access.run_reference(instance,access.selected != 3,access.selected == 2)
		validation = _door_lines(door_report)
	elif not instance.is_empty():
		chosen = world.target
		validation = _t("FEASIBILITY")+"\n"
		validation += _line(_t("CLIENT_CHECK"),Check.run(instance))
		var report := Trials.run(instance,{"scout":true})
		validation += _line(_t("SCOUT_CHECK"),report)
		var contact: String = instance.staff[0].id
		validation += _line(_t("CONTACT_CHECK") % contact,Check.run(instance,{"scout":true,"contact":contact}))
		if report.has("threshold"):
			validation += _trial_lines(report)
	if id == "market" and door_report.has("visit_world"):
		var view: Dictionary = comparison.get("player",{})
		if not view.has("visit_world"):
			view = door_report
		instance = view.visit_world
		entry_min = view.start_min
		clock.set_value_no_signal((entry_min%1440)*60)
	refresh_view()


func _search_slot() -> void:
	if job != null or access.selected != SLOT_MODE or mode.selected != 0:
		return
	generate()
	var state := profiles.state_for(int(day.value))
	job = slot_panel.begin(NAMES[family.selected],int(rank.value),int(number.value),
		state,state.minute+int(profiles.fields.LEFT.value))
	slot_panel.search.disabled = true
	set_process(true)
	refresh_view()


func _search_board() -> void:
	if board_job != null or access.selected != BOARD_MODE or mode.selected != 0:
		return
	generate()
	board.archive.lock(true)
	board_job = board.begin(int(number.value),profiles.state_for(int(day.value)),int(profiles.fields.LEFT.value))
	set_process(true)
	refresh_view()


func _compare_trial() -> void:
	if board_job != null or access.selected != BOARD_MODE or mode.selected != 0:
		return
	var saved := board.archive.saved_board()
	if saved.is_empty():
		return
	generate()
	## Tożsamość tablicy, czas i ochrona pochodzą z próby, reszta z formularza.
	var minute: int = board.archive.slots.store.data.state.minute
	number.set_value_no_signal(saved.seed)
	board.generation.set_value_no_signal(saved.generation.to_int())
	board.office.set_pressed_no_signal(saved.office)
	board.accepted.set_value_no_signal(saved.accepted)
	day.set_value_no_signal(Session.Clock.at(minute).day)
	profiles.fields.NOW.set_value_no_signal(minute%Session.Clock.DAY)
	profiles.fields.LEFT.set_value_no_signal(saved.duration)
	board.archive.lock(true)
	var sample := profiles.state_for(int(day.value))
	var original: Dictionary = board.archive.slots.store.data.state
	if sample.hero.guild == original.hero.guild:
		sample.profile.reputation = original.profile.reputation
	board_job = board.begin(saved.seed,sample,saved.duration)
	board.archive.track(board_job)
	board_job.restore(saved)
	set_process(true)
	refresh_view()


func _sync_trial() -> void:
	var s: Dictionary = board.archive.vault.store.data.state
	var b: Dictionary = s.board
	number.set_value_no_signal(b.seed)
	day.set_value_no_signal(Session.Clock.at(s.minute).day)
	board.heat.set_value_no_signal(s.profile.heat)
	board.losses.set_value_no_signal(s.billing.losses)
	board.accepted.set_value_no_signal(s.billing.accepted_random)
	board.wallet.set_value_no_signal(s.profile.gold)
	board.generation.set_value_no_signal(b.generation.to_int())
	board.office.set_pressed_no_signal(b.office)
	profiles.guild.select(s.hero.guild)
	profiles.lure.set_pressed_no_signal(s.hero.kit.get("lure",0) > 0)
	var hp: int = s.get("goods",{}).get("tools",{}).get("1",{}).get("hp",0)
	var values := {"LEVEL":s.profile.level,"HP":hp,"TIRED":s.fatigue,"NOW":s.minute%1440,"LEFT":b.duration}
	for key: String in values:
		profiles.fields[key].set_value_no_signal(values[key])


func _load_trial() -> void:
	generate()
	if board.archive.vault.calendar_closed:
		_sync_trial()
		board.archive.message.text = _t("CALENDAR_END")
		validation = board.archive.balance()
		refresh_view()
		return
	board_job = board.archive.vault.session
	board.archive.loading = true
	board.archive.lock(true)
	board.search.disabled = true
	set_process(true)
	refresh_view()


func _show_contract() -> void:
	generate()
	_sync_trial()
	var contract: Dictionary = board.archive.vault.active
	instance = contract.world
	world = instance.map
	chosen = world.target
	entry_min = contract.entry
	clock.set_value_no_signal((entry_min%1440)*60)
	board.archive.close.text = _t("CLOSE_TRIAL" if board.archive.vault.execution.is_empty() else "SETTLE_SIGNED")
	board.archive.close.show()
	board.archive.execute.visible = board.archive.vault.Signed.technical(board.archive.vault.store.path)
	board.archive.lock(false)
	board.archive.message.text = _t("SIGNED_TRIAL") % [contract.slot+1,contract.deadline]
	validation = board.archive.message.text+"\n"+_t("REWARD") % contract.offer.price.reward
	validation += "\n"+_t("PROTECTED" if contract.protected else "UNPROTECTED")
	if not board.archive.vault.execution.is_empty():
		validation = board.archive.describe()+"\n\n"+validation
	refresh_view()


func _advance_board() -> void:
	var loading := board.archive.loading
	if loading:
		board.archive.vault.advance()
	else:
		board_job.advance()
	if board_job.result.code == "SEARCHING":
		refresh_view()
		return
	if loading:
		if board.archive.vault.finish() != OK:
			_stop_search()
			board.archive.message.text = _t("RESERVE_REQUIRED" if not board.archive.vault.reserve.is_empty() else "SAVE_FAILED")
			refresh_view()
			return
		board.archive.track(board_job)
		_sync_trial()
	var completed := board_job
	var refreshing := board.refresh.busy
	_stop_search()
	if refreshing and completed.result.code != "BOARD_READY":
		board.refresh.update(_t(completed.result.code))
		return
	board.display(completed.result)
	if board.result.code == "BOARD_READY":
		var s := completed.snapshot()
		board.wallet.set_value_no_signal(s.wallet)
		board.generation.set_value_no_signal(s.generation)
		day.set_value_no_signal(Session.Clock.at(s.minute).day)
		profiles.fields.NOW.set_value_no_signal(s.minute%Session.Clock.DAY)
		board.refresh.published(completed)
		_show_card(0)
		if loading:
			board.archive.message.text = _t("TRIAL_LOADED")
		return
	validation = _t(board.result.code)
	if board.result.has("failed"):
		var failed: Dictionary = board.result.failed
		validation = slot_panel.report(failed,lang)
		if failed.get("slot") is int and failed.slot >= 0:
			validation = _t("SLOT")+" "+str(failed.slot+1)+"\n"+validation
	refresh_view()


func _show_card(index: int) -> void:
	if access.selected != BOARD_MODE or mode.selected != 0 or board.result.get("code") != "BOARD_READY":
		return
	selection = board.result.cards[index].selection
	board.archive.select(board.refresh.session,index)
	board.archive.lock(board_job != null)
	_show_selection(board.archive.balance()+board.details(index),board.result.cards[index].price.wallet)


func _stop_search() -> void:
	set_process(false)
	job = null
	if board_job != null:
		board_job.cancel()
	if board.refresh.busy:
		board.refresh.busy = false
		board.refresh.update()
	board_job = null
	board.archive.loading = false
	board.archive.lock(false)
	board.search.disabled = false
	slot_panel.search.disabled = false


func _process(_delta: float) -> void:
	if board_job != null:
		_advance_board()
		return
	if job == null:
		return
	job.advance()
	if job.result.code == "SEARCHING":
		refresh_view()
		return
	selection = job.result
	_stop_search()
	_show_selection("")


func _show_selection(prefix: String, wallet := 0) -> void:
	instance = selection.candidate.get("world",{})
	world = instance.get("map",{})
	comparison = selection.candidate.get("comparison",{})
	door_report = comparison.get("reference",{})
	validation = prefix+slot_panel.report(selection,lang)
	if not instance.is_empty():
		chosen = world.target
		entry_min = comparison.player.start_min
		clock.set_value_no_signal((entry_min%1440)*60)
		validation += "\n"+_comparison_lines(comparison,wallet)
	refresh_view()


func _comparison_lines(report: Dictionary, wallet := 0) -> String:
	var player: Dictionary = report.player
	var text := _t("AVAILABLE" if report.available else "BLOCKED")+"\n"
	text += (_t("PERSONAL") % wallet)+" · "+_t(player.code)+"\n"
	if player.has("threshold"):
		text += _t("PREP") % [player.scout_min,player.cost,player.fatigue]+"\n"
		text += _t("ONE_PLAN") % player.eligible+"\n"
		for plan: Dictionary in player.plans:
			text += _t(plan.method.to_upper())+" "+str(plan.entry)+" · %d/32 · %s" % [
				plan.hits,str(plan.margin_s)+" s" if plan.hits else "—"]
			if plan.failures.get("NPC_UNAVAILABLE",0) > 0:
				text += " · "+_t("NPC_UNAVAILABLE")
			if plan.method == "force":
				text += " · "+_t("AFTER") % plan.hp_after
				if plan.hp_max != plan.hp_after:
					text += "–%d" % plan.hp_max
			text += "\n"
		text += _rejections(player)
	return text+"\n"+_t("REFERENCE")+"\n"+_door_lines(report.reference)


func _door_lines(report: Dictionary) -> String:
	if not report.has("threshold"):
		return _line("A04" if family.selected == NAMES.find("market") else "A08",report)
	if report.version == Access.Market.VERSION:
		return _t("STALL") % [report.start_min/1440+1,_hour(report.start_min*60)]+"\n"+_trial_lines(report)+_rejections(report)
	var text := _t("DOOR_SOURCE") % [report.source,report.crossing.values().front()]+"\n"
	text += _t("DOOR_COST")+"\n"+_trial_lines(report)
	return text+_rejections(report)


func _rejections(report: Dictionary) -> String:
	var text := ""
	if not report.rejected.is_empty():
		text += "\n"+_t("REJECTED")+"\n"
	for item: Dictionary in report.rejected:
		var reason: String = item.reason
		if item.method == "distract" and reason == "DISCRETION":
			reason = "NO_NOISE"
		text += "%s · %s · %s\n" % [item.entry,_t(item.method.to_upper()),_t(reason)]
	return text


func _trial_lines(report: Dictionary) -> String:
	var limit: Dictionary = report.threshold
	var text := "\n"+_t("TRIAL_HEADER")+"\n"
	text += _t("TRIAL_LIMIT") % [Trials.Evidence.REQUIRED,Trials.Evidence.COUNT,limit.minutes]+"\n"
	for plan: Dictionary in report.plans:
		var margin := "%d s" % plan.margin_s if plan.hits > 0 else "—"
		if plan.has("method"):
			text += _t(plan.method.to_upper())+" "
		text += "%s · %d/%d · %s\n" % [plan.entry,plan.hits,Trials.Evidence.COUNT,margin]
	text += _t("TRIAL_ELIGIBLE") % [limit.eligible,limit.methods]+"\n"
	return text+_t("TRIAL_MISSING") % report.missing+"\n"


func _line(label: String, result: Dictionary) -> String:
	if result.plans.is_empty():
		var reason: String = result.code
		if reason in ["FACT_UNAVAILABLE","NPC_UNAVAILABLE","TIME_WINDOW","NO_PLAN","NO_DOOR"]:
			reason = _t(reason)
		return label+" · "+reason+"\n"
	var best := 0
	for plan: Dictionary in result.plans:
		best = maxi(best,plan.route_margin_s if plan.has("route_margin_s") else plan.margin_s)
	return label+" · "+_t("ROUTES_OK") % [result.plans.size(),best]+"\n"


static func _hour(seconds: int) -> String:
	var minutes := (seconds/60+300)%1440
	return "%02d:%02d" % [minutes/60,minutes%60]


func refresh_view() -> void:
	var author := mode.selected == 0
	access.visible = author
	var whole := access.selected == BOARD_MODE
	var slot := access.selected == SLOT_MODE or whole
	board.visible = author and whole
	family.visible = not whole
	rank.visible = not whole
	if (job != null and (access.selected != SLOT_MODE or not author)) or (board_job != null and (not whole or not author)):
		_stop_search()
	profiles.visible = author and (access.selected == 4 or slot)
	profiles.knowledge.visible = not slot
	slot_panel.visible = author and access.selected == SLOT_MODE
	number.prefix = _t("PROFILE_SEED" if slot else "SEED")
	route.visible = author and access.selected == 0
	plan.route_index = route.selected-1 if route.visible else -1
	plan.door_cells = door_report.get("crossing",{}).values() if author else []
	plan.key_zone = door_report.get("source") if author else null
	clock.get_parent().visible = author and not instance.is_empty()
	notes.text = ""
	plan.people.clear()
	plan.world = {}
	plan.queue_redraw()
	legend.text = ""
	if instance.is_empty():
		time.text = ""
		clock.set_value_no_signal(0)
		if board_job != null:
			var progress := board_job.progress()
			status.text = _t("BOARD_PROGRESS") % progress if not progress.is_empty() else _t(board_job.result.code)
		elif whole and author:
			status.text = _t("RUN_BOARD" if board.result.is_empty() else board.result.code)
			notes.text = validation
		elif job != null:
			status.text = _t("SEARCHING") % [job.result.attempts.size(),Candidate.LIMIT]
		elif slot:
			status.text = _t("RUN_SLOT" if author and selection.is_empty() else "EMPTY_SLOT")
			if author:
				notes.text = validation
		else:
			status.text = _t("ERROR")
		return
	var goal := _t(world.family.to_upper()+"_GOAL")
	var start: int = (instance.day-1)*1440
	if not author:
		var scouted := mode.selected == 2
		# Autor może nadal ocenić wzorzec, ale jego dowód nie należy do profilu.
		if access.selected == 4 and world.family == "market" and not comparison.player.has("visit_world"):
			scouted = false
		var minute: int = entry_min if entry_min >= 0 else start+(720 if scouted else 0)
		var proof: Array = []
		if scouted:
			proof = instance.facts if slot else World.scout(instance)
		var sketch := World.player(instance,minute,proof)
		plan.world = sketch
		status.text = _t("CLIENT") % [goal,sketch.entries.size()]
		legend.text = _t("PROOF" if scouted else "SKETCH")
		if entry_min >= 0 and scouted:
			legend.text = _t("ENTRY_PROOF") % [instance.day,_hour(minute*60)]
		for actor: Dictionary in sketch.staff:
			notes.text += "%s · %s\n%s – %s\n" % [actor.id,_t(actor.id),_hour(actor.start),_hour(actor.end)]
		return
	plan.world = world
	plan.selected = chosen
	var now := start*60+int(clock.value)
	time.text = (_t("DAY")+" "+str(instance.day)+" · " if entry_min >= 0 else "")+_hour(now)+" · %02d s" % (now%60)
	legend.text = _t("LEGEND")+"   "+_t("PICK")
	status.text = _t("INFO") % [goal,world.rooms.size(),world.edges,world.entries.size(),world.signature.left(16)]
	var room: Dictionary = world.rooms[chosen]
	notes.text = validation+"\n%s  ·  %s %s\n" % [_t("ITEMS"),room.id,room.variant]
	for ref: String in instance.objects:
		var item: Dictionary = instance.objects[ref]
		if item.room == chosen:
			notes.text += "%s %s  %s\n" % [item.type,_t(item.type),item.cell-chosen*12]
	notes.text += "\n"+_t("CAST")+"\n"
	for actor: Dictionary in instance.staff:
		var state := World.at(actor,now)
		if not state.is_empty():
			plan.people.append(state.cell)
		var post: Dictionary = instance.objects[actor.object]
		notes.text += "%s · %s  /  %s %s\n" % [actor.id,_t(actor.id),post.type,post.room]
		notes.text += "%s – %s   %s\n" % [_hour(actor.blocks[1].start),_hour(actor.blocks[3].end),
			_t(state.get("kind","absent").to_upper())]
		if post.room == chosen:
			for block: Dictionary in actor.blocks:
				notes.text += "  %s · %s · %d s\n" % [_hour(block.start),_t(block.kind.to_upper()),block.end-block.start]
