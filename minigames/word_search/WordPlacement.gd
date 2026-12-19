extends RefCounted
## One word placed on the board: text, start cell, direction and full path.

var word: String = ""
var start: Vector2i = Vector2i.ZERO
var direction: Vector2i = Vector2i.ZERO
var cells: Array[Vector2i] = []

var end: Vector2i:
	get:
		if cells.is_empty():
			return start
		return cells[cells.size() - 1]


func _init(
	p_word: String = "",
	p_start: Vector2i = Vector2i.ZERO,
	p_direction: Vector2i = Vector2i.ZERO,
	p_cells: Array[Vector2i] = []
) -> void:
	word = p_word
	start = p_start
	direction = p_direction
	cells.assign(p_cells)
