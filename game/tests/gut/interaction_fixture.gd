extends RefCounted

const Keys = preload("key_fixture.gd")


static func visit(seed := Keys.SEED) -> Keys.Visit:
	var s := Keys.world()
	s.merge({
		"sites":{
			"tray":{"kind":"I38","known":true,"cell":[0,0],"recipient":"guild"},
			"stand":{"kind":"I37","known":true,"cell":[0,0],"original":"owl"},
			"crate":{"kind":"movable","known":true,"cell":[1,0],"to":[1,1]}
		},
		"stages":{
			"tray":{"id":"job/plant","kind":"plant","item":"letter","recipient":"guild"},
			"stand":{"id":"job/swap","kind":"swap","item":"copy","original":"owl"}
		},
		"proofs":{},"rows":["...","#.#"],"points":{"west":[0,0],"east":[2,0]},
		"arguments":{"seal":2},"trust":{"leon":1},"decisions":{},
		"packed":["silk"],"location":"hall","minute":600,"bans":{},
		"outfits":{"silk":{"role":"noble"}}
	})
	s.items.merge({"letter":{"owner":"bag","mass":1},"copy":{"owner":"bag","mass":2,"replica_of":"owl"},
		"owl":{"owner":"stand","mass":3}})
	s.bag.merge({"free":1,"mass":4},true)
	s.holders.leon.cell = [0,0]
	s.holders.leon.dialogue = {"id":"ball","version":1,"goal":"job/pass","excuse":true,
		"argument":"seal","until":300,"alternative":"side"}
	return Keys.Visit.new(s,{"strength":3,"cunning":3,"charisma":3},seed)
