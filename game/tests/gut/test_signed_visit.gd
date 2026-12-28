extends GutTest

const Slots = preload("res://core/offline/slots.gd")
const Vault = preload("res://solver/board_vault.gd")
const INPUT := {"profile_seed":41,"generation":0,"office_ii":false,"deadline_min":3840}
var slots: Slots


func before_each() -> void:
	slots = Slots.new(null)
	slots.root = "user://ll_levels/offer_preview/test_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	assert_eq(slots.open(0),OK)
	var next := slots.store.snapshot()
	assert_true(Slots.Store.Player.create(next.state,"Runa",2,0))
	next.state.trained = true
	Slots.Store.Player.reward(next.state,0,100)
	next.state.profile.heat = 75
	assert_eq(slots.store.commit(1,{"setup":true},next,{}),OK)
	var vault := Vault.new(slots.store)
	assert_eq(vault.begin(INPUT),OK)
	assert_eq(vault.finish(),OK)
	assert_eq(vault.accept(0),OK)


func after_each() -> void:
	Slots.Disk.purge(slots.root)


func _load() -> Vault:
	assert_eq(slots.open(0),OK)
	var vault := Vault.new(slots.store)
	assert_eq(vault.resume(),OK)
	return vault


func test_signed_visit_is_published_once_without_settlement() -> void:
	var vault := _load()
	var before := slots.store.snapshot()
	var id: String = vault.active.id
	vault.active.world.clear()
	assert_eq(vault.execute_preview(id),OK)
	if is_failing():
		return
	var report := vault.execution.duplicate(true)
	assert_eq(report.contract,id)
	assert_eq(report.method,vault.active.offer.method)
	assert_eq(report.start,1680)
	assert_eq(report.finish,3120)
	assert_eq(report.fatigue,6)
	assert_eq(report.run.code,"SUCCESS")
	assert_eq_deep(slots.store.data.state,before.state)
	assert_eq_deep(slots.store.data.visits,before.visits)
	assert_eq(slots.store.rev,before.base.rev+1)
	var token := slots.store.token()
	vault.execution.run.clear()
	assert_eq(vault.execute_preview(id),OK)
	assert_eq_deep(vault.execution,report)
	var restored := _load()
	assert_eq_deep(restored.execution,report)
	assert_eq(restored.execute_preview(id),OK)
	assert_eq(slots.store.token(),token)
	assert_eq(restored.close_preview(id),OK)
	assert_eq(restored.finish(),OK)
	assert_true(restored.execution.is_empty())
	assert_ne(restored.execute_preview(id),OK)


func test_cuts_before_publication_keep_contract_and_no_result() -> void:
	var vault := _load()
	var id: String = vault.active.id
	var before := slots.store.snapshot()
	for cut in ["before","state","visits","ledger","manifest","previous"]:
		slots.store.cut = cut
		assert_ne(vault.execute_preview(id),OK,cut)
		assert_eq(vault.execution,{},cut)
		vault = _load()
		assert_eq_deep(slots.store.snapshot(),before)
		assert_eq(vault.execution,{},cut)
	assert_eq(vault.execute_preview(id),OK)


func test_lost_response_reopens_result_and_rejects_stale_writer() -> void:
	var stale := _load()
	var vault := _load()
	var id: String = vault.active.id
	var rev := slots.store.rev
	assert_ne(vault.execute_preview(id+"x"),OK)
	slots.store.cut = "response"
	assert_eq(vault.execute_preview(id),ERR_BUSY)
	assert_eq(vault.execution,{})
	assert_eq(stale.execute_preview(id),ERR_BUSY)
	var fresh := _load()
	assert_eq(fresh.execution.contract,id)
	assert_eq(fresh.execute_preview(id),OK)
	assert_eq(slots.store.rev,rev+1)


func test_saved_report_survives_generator_change_and_detects_swapped_content() -> void:
	var vault := _load()
	assert_eq(vault.execute_preview(vault.active.id),OK)
	var saved := vault.execution.duplicate(true)
	var next := slots.store.snapshot()
	next.state.board.version = "prior"
	assert_eq(slots.store.commit(next.ledger.seq+1,{"upgrade":true},next,{}),OK)
	var restored := _load()
	assert_eq_deep(restored.execution,saved)
	var ledger: Dictionary = slots.store.data.ledger.duplicate(true)
	ledger.ops[str(ledger.seq-1)].result.report.run.spent = true
	var output := {}
	assert_eq(Vault.Signed.restore(ledger,slots.store.data.state.board.active,output),ERR_FILE_CORRUPT)
	assert_eq(output,{})


func test_only_technical_profile_and_unchanged_clock_may_execute() -> void:
	var vault := _load()
	var store := slots.store
	var original := store.path
	store.path = "user://real/v2/profiles/"+store.id
	assert_eq(vault.execute_preview(vault.active.id),ERR_UNAUTHORIZED)
	store.path = original
	var next := store.snapshot()
	next.state.minute += 1
	assert_eq(store.commit(next.ledger.seq+1,{"wait":true},next,{}),OK)
	vault = _load()
	assert_eq(vault.execute_preview(vault.active.id),ERR_UNAVAILABLE)
	assert_true(vault.execution.is_empty())


func test_resealed_report_must_match_contract_and_valid_steps() -> void:
	var vault := _load()
	assert_eq(vault.execute_preview(vault.active.id),OK)
	var saved: Dictionary = slots.store.data.state.board.active
	for edit in [
		func(r): r.contract = "foreign/99",
		func(r): r.signature = "foreign",
		func(r): r.method = "quiet",
		func(r): r.start -= 1,
		func(r): r.finish += 1,
		func(r): r.entry = [99,99],
		func(r): r.run.id = "wrong",
		func(r): r.run.code = "TIME_WINDOW",
		func(r): r.run.steps.clear(),
		func(r): r.run.steps[0] = ["ENTER",0,"1"],
		func(r): r.run.steps[1][2] += 1,
		func(r): r.run.spent = true,
		func(r): r.erase("run")]:
		var ledger: Dictionary = slots.store.data.ledger.duplicate(true)
		var receipt: Dictionary = ledger.ops[str(ledger.seq)].result
		edit.call(receipt.report)
		receipt.checksum = Slots.Store.Disk.hash_of([saved,receipt.report])
		var output := {}
		assert_eq(Vault.Signed.restore(ledger,saved,output),ERR_FILE_CORRUPT)
		assert_true(output.is_empty())
