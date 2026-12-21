extends RefCounted

const PLACES := ["alley","inn","shop","hall","market","masters","library","private"]
const POOL := {"pick":0,"copper":0,"steel":0,"fine":0,"potion":1,"herbs":1}
const HOURS := [300,480,1020,1260,120]
const SHIFTS := {
	"Miedzianek":[1260,120], "Stara Wanda":[1260,120], "Borys":[1020,120],
	"Wiktor":[1020,1260], "Gunnar":[300,1020], "Eliza":[480,1020],
	"Edmund":[480,1020], "Bernard":[480,1020], "Tymon":[300,1020],
	"Szczur":[1260,120], "Greta":[480,1020], "Joachim":[480,1020],
}
const CONTACTS := {
	"pick":"Gunnar","repair":"Gunnar","fine":"Miedzianek","sell":"Miedzianek",
	"copper":"Miedzianek","steel":"Miedzianek","meal":"Borys","room":"Borys",
	"potion":"Eliza","herbs":"Tymon","dye":"Edmund","bribe":"Bernard",
	"RUMOUR":"Stara Wanda","FILE":"Wiktor", "market_copper":"Greta","market_steel":"Joachim"
}
const MARKET := {"market_copper":"copper","market_steel":"steel"}
const PRICES := {"pick":12,"fine":32,"copper":8,"steel":14,"potion":15,"herbs":20,"dye":25}
const PERSONAL := ["bribe","fine","dye"]
const ACTIONS := {
	"alley":["fine","copper","steel","sell","RUMOUR","delivery"],
	"inn":["meal","room","FILE","board"],
	"shop":["pick","repair","potion","herbs","dye"],
	"hall":["bribe","history"], "masters":["skills"], "market":["market_copper","market_steel","calendar","echoes"]
}
