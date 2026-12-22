extends RefCounted

const Keys = preload("key_fixture.gd")
const Dog = preload("res://sim/ai/scent_dog.gd")


static func visit() -> Keys.Visit:
	var world := Keys.world()
	world.merge({
		"location":"hall","minute":600,"no_trace":true,
		"outfits":{"coat":{"role":"servant","local_at":"hall"},"silk":{"role":"noble","bonus":50}},
		"packed":["silk","coat"],"bans":{},
		"supplies":{"dragon":2,"tonic":1,"bear":1,"bait":2},
		"dogs":{"rex":{"known":true,"available":true,"bait":true}}
	})
	world.bag.merge({"mass":6,"free":0,"wax":0},true)
	world.holders.leon.notices = 300
	return Keys.Visit.new(world,{"dexterity":1,"cunning":6,"alchemy":1},Keys.SEED)
