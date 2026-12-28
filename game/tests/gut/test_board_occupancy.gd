extends GutTest

const Vault = preload("res://solver/board_vault.gd")
const Fake = preload("countdown_clock.gd")
var old: String
var vault: Vault


func before_each() -> void:
	old = SaveService.directory
	SaveService.directory = "user://occupied_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	assert_eq(ProfileService.initialize(),OK)
	var store := ProfileService.slots.store
	assert_eq(ProfileService.change(["create","Runa",2,0],store.token()),OK)
	var next := store.snapshot()
	next.state.trained = true
	next.state.profile.heat = 75
	assert_eq(store.commit(2,{"trained":true},next,{}),OK)
	assert_eq(ProfileService.open_recon(),OK)
	vault = Vault.new(store)
	assert_eq(vault.begin({"profile_seed":41,"generation":0,"office_ii":false,"deadline_min":3840}),OK)
	assert_eq(vault.finish(),OK)


func after_each() -> void:
	SaveService.directory = old


func test_random_contract_blocks_real_m1_and_k4_after_restart() -> void:
	assert_eq(vault.accept(0),OK)
	assert_eq(ProfileService.initialize(),OK)
	assert_eq(ProfileService.open_recon(),OK)
	assert_true(ProfileService.main_occupied())
	var store := ProfileService.slots.store
	assert_ne(ProfileService.change(["contract","accept","K4.1"],store.token()),OK)
	var plan: Dictionary = ProfileService.recon.journey.scenario.plan
	assert_eq(ProfileService.visit(plan,false,true),ERR_ALREADY_IN_USE)


func test_countdown_and_open_m1_followup_block_acceptance() -> void:
	var run := ProfileService.recon
	assert_eq(run.apply(run.variant()),OK)
	var plan: Dictionary = run.journey.scenario.plan.duplicate(true)
	plan.selected = 0
	assert_eq(ProfileService.visit(plan,false,true),OK)
	assert_eq(vault.accept(0),ERR_ALREADY_IN_USE)
	assert_eq(Fake.complete(run.journey),OK)
	assert_eq(run.journey.report().contract,"ACTIVE")
	assert_eq(vault.accept(0),ERR_ALREADY_IN_USE)
	assert_eq(run.revise(run.journey.report().visit_id,0),OK)
	assert_eq(vault.accept(0),ERR_ALREADY_IN_USE)


func test_lost_recon_index_with_existing_profiles_blocks_signing() -> void:
	var run := ProfileService.recon
	assert_eq(run.apply(run.variant()),OK)
	var plan: Dictionary = run.journey.scenario.plan.duplicate(true)
	plan.selected = 0
	assert_eq(ProfileService.visit(plan,false,true),OK)
	var path := SaveService.directory.path_join("recon/v2/index.json")
	for file: String in [path,path+".bak"]:
		if FileAccess.file_exists(file):
			assert_eq(DirAccess.rename_absolute(file,file+".lost"),OK)
	assert_eq(vault.accept(0),ERR_ALREADY_IN_USE)
	assert_false(vault.store.data.state.board.has("active"))
