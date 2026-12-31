extends Node

const Deal = preload("offline/player_contract.gd")
const Billing = preload("res://meta/settlement.gd")
const Signature = preload("offline/signature_run.gd")
const Economy = preload("res://meta/economy.gd")
const Player = preload("res://meta/player.gd")
const Run = preload("offline/recon_run.gd")
const Slots = preload("offline/slots.gd")
const Journey = preload("offline/journey.gd")
var recon: Run:
	set(value):
		if recon != null:
			recon.restarted.disconnect(_close_echo)
		recon = value
		if recon != null:
			recon.restarted.connect(_close_echo)
var recon_can_restore := false
var recon_error := OK
var _uncertain_recon := false
var _slot := 0
var slots: Slots
var journey: Journey
var is_ready: bool:
	get:
		return journey != null


func initialize(confirm := false, slot := 0) -> Error:
	journey = null
	recon = null
	recon_can_restore = false
	recon_error = OK
	_uncertain_recon = false
	slots = Slots.new(SaveService)
	var result := slots.open(slot, confirm)
	if result != OK:
		return result
	var active := Journey.new(slots.store)
	result = active.load_scenario()
	if result == OK:
		result = active.resume()
	if result != OK:
		return result
	journey = active
	_slot = slot
	Economy.left(slots.store.data.state.get("goods",{}).get("session",{}))
	EventBus.profile_loaded.emit()
	return OK


func snapshot() -> Dictionary:
	return slots.store.data.state.profile.duplicate(true) if is_ready else {}


func draft() -> Dictionary:
	return slots.store.data.state.draft.duplicate(true) if is_ready else {}


func open_recon(confirm := false) -> Error:
	recon = null
	var candidate := Run.new()
	var status := candidate.open(SaveService, confirm)
	recon_can_restore = candidate.slots.can_restore
	recon_error = status
	if status != OK:
		return status
	if is_ready:
		if not candidate.journey.counting() and slots.store.data.state.has("hero"):
			status = _collect_history(candidate.slots.store.data.visits)
			if status != OK:
				recon_error = status
				return status
		candidate.journey.attach(slots.store)
	recon = candidate
	_uncertain_recon = false
	return OK


## Po awarii zapisu profilu ponowienie odczyta już zapisaną wizytę.
## Do tego czasu licznik, poczta i archiwum widzą wyłącznie stan ukryty.
func reveal_recon(run: Run, id: String) -> Error:
	if run != recon or not run.journey.counting() or run.journey.remaining() > 0:
		return ERR_BUSY
	var current := run.slots.store
	if current.data.visits.id != id:
		return ERR_BUSY
	var staged: Journey.Store = current.stage_reveal()
	var candidate := Journey.new(staged)
	var status := candidate.resume()
	if status == ERR_BUSY:
		staged = run.slots.committed_store(0,current.data.ledger.seq+1,{"reveal":id})
		if staged == null:
			return ERR_BUSY
		candidate = Journey.new(staged)
	elif status != OK:
		return status
	if staged.data.visits.phase != "revealed" or staged.data.visits.id != id:
		return ERR_FILE_CORRUPT
	status = candidate.load_scenario()
	if status != OK:
		return status
	if is_ready:
		if slots.store.data.state.has("hero"):
			status = _collect_history(staged.data.visits)
			if status != OK:
				return status
		candidate.attach(slots.store)
	run.slots.store = staged
	run.journey = candidate
	Journey.Clock.finish(id)
	return OK


func active(practice: bool) -> Journey:
	if not practice:
		return journey
	if recon == null:
		return null
	if is_ready:
		recon.journey.attach(slots.store)
	return recon.journey


