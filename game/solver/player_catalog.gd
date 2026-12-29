extends SceneTree

const Candidate = preload("map_candidate.gd")
const Profiles = Candidate.Profiles
const PATH := "res://data/player_offers.gd"


## Dwa układy na kombinację. W obu wymagamy pełnego progu mapy
## i planu bez zakupów przy zerowym saldzie oraz maksymalnym zmęczeniu.
func _row(family: String, k: int, index: int) -> Array:
	var state := {"profile":{"level":k,"gold":0,"reputation":3000},"minute":960,
		"fatigue":100,"hero":{"guild":5,"kit":{}}}
	var selected := Candidate.select({"profile_seed":family.sha256_text().left(6).hex_to_int()*64+k*2+index,"generation":0,"slot":0,
		"family":family,"k":k,"deadline_min":3840,"allow_scout":true},state)
	if selected.code != "SELECTED":
		printerr("No verified layout: ",family," K",k,"/",index," ",selected.code)
		return []
	var w: Dictionary = selected.candidate.world
	var method := "quiet" if family == "market" else "key"
	var plans: Array = selected.candidate.comparison.player.plans
	if not _eligible(plans,k,method):
		return []
	var force := false
	if family != "market":
		var gate: Dictionary = w.facts[0]
		var visit := w.duplicate()
		visit.facts = Profiles.World.sources(w.map,w.day)
		var checked := Profiles.Access.run(visit,{"scout":true,"deadline_min":3840,
			"uses":1,"fatigue":100},gate,"catalog")
		force = _eligible(checked.plans,k,"force")
	return [selected.quest_seed,w.map.attempt,w.map.signature,method,force,selected.variant]


func _eligible(plans: Array, k: int, method: String) -> bool:
	for plan: Dictionary in plans:
		if plan.method == method and Profiles.Access.Trials.summary([plan],k,true).threshold.met:
			return true
	return false


func _initialize() -> void:
	var rows := {}
	var count := 0
	for family: String in Candidate.Maps.FAMILIES:
		var spec: Dictionary = Candidate.Maps.FAMILIES[family]
		for k in range(spec.get("min",1),spec.limit+1):
			if not rows.has(k):
				rows[k] = {}
			rows[k][family] = []
			for index in 2:
				var row := _row(family,k,index)
				if row.is_empty():
					quit(1)
					return
				rows[k][family].append(row)
				count += 1
		print("LL041 ",family," ",count)
	var output := "extends RefCounted\n\n## Generuje solver/player_catalog.gd -- --write\n"
	output += 'const VERSION := "player-1/'+Candidate.Maps.VERSION+'/'+Profiles.Access.Trials.VERSION+'"\n'
	output += 'const CHECKSUM := "'+JSON.stringify(rows).sha256_text()+'"\nconst ROWS := {\n'
	for k in range(1,31):
		output += "\t%d: {\n" % k
		for family: String in rows[k]:
			output += '\t\t"'+family+'": '+JSON.stringify(rows[k][family])+',\n'
		output += "\t},\n"
	output += "}\n"
	if "--write" in OS.get_cmdline_user_args():
		var file := FileAccess.open(PATH,FileAccess.WRITE)
		file.store_string(output)
		file.close()
	if not FileAccess.file_exists(PATH) or FileAccess.get_file_as_string(PATH) != output:
		printerr("Stale player catalog")
		quit(1)
		return
	quit()
