extends SceneTree

const Importer = preload("res://sim/input/scenario_import.gd")
const Heist = preload("res://sim/visit/heist.gd")
const Recon = preload("res://sim/recon/recon.gd")
const Reader = Importer.Reader


## Każdy wariant działa w osobnym procesie. Błędy skryptu nie mogą dać zielonego CI.
func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var reverse := args[1] == "reverse"
	var cases: Array = Reader.new().read(FileAccess.get_file_as_string("res://tests/golden/plans.json"))
	var runs := {}
	for item: Dictionary in cases:
		await process_frame
		runs[item.id] = _visit(item, reverse)
	var out := FileAccess.open(args[0], FileAccess.WRITE)
	out.store_string(JSON.stringify({"arch": Engine.get_architecture_name(), "runs": runs, "time": _time_cases()}))
	out.close()
	quit()


## Zmieniamy wyłącznie kolejność NPC przekazaną do wykonania po ustaleniu wejścia.
func _visit(item: Dictionary, reverse: bool) -> Dictionary:
	var importer := Importer.new()
	var file := "m0" if item.map == "m0" else "m1"
	if not importer.import_file("res://data/castles/%s.json" % file).is_empty():
		push_error(item.id)
		return {}
	var data := importer.snapshot()
	data.seed = item.seed
	var notes := []
	if file == "m1":
		data.location.patrol_version = 1
		if item.map == "yard":
			data.location.courtyard = 1
		if item.get("scout", false):
			var book := Recon.initial(data.world.minute, data.contract.deadline_min)
			var config: Dictionary = Reader.new().read(FileAccess.get_file_as_string(
				"res://data/castles/observations.json"))
			Recon.scout(data, book, config, Recon.itinerary(["south"], 0, 60))
			notes = book.notes
	data.plan.start_min += item.get("delay", 0)
	data.plan.entry = item.entry
	data.plan.steps = item.steps
	if item.has("backup"):
		data.plan.backup = item.backup
	if file == "m1":
		data.plan.bag = Heist.Bag.suggest(data.plan, data.profile.gold, Heist.Castle.project(data))
	var signature := JSON.stringify([data, notes, item]).sha256_text()
	if reverse:
		data.location.guards.reverse()
	var state := Heist.execute(data, item.get("violation", -1), notes)
	var trace: String = state.get("trace", "")
	if item.id == "m0-success":
		trace = trace.replace('[30,2,[[0,"player",0,{"completed":"move"}', '[30,2,[[0,"player",0,{"completed":"LL030_PROBE"}')
	state.erase("trace")
	return {"input": signature, "seed": data.seed, "sim": data.sim, "content": data.content,
		"schema": data.schema, "trace": trace, "state": state}


## Granice stanów F, zaokrąglenie, koniec działania mikstury i zdarzenia przez północ.
func _time_cases() -> Dictionary:
	var cases := {}
	for f: int in [0, 24, 25, 49, 50, 74, 75, 89, 90, 100]:
		var solo := Heist.Solo.new(1139, f)
		cases[str(f)] = [solo.physical(11, false, 9, 10), solo.physical(11, false, 10, 10),
			solo.physical(11, true)]
	var world := Heist.Solo.World
	cases["midnight"] = [world.at(1139), world.at(1140),
		world.timeline(1139, 1440, {"a": 1140, "b": 1440}, ["a"])]
	return cases