func visit(plan: Dictionary, dry: bool, practice := false, confirmed: Dictionary = {}) -> Error:
	if _uncertain_recon or (is_ready and (Signature.pending(slots.store.data.state) or slots.store.data.state.has("theft"))):
		return ERR_BUSY
	if recon != null and recon.journey != null and recon.slots.store.data.visits.phase in ["intent", "committed_hidden"]:
		return ERR_BUSY
	if (practice and recon == null) or (not practice and not is_ready):
		return ERR_UNCONFIGURED
	## Historia pozostaje źródłem rozliczeń także po powrocie do szkicu.
	if practice and is_ready and not dry:
		if Player.Contract.active(slots.store.data.state) or Slots.Store.BoardRecord.active(slots.store.data.state):
			return ERR_ALREADY_IN_USE
		var status := collect()
		if status != OK:
			return status
		status = training_tick()
		if status != OK:
			return status
	var current := active(practice)
	if practice and is_ready and not confirmed.is_empty() and confirmed != slots.store.token():
		return ERR_SKIP
	var result := current.prepare(plan, dry)
	if result == OK:
		result = current.resume()
	## Po podmianie manifestu w pamięci może wciąż być szkic.
	if practice and result == ERR_BUSY:
		_uncertain_recon = true
	return result


func locked_pick() -> String:
	if recon == null or not is_ready:
		return ""
	var v: Dictionary = recon.slots.store.data.visits
	if v.phase not in ["intent","committed_hidden"] or v.get("player",{}).get("id") != slots.store.id:
		return ""
	return v.player.get("gear",{}).get("pick","")


func training_tick(checkpoint := false) -> Error:
	if not is_ready:
		return OK
	var store := slots.store
	var session: Dictionary = store.data.state.get("goods",{}).get("session",{})
	if session.is_empty():
		return OK
	var ms := Economy.left(session)
	if ms > 0 and (not checkpoint or ms == session.ms):
		return OK
	var next := store.snapshot()
	var g: Dictionary = next.state.goods
	if ms == 0:
		Player.reward(next.state, session.xp, 0)
		g.form = {"id":session.id, "card":session.card}
		g.session = {}
	else:
		g.session.ms = ms
	var status := _publish_player(next, {"training":session.id, "remaining":ms})
	if status == OK:
		Economy.starts.erase(session.id)
		if ms > 0:
			Economy.left(g.session)
	return status


func k4_plan() -> Dictionary:
	return Signature.plan(slots.store.data.state,slots.store.id)


func main_occupied() -> bool:
	if is_ready and Slots.Store.BoardRecord.active(slots.store.data.state):
		return true
	if recon == null:
		return recon_error != OK
	var data := recon.slots.store.data
	if data.visits.phase == "draft" and data.state.get("storm",{}).get("owner") == slots.store.id:
		return true
	if not data.state.has("parent_visit") and not recon.complete():
		return false
	var entry: Dictionary = data.visits.history.back()
	return not entry.get("abandoned",false) and entry.report.get("contract") == "ACTIVE" \
		and recon.journey.owns_report(entry.report)


