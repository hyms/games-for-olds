extends RefCounted
## Pure drag-selection state machine: direction lock, snap and board clipping.

const WordPathScript = preload("res://minigames/word_search/WordPath.gd")

var is_active: bool = false
var start: Vector2i = Vector2i.ZERO
var direction: Vector2i = Vector2i.ZERO
var end: Vector2i = Vector2i.ZERO

var is_direction_locked: bool:
	get:
		return direction != Vector2i.ZERO

var length: int:
	get:
		return WordPathScript.steps(start, end) + 1


func begin(cell: Vector2i) -> bool:
	if is_active:
		return false
	is_active = true
	start = cell
	end = cell
	direction = Vector2i.ZERO
	return true


func update(cell: Vector2i, rows: int, columns: int) -> bool:
	if not is_active:
		return false
	var delta: Vector2i = cell - start
	if delta != Vector2i.ZERO and not is_direction_locked:
		direction = snap_direction(delta)
	if not is_direction_locked:
		end = start
		return true
	var total_steps: int = _project(delta, direction)
	total_steps = clampi(total_steps, 0, max_steps(start, direction, rows, columns))
	end = start + direction * total_steps
	return true


func try_complete() -> Dictionary:
	var result: Dictionary = {
		"valid": is_active and is_direction_locked and end != start,
		"start": start,
		"end": end,
	}
	is_active = false
	direction = Vector2i.ZERO
	return result


func cancel() -> void:
	is_active = false
	direction = Vector2i.ZERO
	end = start


static func snap_direction(delta: Vector2i) -> Vector2i:
	if delta == Vector2i.ZERO:
		return Vector2i.ZERO
	var ax: int = absi(delta.x)
	var ay: int = absi(delta.y)
	var sign_x: int = signi(delta.x)
	var sign_y: int = signi(delta.y)
	if ax >= 2 * ay:
		return Vector2i(sign_x, 0)
	if ay >= 2 * ax:
		return Vector2i(0, sign_y)
	return Vector2i(sign_x, sign_y)


static func max_steps(start_cell: Vector2i, dir: Vector2i, rows: int, columns: int) -> int:
	if not WordPathScript.is_unit_direction(dir):
		return 0
	var steps_x: int = 2147483647
	if dir.x > 0:
		steps_x = columns - 1 - start_cell.x
	elif dir.x < 0:
		steps_x = start_cell.x
	var steps_y: int = 2147483647
	if dir.y > 0:
		steps_y = rows - 1 - start_cell.y
	elif dir.y < 0:
		steps_y = start_cell.y
	return maxi(0, mini(steps_x, steps_y))


static func _project(delta: Vector2i, dir: Vector2i) -> int:
	if dir == Vector2i.ZERO:
		return 0
	var steps_x: int = delta.x * dir.x
	var steps_y: int = delta.y * dir.y
	if dir.x != 0 and dir.y != 0:
		return maxi(steps_x, steps_y)
	return steps_x if dir.x != 0 else steps_y
