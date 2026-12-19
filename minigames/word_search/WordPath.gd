extends RefCounted
## Pure geometry for the word search board: directions, steps and straight paths.

const ALL_DIRECTIONS: Array[Vector2i] = [
	Vector2i(1, 0),
	Vector2i(1, 1),
	Vector2i(0, 1),
	Vector2i(-1, 1),
	Vector2i(-1, 0),
	Vector2i(-1, -1),
	Vector2i(0, -1),
	Vector2i(1, -1),
]

const ORTHOGONAL_FORWARD: Array[Vector2i] = [
	Vector2i(1, 0),
	Vector2i(0, 1),
]


static func is_unit_direction(direction: Vector2i) -> bool:
	return absi(direction.x) <= 1 and absi(direction.y) <= 1 and direction != Vector2i.ZERO


static func direction(start: Vector2i, end: Vector2i) -> Vector2i:
	var delta: Vector2i = end - start
	if delta == Vector2i.ZERO:
		return Vector2i.ZERO
	if delta.x == 0:
		return Vector2i(0, signi(delta.y))
	if delta.y == 0:
		return Vector2i(signi(delta.x), 0)
	if absi(delta.x) != absi(delta.y):
		return Vector2i.ZERO
	return Vector2i(signi(delta.x), signi(delta.y))


static func steps(start: Vector2i, end: Vector2i) -> int:
	var dir: Vector2i = direction(start, end)
	if dir == Vector2i.ZERO:
		return 0
	var delta: Vector2i = end - start
	if absi(delta.x) + absi(delta.y) > 0:
		return maxi(absi(delta.x), absi(delta.y))
	return 0


static func build_path(start: Vector2i, end: Vector2i) -> Array[Vector2i]:
	var path: Array[Vector2i] = []
	var dir: Vector2i = direction(start, end)
	if dir == Vector2i.ZERO:
		return path
	var total_steps: int = steps(start, end)
	for step: int in range(total_steps + 1):
		path.append(start + dir * step)
	return path


static func build_from(start: Vector2i, dir: Vector2i, length: int) -> Array[Vector2i]:
	var path: Array[Vector2i] = []
	for step: int in range(length):
		path.append(start + dir * step)
	return path
