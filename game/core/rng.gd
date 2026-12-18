@tool
extends RefCounted

## PCG32 XSH-RR. Każde zdarzenie otrzymuje osobną instancję.
const MASK32: int = 0xffffffff
var _state: int = 0
var _increment: int


func _init(initial_seed: int, stream_id: int) -> void:
	_increment = (stream_id << 1) | 1
	next_u32()
	_state += initial_seed
	next_u32()


func next_u32() -> int:
	var previous: int = _state
	_state = previous * 6364136223846793005 + _increment
	# GDScript przesuwa int ze znakiem. Maska usuwa bity rozszerzenia znaku.
	var shifted: int = (previous >> 18) & 0x3fffffffffff
	var value: int = ((shifted ^ previous) >> 27) & MASK32
	var rotation: int = (previous >> 59) & 31
	return ((value >> rotation) | (value << ((-rotation) & 31))) & MASK32
