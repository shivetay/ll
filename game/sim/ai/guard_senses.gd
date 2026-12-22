extends RefCounted

const THRESHOLD := 250
const LOSS := 50


static func floor_at(rows: Array, cell: Vector2i) -> bool:
	return cell.y >= 0 and cell.y < rows.size() and cell.x >= 0 \
		and cell.x < rows[cell.y].length() and rows[cell.y][cell.x] == "."


## Przejście między środkami kafli w arytmetyce całkowitej.
## Dwie stykające się narożnikami ściany nie zostawiają prześwitu.
static func _walls(rows: Array, start: Vector2i, target: Vector2i) -> int:
	var span := (target - start).abs()
	var direction := (target - start).sign()
	var cell := start
	var crossed := Vector2i.ZERO
	var walls := 0
	while cell != target:
		var x := (2 * crossed.x + 1) * span.y
		var y := (2 * crossed.y + 1) * span.x
		if x == y and not floor_at(rows, cell + Vector2i(direction.x, 0)) \
				and not floor_at(rows, cell + Vector2i(0, direction.y)):
			walls += 1
		if x <= y:
			cell.x += direction.x
			crossed.x += 1
		if y <= x:
			cell.y += direction.y
			crossed.y += 1
		if not floor_at(rows, cell):
			walls += 1
	return walls


static func sight(rows: Array, start: Vector2i, facing: Vector2i, target: Vector2i, storm := false) -> String:
	if not floor_at(rows, start) or not floor_at(rows, target) or facing == Vector2i.ZERO:
		return ""
	var delta := target - start
	var distance := delta.length_squared()
	if distance == 0:
		return "main"
	var dot := delta.x * facing.x + delta.y * facing.y
	## W burzy zostaje 3/5 zasięgu. Porównujemy kwadraty bez zaokrąglania pól.
	var scaled := distance * (25 if storm else 9)
	if scaled > 64 * 9 or dot <= 0:
		return ""
	var norm := distance * facing.length_squared()
	var main := 2 * dot * dot >= norm
	## cos²(80°) w tysięcznych.
	if not main and (scaled > 9 * 9 or 1000 * dot * dot < 30 * norm):
		return ""
	if _walls(rows, start, target) > 0:
		return ""
	return "main" if main else "peripheral"


static func hears(rows: Array, start: Vector2i, target: Vector2i, volume: int, background := 0, storm := false) -> bool:
	if not floor_at(rows, start) or not floor_at(rows, target) or volume > 1000 or volume <= THRESHOLD:
		return false
	var delta := (target - start).abs()
	## Tło bazowe to próg słuchu oraz dodatkowy szum miejsca.
	var extra := (THRESHOLD + background) / 2 if storm else 0
	var available := volume - clampi(background + extra, 0, 1000)
	var direct := available - LOSS * (delta.x + delta.y)
	if direct <= THRESHOLD:
		return false
	if direct >> mini(2, _walls(rows, start, target)) > THRESHOLD:
		return true
	## Dla głośnych zdarzeń sprawdź też drogę otwartym korytarzem.
	if volume <= 500:
		return false
	var queue: Array[Vector2i] = [start]
	var budget := {start: available}
	var cursor := 0
	while cursor < queue.size():
		var cell := queue[cursor]
		cursor += 1
		var remaining: int = budget[cell] - LOSS
		if remaining <= THRESHOLD:
			continue
		for step: Vector2i in [Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN]:
			var next := cell + step
			if next == target:
				return true
			if floor_at(rows, next) and not budget.has(next):
				budget[next] = remaining
				queue.append(next)
	return false
