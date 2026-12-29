@tool
extends RefCounted

## Typ przedmiotu klienta jest niezależny od wyposażenia pomieszczenia.
const KINDS := {
	"tavern":"silver_cup","merchant":"brooch","workshop":"die","market":"cup",
	"inn":"trunk","warehouse":"crate","guild":"reliquary","manor":"miniature",
	"townhall":"seal","exchange":"purse","palace":"diadem","castle":"regalia"
}
