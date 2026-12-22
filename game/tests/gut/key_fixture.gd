extends RefCounted

const Visit = preload("res://sim/visit/key_visit.gd")
const SEED := "0123456789abcdef"


static func world() -> Dictionary:
	return {
		"holders":{
			"leon":{"kind":"npc","cell":[1,0],"known":true,"alertness":0},
			"hook":{"kind":"hook","cell":[0,0],"known":true},
		},
		"items":{
			"purse":{"owner":"leon","mass":2},
			"iron":{"owner":"hook","mass":1,"lock":"vault","version":1,"printable":true},
		},
		"locks":{"vault":1}, "patterns":{}, "vigilance":0,
		"bag":{"mass":1,"free":3,"wax":1,"capacity":10},
	}


static func visit(seed := SEED) -> Visit:
	return Visit.new(world(),{"dexterity":1},seed)
