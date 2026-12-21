extends RefCounted

## Opłata podstawowa, czas ważności w minutach, próg reputacji.
const ITEMS := {
	"history":[15,0,0], "loan":[100,2880,0],
	"rumour":[20,720,100], "job":[0,2880,100]
}
const PUBLIC := ["chronicle","history","MAP","recipes","loan","archive"]
const PRIVATE := ["rumour","job","brief"]
const CONTACTS := {"Helena":[480,1020],"Samuel":[480,1020],"Klara":[1020,120],"Hugo":[1020,120]}
const BONUS := 20
