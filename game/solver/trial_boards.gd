extends SceneTree

## Generowanie przed eksportem APK. Do paczki trafiają wyłącznie jawne pola.
const Board = preload("map_board.gd")
const PanelData = preload("res://debug_board/panel.gd")
const Reports = preload("trial_reports.gd")
const Scout = preload("trial_scout.gd")
const PATH := "res://debug_board/offers.json"
## Ziarno, poziom, ranga, rozgłos, porażki, przyjęte umowy.
const PROFILES := [[41,2,0,0,0,0],[52,10,1,0,3,3],[53,12,3,0,0,3],[52,30,5,75,0,3]]


func _initialize() -> void:
	var packs := []
	var families := {}
	for row: Array in PROFILES:
		var s := {"minute":960,"fatigue":0,"profile":{"level":row[1],"gold":250,"heat":row[3],
			"reputation":Board.Profiles.Player.GUILD[row[2]]},"hero":{"guild":row[2],"kit":{}},
			"billing":{"losses":row[4],"accepted_random":row[5]}}
		var board := Board.select({"profile_seed":row[0],"generation":0,"office_ii":false,"deadline_min":3840},s)
		if board.code != "BOARD_READY":
			push_error("Trial board L%d: %s" % [row[1],board.code])
			quit(1)
			return
		var cards := []
		for item: Dictionary in board.cards:
			var price: Dictionary = item.price
			var player: Dictionary = item.selection.candidate.comparison.player
			var world: Dictionary = item.selection.candidate.world
			if world.map.family != item.family or world.map.k != item.k:
				push_error("Trial layout mismatch: "+item.family)
				quit(1)
				return
			var source_id := JSON.stringify([item.selection.quest_seed,world.map.signature]).sha256_text()
			var recon := Scout.project(world,s.minute,s.minute+player.scout_min)
			if recon.is_empty():
				push_error("Missing scout data: "+item.family)
				quit(1)
				return
			families[item.family] = true
			var reports := Reports.generate(world,player,recon,3840,source_id)
			cards.append({"reports":reports,"source_id":source_id,"recon":recon,"family":item.family,"k":item.k,"role":item.role,"risk":price.skulls,
				"reward":price.reward,"protected":price.protected,"fine":price.caught.fine,
				"low":price.low,"cap_bonus":price.cap_bonus,"storm":price.modifier == "storm",
				"caught_loss":price.caught.loss,"abandon_loss":price.abandoned.loss,
				"loss":price.limited.loss,"heat":price.limited.heat,"abandon":price.limited.abandon,
				"hours":price.minutes/60,"scout":player.scout_min/60,"cost":player.cost})
			if not PanelData.Report.valid(cards.back()):
				push_error("Incomplete trial reports: "+item.family)
				quit(1)
				return
		var sample := {"level":row[1],"heat":row[3],"cards":cards}
		sample.checksum = PanelData.checksum(packs.size(),JSON.parse_string(JSON.stringify(sample)))
		packs.append(sample)
	if families.size() != Board.Maps.FAMILIES.size():
		push_error("Missing trial board families")
		quit(1)
		return
	var output := JSON.stringify(packs,"\t",true)+"\n"
	if "--write" in OS.get_cmdline_user_args():
		var file := FileAccess.open(PATH,FileAccess.WRITE)
		if file == null:
			quit(1)
			return
		file.store_string(output)
		file.close()
	if not FileAccess.file_exists(PATH) or FileAccess.get_file_as_string(PATH) != output:
		push_error("Stale trial boards. Run solver/trial_boards.gd with -- --write")
		quit(1)
		return
	print("LL041 trial boards verified: %d packs, %d families" % [packs.size(),families.size()])
	quit()
