@tool
extends "res://core/offline/offer_run.gd"

const Board = preload("map_board.gd")


## Operacja jest dostępna tylko w wydzielonym katalogu podglądu autora.
static func technical(path: String) -> bool:
	var root := path.get_base_dir().get_base_dir().simplify_path()
	return root.get_base_dir() == "user://ll_levels/offer_preview"


static func request(id: String) -> Dictionary:
	return {"kind":"board/execute-preview","id":id}


## Dziennik operacji v2 jest dopisywany atomowo. Zmiana wersji generatora
## nie wymaga odtwarzania symulacji dla już zapisanego wyniku.
static func restore(ledger: Dictionary, saved: Dictionary, output: Dictionary, world := {}) -> Error:
	output.clear()
	var key := Disk.hash_of(request(saved.id))
	for op: Dictionary in ledger.ops.values():
		var result: Dictionary = op.result
		if op.hash != key and result.get("signed_visit") != saved.id:
			continue
		if world.is_empty():
			var decoded: Variant = Marshalls.base64_to_variant(saved.world,false)
			if not decoded is Dictionary:
				return ERR_FILE_CORRUPT
			world = decoded
		if not output.is_empty() or op.hash != key or result.get("signed_visit") != saved.id \
				or not result.get("report") is Dictionary or result.report.is_empty() \
				or result.get("checksum") != Disk.hash_of([saved,result.report]) \
				or not valid_report(saved,result.report,world):
			output.clear()
			return ERR_FILE_CORRUPT
		output.merge(result.report.duplicate(true))
	return OK
