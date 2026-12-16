extends RefCounted

## Kolumny klatek na arkuszu. Kolejność kierunków S, W, N, E.
const CLIPS := ["idle", "walk", "sneak", "reach", "turn", "crouch", "inspect",
	"read", "pack", "talk", "exit", "interrupt"]
const COUNT := [8, 8, 8, 8, 4, 6, 8, 6, 8, 6, 6, 3]
const FPS := [4, 8, 6, 8, 8, 6, 8, 6, 8, 6, 8, 6]
const CELL := Vector2i(64, 96)
const COLUMNS := 20
const FEET := Vector2(32, 94)


static func frame(clip: int, direction: int, phase: int) -> int:
	var first := 0
	for i in clip:
		first += COUNT[i] * 4
	return first + direction * COUNT[clip] + clampi(phase, 0, COUNT[clip] - 1)


static func phase_at(clip: int, seconds: float, duration := 0.0) -> int:
	var count: int = COUNT[clip]
	var phase := floori(maxf(0, seconds) * FPS[clip])
	if clip <= 2:
		return phase % count
	if duration <= 0.0:
		return mini(phase, count - 1)
	if duration < float(count) / FPS[clip]:
		return clampi(roundi(seconds / duration * (count - 1)), 0, count - 1)
	if clip in [3, 6, 7, 8, 9]:
		var remaining := ceili((duration - seconds) * FPS[clip])
		var half := count / 2
		if remaining < half:
			return count - maxi(remaining, 1)
		if phase >= half - 1:
			return half - 1 + (phase - half + 1) % 2
	return mini(phase, count - 1)
