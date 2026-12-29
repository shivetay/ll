@tool
extends RefCounted

# Minimalna ranga oraz procenty złota, XP i reputacji.
const RATES := {
	"theft":[0,100,100,100],
	"pickpocket":[1,80,90,90],
	"valuables":[0,80,100,100],
	"recovery":[0,100,110,120],
	"documents":[2,110,110,120],
	"swap":[2,120,120,120],
	"plant":[2,90,100,100],
	"recon":[0,70,90,80],
	"information":[1,90,110,110],
	"event":[1,110,120,120],
	"treasure":[2,100,130,120],
	"transport":[2,120,110,100],
	"diplomacy":[2,110,130,140],
	"grand_heist":[4,160,150,150]
}
const GOLD := {"normal":100,"urgent":115,"rush":120,"storm":90}


static func risk(k: int) -> int:
	var skulls := 1
	for threshold in [6,11,16,23]:
		if k >= threshold:
			skulls += 1
	return skulls
