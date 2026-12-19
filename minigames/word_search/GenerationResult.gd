extends RefCounted
## Result of generating a board: filled flat grid, placements and metadata.

const WordPathScript = preload("res://minigames/word_search/WordPath.gd")
const WordPlacementScript = preload("res://minigames/word_search/WordPlacement.gd")

var grid: Array[String] = []
var placements: Array[WordPlacementScript] = []
var requested_words: Array[String] = []
var minimum_required: int = 0
var attempts: int = 0
var rows: int = 0
var columns: int = 0

var placed_count: int:
	get:
		return placements.size()

var meets_minimum: bool:
	get:
		return placed_count >= minimum_required

var unplaced_words: Array[String]:
	get:
		var placed: Dictionary = {}
		for placement: WordPlacementScript in placements:
			placed[placement.word] = true
		var result: Array[String] = []
		for word: String in requested_words:
			if not placed.has(word):
				result.append(word)
		return result


func _init(
	p_grid: Array[String] = [],
	p_placements: Array[WordPlacementScript] = [],
	p_requested_words: Array[String] = [],
	p_minimum_required: int = 0,
	p_attempts: int = 0,
	p_rows: int = 0,
	p_columns: int = 0
) -> void:
	grid.assign(p_grid)
	placements.assign(p_placements)
	requested_words.assign(p_requested_words)
	minimum_required = p_minimum_required
	attempts = p_attempts
	rows = p_rows
	columns = p_columns


func get_letter(coord: Vector2i) -> String:
	if coord.x < 0 or coord.y < 0 or coord.x >= columns or coord.y >= rows:
		return " "
	return grid[coord.y * columns + coord.x]


func read_path(start: Vector2i, end: Vector2i) -> String:
	if start.x < 0 or start.y < 0 or start.x >= columns or start.y >= rows:
		return ""
	if end.x < 0 or end.y < 0 or end.x >= columns or end.y >= rows:
		return ""
	var path: Array[Vector2i] = WordPathScript.build_path(start, end)
	if path.size() < 2:
		return ""
	var letters: String = ""
	for coord: Vector2i in path:
		letters += get_letter(coord)
	return letters
