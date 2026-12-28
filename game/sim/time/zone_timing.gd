@tool
extends RefCounted

## Reguły symulatora dostępne także dla odczytu jawnego przebiegu bez mapy.
const DOOR := {"key":30,"force":60}
const KEY_DUE := 1200
const ACTION := 1
const DISTRACT = preload("res://data/actions.gd").ROWS.A04[2]
const EFFECT := 60
