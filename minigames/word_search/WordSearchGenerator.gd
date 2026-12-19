extends RefCounted
## Pure word search board generator: seeded, deterministic and scene-independent.

const UtilsScript = preload("res://core/Utils.gd")
const WordPathScript = preload("res://minigames/word_search/WordPath.gd")
const WordSearchThemeScript = preload("res://resources/themes/WordSearchTheme.gd")
const DifficultyConfigScript = preload("res://minigames/word_search/DifficultyConfig.gd")
const WordPlacementScript = preload("res://minigames/word_search/WordPlacement.gd")
const GenerationResultScript = preload("res://minigames/word_search/GenerationResult.gd")

const MAX_ATTEMPTS: int = 30
const PLACEMENT_PASSES: int = 2

var last_attempts: int = 0


func generate(config: DifficultyConfigScript, words: Array[String], seed_value: int = -1) -> GenerationResultScript:
	var size: int = clampi(config.grid_size, DifficultyConfigScript.MIN_GRID_SIZE, DifficultyConfigScript.MAX_GRID_SIZE)
	var pool: Array[String] = prepare_words(words, size)
	var target: int = mini(maxi(1, config.target_words), maxi(1, pool.size()))
	var minimum: int = mini(target, config.effective_minimum)
	var directions: Array[Vector2i] = _usable_directions(config.directions)
	var rng: RandomNumberGenerator = UtilsScript.create_rng(seed_value)

	var best: GenerationResultScript = null
	for attempt: int in range(1, MAX_ATTEMPTS + 1):
		last_attempts = attempt
		var shuffled: Array[String] = []
		shuffled.assign(pool)
		UtilsScript.shuffle_strings(shuffled, rng)
		if shuffled.size() > target:
			shuffled.resize(target)
		var current: GenerationResultScript = _build(size, shuffled, directions, minimum, attempt, rng)
		if best == null or current.placed_count > best.placed_count:
			best = current
		if best.placed_count >= target:
			break
	if best == null:
		var empty_words: Array[String] = []
		best = _build(size, empty_words, directions, minimum, 1, rng)
	return best


static func create_empty_grid(rows: int, columns: int) -> Array[String]:
	var grid: Array[String] = []
	var total: int = maxi(0, rows * columns)
	for index: int in range(total):
		grid.append("")
	return grid


static func prepare_words(words: Array[String], max_length: int) -> Array[String]:
	var prepared: Array[String] = []
	var seen: Dictionary = {}
	if words == null:
		return prepared
	for raw: String in words:
		var normalized: String = WordSearchThemeScript.normalize_word(raw)
		if normalized.length() < WordSearchThemeScript.MIN_BANK_WORD_LENGTH or normalized.length() > max_length:
			continue
		if not seen.has(normalized):
			seen[normalized] = true
			prepared.append(normalized)
	return prepared


static func try_place_word(
	word: String,
	start: Vector2i,
	direction: Vector2i,
	grid: Array[String],
	columns: int
) -> bool:
	if grid == null or columns <= 0 or grid.size() % columns != 0:
		return false
	if not WordPathScript.is_unit_direction(direction):
		return false
	var normalized: String = WordSearchThemeScript.normalize_word(word)
	if normalized.length() < WordSearchThemeScript.MIN_BANK_WORD_LENGTH:
		return false
	var rows: int = grid.size() / columns
	if not _fits(normalized, start, direction, grid, rows, columns):
		return false
	_write_word(normalized, start, direction, grid, columns)
	return true


static func _build(
	size: int,
	words: Array[String],
	directions: Array[Vector2i],
	minimum: int,
	attempt: int,
	rng: RandomNumberGenerator
) -> GenerationResultScript:
	var grid: Array[String] = create_empty_grid(size, size)
	var placements: Array[WordPlacementScript] = []
	var pending: Array[String] = []
	pending.assign(words)
	for _pass: int in range(PLACEMENT_PASSES):
		if pending.is_empty():
			break
		var still_pending: Array[String] = []
		for word: String in pending:
			var placement: WordPlacementScript = _try_find_placement(word, grid, size, directions, rng)
			if placement != null:
				placements.append(placement)
			else:
				still_pending.append(word)
		pending = still_pending
	_fill_empty_cells(grid, rng)
	return GenerationResultScript.new(grid, placements, words, minimum, attempt, size, size)


static func _try_find_placement(
	word: String,
	grid: Array[String],
	size: int,
	directions: Array[Vector2i],
	rng: RandomNumberGenerator
) -> WordPlacementScript:
	var overlapping: Array[Dictionary] = []
	var free: Array[Dictionary] = []
	for direction: Vector2i in directions:
		for y: int in range(size):
			for x: int in range(size):
				var start: Vector2i = Vector2i(x, y)
				if not _fits(word, start, direction, grid, size, size):
					continue
				var candidate: Dictionary = {"start": start, "direction": direction}
				if _overlap_count(word, start, direction, grid, size) > 0:
					overlapping.append(candidate)
				else:
					free.append(candidate)
	var candidates: Array[Dictionary] = []
	if not overlapping.is_empty():
		candidates.assign(overlapping)
	else:
		candidates.assign(free)
	if candidates.is_empty():
		return null
	var chosen: Dictionary = candidates[rng.randi_range(0, candidates.size() - 1)]
	var chosen_start: Vector2i = chosen["start"]
	var chosen_direction: Vector2i = chosen["direction"]
	var cells: Array[Vector2i] = WordPathScript.build_from(chosen_start, chosen_direction, word.length())
	_write_word(word, chosen_start, chosen_direction, grid, size)
	return WordPlacementScript.new(word, chosen_start, chosen_direction, cells)


static func _overlap_count(
	word: String,
	start: Vector2i,
	direction: Vector2i,
	grid: Array[String],
	size: int
) -> int:
	var overlaps: int = 0
	for index: int in range(word.length()):
		var coord: Vector2i = start + direction * index
		if grid[coord.y * size + coord.x] == word[index]:
			overlaps += 1
	return overlaps


static func _fits(
	word: String,
	start: Vector2i,
	direction: Vector2i,
	grid: Array[String],
	rows: int,
	columns: int
) -> bool:
	for index: int in range(word.length()):
		var coord: Vector2i = start + direction * index
		if coord.x < 0 or coord.y < 0 or coord.x >= columns or coord.y >= rows:
			return false
		var current: String = grid[coord.y * columns + coord.x]
		if not current.is_empty() and current != word[index]:
			return false
	return true


static func _write_word(
	word: String,
	start: Vector2i,
	direction: Vector2i,
	grid: Array[String],
	columns: int
) -> void:
	for index: int in range(word.length()):
		var coord: Vector2i = start + direction * index
		grid[coord.y * columns + coord.x] = word[index]


static func _fill_empty_cells(grid: Array[String], rng: RandomNumberGenerator) -> void:
	for index: int in range(grid.size()):
		if grid[index].is_empty():
			grid[index] = String.chr(65 + rng.randi_range(0, 25))


static func _usable_directions(configured: Array[Vector2i]) -> Array[Vector2i]:
	var directions: Array[Vector2i] = []
	if configured != null:
		for direction: Vector2i in configured:
			if WordPathScript.is_unit_direction(direction) and not directions.has(direction):
				directions.append(direction)
	if directions.is_empty():
		push_warning("[WordSearchGenerator] configuración sin direcciones válidas: se usan las 2 de avance")
		for direction: Vector2i in WordPathScript.ORTHOGONAL_FORWARD:
			directions.append(direction)
	return directions