func change(command: Array, expected: Dictionary) -> Error:
	if not is_ready or slots.store.token() != expected or command.is_empty() or _uncertain_recon or slots.store.data.state.has("theft"):
		return ERR_BUSY
	## Zapisany wynik K4 należy do profilu i nie wymaga odczytu oddzielnego slotu M1.
	var reveal := command.slice(0,2) == ["k4","reveal"] and Signature.pending(slots.store.data.state)
	var city: bool = command[0] in ["city","stock","tell","library","study","contract","layout","k4"]
	var economic: bool = command[0] in Economy.COMMANDS or city or command[0] == "rest"
	if economic and not reveal and recon == null and FileAccess.file_exists(SaveService.directory.path_join("recon/v2/index.json")):
		return ERR_BUSY
	if recon != null:
		var phase: String = recon.slots.store.data.visits.phase
		if phase == "intent" or (phase == "committed_hidden" and (not economic or city)):
			return ERR_BUSY
		if economic and phase in ["revealed", "draft"]:
			if collect() != OK or slots.store.token() != expected:
				return ERR_BUSY
	var store := slots.store
	var next := store.snapshot()
	var s: Dictionary = next.state
	if command[0] != "create" and not s.has("hero"):
		return ERR_UNCONFIGURED
	if Signature.pending(s) and command.slice(0,2) != ["k4","reveal"]:
		return ERR_BUSY
	var was_active := Player.Contract.active(s)
	var accepted := false
	match command:
		["rest"]:
			var clock := Player.Contract.Solo.new(s.minute,s.fatigue,s.profile.gold)
			if not was_active and s.fatigue > 0 and clock.act("rest"):
				s.minute = clock.minute
				s.fatigue = clock.fatigue
				accepted = true
		["layout",var id,var yard] when id is String and yard is bool:
			accepted = Signature.choose(s,id,yard,store.id)
		["k4",var op,var id,var plan] when op is String and id is String and plan is Dictionary:
			accepted = Signature.change(s,store.id,id,op,plan)
		["create", var title, var origin, var look]:
			accepted = Player.create(s, title, origin, look)
		["contract",var op,var target] when op is String and target is String:
			if op != "accept" or not main_occupied():
				accepted = Player.Contract.apply(s,op,target,"%s-%d" % [store.id,next.ledger.seq+1])
				if accepted and op == "scout" and s.has("k4") and not s.k4.draft.is_empty():
					if s.k4.draft.start_min < s.minute:
						s.k4.draft.start_min = Signature.suggested(s)
		["study",var op,var id,var sign] when op is String and id is int and sign is int:
			accepted = Player.Study.apply(s,op,id,sign)
		["library",var key,var yard] when key is String and yard is bool:
			accepted = Player.Library.apply(s,key,yard)
		["stock","open"]:
			if Player.City.allowed(s) and not s.has("delivery"):
				Player.Stock.sync(s,store.id)
				accepted = true
		["stock",var op,var item] when op is String and item is String:
			accepted = Player.Stock.apply(s,op,item)
		["tell",var id,var who] when id is String and who is String:
			accepted = Player.Echo.tell(s,id,who)
		["city", var key] when key is String:
			accepted = Player.City.apply(s,key)
		["buy", var path, var grade]:
			accepted = Player.buy(s, path, grade)
		["reset"]:
			accepted = Player.reset(s)
		["trial", var path, var plan]:
			accepted = Player.trial(s, path, plan)
		_:
			if economic:
				accepted = Economy.apply(s, command, locked_pick(), "%s-%d" % [store.id, next.ledger.seq + 1])
	if not accepted:
		return ERR_INVALID_DATA
	if was_active and not Player.Contract.active(s):
		Billing.close(s)
	if command.slice(0,2) == ["contract","scout"]:
		s.profile.heat = maxi(0,s.profile.heat - Billing.activity(s,720))
	var result := _publish_player(next, {"player": command})
	if result == OK and command.slice(0,2) == ["k4","launch"]:
		Signature.Clock.start(s.k4.pending.id)
	if result == OK and command[0] == "train":
		Economy.left(s.goods.session)
	return result


## Poczta należy do slotu. Odtworzenie raportu nie zmienia dziennika ani ziarna M1.
func mark_read(id: String, expected: Dictionary) -> Error:
	if not is_ready or recon == null or _uncertain_recon or slots.store.token() != expected:
		return ERR_BUSY
	var visits: Dictionary = recon.slots.store.data.visits
	if visits.phase in ["intent", "committed_hidden"]:
		return ERR_BUSY
	for entry: Dictionary in visits.history:
		if entry.id != id or entry.report.dry:
			continue
		if recon.journey.was_read(entry):
			return OK
		var next := slots.store.snapshot()
		if not next.state.has("read_reports"):
			next.state.read_reports = {}
		next.state.read_reports[id] = true
		return _publish_player(next, {"read": id})
	return ERR_DOES_NOT_EXIST


## Reset nie może przyspieszać zaległego rozliczenia sprzętu i formy.
## Brakujące wpisy i nieudany zapis obsłuży zwykłe collect() z historii M1.
func _close_echo() -> void:
	if not is_ready or _uncertain_recon:
		return
	var entry: Dictionary = recon.slots.store.data.visits.history.back()
	if not entry.get("abandoned",false) or not recon.journey.owns_report(entry.report):
		return
	var next := slots.store.snapshot()
	var billed := Billing.abandon(next.state,entry.id)
	if Player.Echo.abandon(next.state,entry.id) or billed:
		_publish_player(next, {"abandoned":entry.id})


## Dziennik ukończonych wizyt M1 jest trwałym źródłem wypłat po wznowieniu.
func collect() -> Error:
	if not is_ready or _uncertain_recon:
		return ERR_BUSY
	if recon == null or recon.journey == null or not slots.store.data.state.has("hero"):
		return OK
	return _collect_history(recon.slots.store.data.visits)


