extends Resource
## Data for one word search difficulty level. Loaded from resources/difficulties/*.tres.

const WordPathScript = preload("res://minigames/word_search/WordPath.gd")

const MIN_GRID_SIZE: int = 5
const MAX_GRID_SIZE: int = 15
const MINIMUM_RATIO: float = 0.8

@export var id: String = ""
@export var display_name: String = ""
@export_range(5, 15) var grid_size: int = 8
@export_range(3, 30) var target_words: int = 5
@export_range(1, 30) var minimum_words: int = 4
@export var directions: Array[Vector2i] = [Vector2i(1, 0), Vector2i(0, 1)]
@export_range(1, 10) var category_count: int = 1
@export_range(60, 3600) var par_seconds: int = 240
@export var previous_level_id: String = ""

var effective_minimum: int:
	get:
		return minimum_for(target_words, minimum_words)

var board_label: String:
	get:
		return "%d × %d" % [grid_size, grid_size]

var summary_label: String:
	get:
		return "%s · %s · %d palabras" % [display_name, board_label, target_words]

var menu_label: String:
	get:
		return "%s\n%s · %d palabras" % [display_name, board_label, target_words]


func allows_direction(direction: Vector2i) -> bool:
	return directions.has(direction)


static func eighty_percent(target_count: int) -> int:
	return ceili(float(maxi(1, target_count)) * MINIMUM_RATIO)


static func minimum_for(target_count: int, declared_minimum: int) -> int:
	return clampi(declared_minimum, eighty_percent(target_count), maxi(1, target_count))


func validate() -> Array[String]:
	var errors: Array[String] = []
	if id.strip_edges().is_empty():
		errors.append("falta id")
	if display_name.strip_edges().is_empty():
		errors.append("falta display_name")
	if grid_size < MIN_GRID_SIZE or grid_size > MAX_GRID_SIZE:
		errors.append("tablero %d fuera de %d–%d" % [grid_size, MIN_GRID_SIZE, MAX_GRID_SIZE])
	if target_words < 1 or target_words > grid_size * grid_size:
		errors.append("objetivo %d imposible en %d×%d" % [target_words, grid_size, grid_size])
	var minimum_required: int = eighty_percent(target_words)
	if minimum_words < minimum_required or minimum_words > target_words:
		errors.append("mínimo %d fuera de %d–%d (80 %%)" % [minimum_words, minimum_required, target_words])
	if directions.is_empty():
		errors.append("sin direcciones")
	for direction: Vector2i in directions:
		if not WordPathScript.is_unit_direction(direction):
			errors.append("dirección no unitaria: %s" % str(direction))
	if category_count < 1 or category_count > 10:
		errors.append("category_count %d fuera de 1–10" % category_count)
	if par_seconds <= 0:
		errors.append("par_seconds debe ser positivo")
	return errors
