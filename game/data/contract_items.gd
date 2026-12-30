@tool
extends RefCounted

## Typ przedmiotu klienta jest niezależny od wyposażenia pomieszczenia.
const KINDS := {
	"tavern":"silver_cup","merchant":"brooch","workshop":"die","market":"cup",
	"inn":"trunk","warehouse":"crate","guild":"reliquary","manor":"miniature",
	"townhall":"seal","exchange":"purse","palace":"diadem","castle":"regalia"
}


## Odbiorcy pamiątek w pierwszej puli zleceń. Imię identyfikuje klienta.
const OWNERS := {
	"tavern":"Marta","merchant":"Odon","workshop":"Berta","market":"Ida",
	"inn":"Konrad","warehouse":"Bruno","guild":"Klara","manor":"Aldona",
	"townhall":"Hubert","exchange":"Matylda","palace":"Eliza","castle":"Wit"
}