func _collect_history(visits: Dictionary) -> Error:
	if visits.phase in ["intent", "committed_hidden"]:
		return ERR_BUSY
	var store := slots.store
	var next := store.snapshot()
	var s: Dictionary = next.state
	var receipts := []
	var previous := ""
	for entry: Dictionary in visits.history:
		var r: Dictionary = entry.report
		if r.dry or not r.has("player") or r.player.id != store.id:
			previous = ""
			continue
		var changed := Economy.settle(s, r, entry.id)
		if changed:
			var active_before := Player.Contract.active(s)
			Player.City.return_home(s,r)
			if active_before:
				Billing.close(s)
			if r.player.has("billing"):
				Billing.visit(s,r)
			var before_hugo: int = s.profile.gold
			Player.Library.settle(s,r)
			if s.profile.gold != before_hugo and s.get("billing",{}).get("entries",{}).has(entry.id):
				var bill: Dictionary = s.billing.entries[entry.id]
				bill.hugo = s.profile.gold - before_hugo
				bill.after[0] = s.profile.gold
			Player.Study.advance(s,r.get("contract",""))
			Player.Echo.record(s,r,previous)
		if entry.get("abandoned",false):
			var billed := Billing.abandon(s,entry.id)
			if Player.Echo.abandon(s,entry.id) or billed:
				changed = true
		previous = entry.id
		if not r.player.has("billing") and r.get("contract") == "DONE" and not s.hero.awards.has(entry.id):
			var low: bool = r.player.level >= 5
			Player.reward(s, 21 if low else 42, 4 if low else 8, 39 if low else 65)
			s.hero.awards[entry.id] = true
			changed = true
		if changed:
			Player.Stock.sync(s,store.id)
			receipts.append(entry.id)
	if receipts.is_empty():
		return OK
	return _publish_player(next, {"completed": receipts})


## Po utracie odpowiedzi sprawdź tożsamość profilu i skrót operacji z dysku.
func _publish_player(next: Dictionary, request: Dictionary) -> Error:
	var current := slots.store
	var seq: int = next.ledger.seq + 1
	var result := current.commit(seq, request, next, {})
	if result != ERR_BUSY:
		return result
	var fresh := slots.committed_store(_slot, seq, request)
	if fresh == null:
		return ERR_BUSY
	var restored := Journey.new(fresh)
	if restored.load_scenario() != OK:
		return ERR_BUSY
	slots.store = fresh
	journey = restored
	if recon != null and recon.journey != null:
		recon.journey.attach(slots.store)
	return OK


func player_board(expected := {}, keep := -1) -> Error:
	const Board = preload("offline/player_board.gd")
	if not is_ready or _uncertain_recon or main_occupied():
		return ERR_BUSY
	if expected.is_empty():
		return Board.open(slots.store,_publish_player)
	return Board.refresh(slots.store,expected,keep,_publish_player)


func sign_offer(expected: Dictionary, index: int) -> Error:
	if not is_ready or _uncertain_recon or main_occupied():
		return ERR_BUSY
	return Deal.sign_offer(slots.store,expected,index,_publish_player)


func abandon_offer(expected: Dictionary, id: String) -> Error:
	if not is_ready or _uncertain_recon:
		return ERR_BUSY
	return Deal.abandon(slots.store,expected,id,_publish_player)


func plan_offer(expected: Dictionary, id: String, entry: Array, via: Array) -> Error:
	if not is_ready or _uncertain_recon or slots.store.token() != expected:
		return ERR_BUSY
	return Deal.save_route(slots.store,expected,id,entry,via,_publish_player)


func select_lot(expected: Dictionary, id: String, mask: int) -> Error:
	if not is_ready or _uncertain_recon or slots.store.token() != expected:
		return ERR_BUSY
	return Deal.select_lot(slots.store,expected,id,mask,_publish_player)


func launch_offer(expected: Dictionary, id: String) -> Error:
	if not is_ready or _uncertain_recon or slots.store.token() != expected:
		return ERR_BUSY
	return Deal.launch(slots.store,expected,id,_publish_player)


func reveal_offer(expected: Dictionary, id: String) -> Error:
	if not is_ready:
		return ERR_BUSY
	return Deal.reveal(slots.store,expected,id,_publish_player)
