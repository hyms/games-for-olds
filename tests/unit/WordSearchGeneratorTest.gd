extends RefCounted
## UT-WS-01..05 and Reference parity vectors for WordSearchGenerator.

const GeneratorScript = preload("res://minigames/word_search/WordSearchGenerator.gd")
const GenerationResultScript = preload("res://minigames/word_search/GenerationResult.gd")
const WordPlacementScript = preload("res://minigames/word_search/WordPlacement.gd")
const DifficultyCatalogScript = preload("res://minigames/word_search/DifficultyCatalog.gd")
const DifficultyConfigScript = preload("res://minigames/word_search/DifficultyConfig.gd")
const WordPathScript = preload("res://minigames/word_search/WordPath.gd")
const WordBankScript = preload("res://resources/themes/WordBank.gd")
const ThemeScript = preload("res://resources/themes/WordSearchTheme.gd")
const AssertScript = preload("res://tests/unit/TestAssert.gd")

const SHORT_WORDS: Array[String] = [
	"PERRO", "GATO", "MESA", "SILLA", "LIMA", "VACA", "PATO", "CASA",
	"SOL", "LUNA", "RIO", "MAR", "FLOR", "TREN", "BARCO", "AVION",
	"LIBRO", "CARTA", "PUERTA", "VENTANA",
]

var _generator: GeneratorScript = GeneratorScript.new()


func run(t: AssertScript) -> void:
	_test_dimensions(t)
	_test_easy_directions(t)
	_test_hard_directions(t)
	_test_prepare_words(t)
	_test_tolerance(t)
	_test_controlled_failure(t)
	_test_overlap(t)
	_test_15x15_performance(t)
	_test_metadata_and_reproducibility(t)
	_test_empty_and_unplaceable(t)
	_test_default_directions(t)
	_test_try_place_validation(t)


func _test_dimensions(t: AssertScript) -> void:
	t.begin_test("UT-WS-01 generator dimensions")
	for config: DifficultyConfigScript in DifficultyCatalogScript.load_all():
		var result: GenerationResultScript = _generator.generate(config, SHORT_WORDS, 11)
		t.check_equal(result.rows, config.grid_size, "%s rows" % config.id)
		t.check_equal(result.columns, config.grid_size, "%s columns" % config.id)


func _test_easy_directions(t: AssertScript) -> void:
	t.begin_test("UT-WS-02 easy directions")
	var easy: DifficultyConfigScript = DifficultyCatalogScript.load_by_id("facil")
	var result: GenerationResultScript = _generator.generate(easy, SHORT_WORDS, 7)
	t.check_true(result.placed_count >= easy.minimum_words, "easy meets minimum")
	for placement: WordPlacementScript in result.placements:
		var allowed: bool = placement.direction == Vector2i(1, 0) or placement.direction == Vector2i(0, 1)
		t.check_true(allowed, "%s uses allowed direction %s" % [placement.word, str(placement.direction)])
		t.check_equal(_read_placement(result, placement), placement.word, "%s readable in grid" % placement.word)


func _test_hard_directions(t: AssertScript) -> void:
	t.begin_test("UT-WS-03 hard/master directions")
	for id: String in ["medio", "dificil", "maestro"]:
		var config: DifficultyConfigScript = DifficultyCatalogScript.load_by_id(id)
		t.check_true(config.allows_direction(Vector2i(1, 1)), "%s allows diagonal" % id)
		var result: GenerationResultScript = _generator.generate(config, SHORT_WORDS, 5)
		for placement: WordPlacementScript in result.placements:
			t.check_true(config.allows_direction(placement.direction), "%s allows %s for %s" % [id, str(placement.direction), placement.word])
	var hard: DifficultyConfigScript = DifficultyCatalogScript.load_by_id("dificil")
	for dir: Vector2i in [Vector2i(-1, 0), Vector2i(0, -1), Vector2i(-1, -1)]:
		t.check_true(hard.allows_direction(dir), "difficult allows %s" % str(dir))
	var master: GenerationResultScript = _generator.generate(DifficultyCatalogScript.load_by_id("maestro"), SHORT_WORDS, 5)
	var uses_reverse: bool = false
	for placement: WordPlacementScript in master.placements:
		if placement.direction.x < 0 or placement.direction.y < 0:
			uses_reverse = true
			break
	t.check_true(uses_reverse, "maestro places a reverse word with seed 5")


func _test_prepare_words(t: AssertScript) -> void:
	t.begin_test("UT-WS-04 word normalization and filtering")
	var raw: Array[String] = ["ESPAÑA", "ZANAHORIA", "ÁRBOL", "niño", "CASA", "CASA", "A", "EXTRAORDINARIAMENTE"]
	var prepared: Array[String] = GeneratorScript.prepare_words(raw, 15)
	t.check_equal(prepared.size(), 5, "prepared count")
	if prepared.size() == 5:
		t.check_equal(prepared[0], "ESPANA", "prepared 0")
		t.check_equal(prepared[1], "ZANAHORIA", "prepared 1")
		t.check_equal(prepared[2], "ARBOL", "prepared 2")
		t.check_equal(prepared[3], "NINO", "prepared 3")
		t.check_equal(prepared[4], "CASA", "prepared 4")
	t.check_equal(ThemeScript.normalize_word("ESPAÑA"), "ESPANA", "normalize ESPAÑA")
	t.check_equal(ThemeScript.normalize_word("ZANAHORIA"), "ZANAHORIA", "normalize ZANAHORIA")


func _test_tolerance(t: AssertScript) -> void:
	t.begin_test("UT-WS-05 80 percent tolerance")
	var config: DifficultyConfigScript = DifficultyConfigScript.new()
	config.id = "prueba-18"
	config.display_name = "Prueba"
	config.grid_size = 15
	config.target_words = 20
	config.minimum_words = 16
	config.category_count = 1
	config.par_seconds = 720
	for dir: Vector2i in WordPathScript.ALL_DIRECTIONS:
		config.directions.append(dir)
	var eighteen: Array[String] = []
	for i: int in range(18):
		eighteen.append("PALABRA" + String.chr(65 + i))
	var result: GenerationResultScript = _generator.generate(config, eighteen, 13)
	t.check_equal(result.requested_words.size(), 18, "requested words")
	t.check_equal(result.minimum_required, 16, "minimum required")
	t.check_true(result.placed_count >= 16, "placed at least 16")
	t.check_true(result.meets_minimum, "meets minimum")


func _test_controlled_failure(t: AssertScript) -> void:
	t.begin_test("Generator: controlled failure fills board")
	var tiny: DifficultyConfigScript = DifficultyConfigScript.new()
	tiny.id = "prueba-corta"
	tiny.display_name = "Prueba"
	tiny.grid_size = 5
	tiny.target_words = 20
	tiny.minimum_words = 16
	tiny.category_count = 1
	tiny.par_seconds = 60
	for dir: Vector2i in WordPathScript.ALL_DIRECTIONS:
		tiny.directions.append(dir)
	var result: GenerationResultScript = _generator.generate(tiny, SHORT_WORDS, 3)
	t.check_false(result.meets_minimum, "does not meet minimum")
	t.check_equal(result.rows, 5, "rows is 5")
	for y: int in range(result.rows):
		for x: int in range(result.columns):
			var letter: String = result.get_letter(Vector2i(x, y))
			t.check_true(letter >= "A" and letter <= "Z", "cell %d,%d filled" % [x, y])


func _test_overlap(t: AssertScript) -> void:
	t.begin_test("Generator: overlap only on matching letter")
	var grid: Array[String] = GeneratorScript.create_empty_grid(10, 10)
	t.check_true(GeneratorScript.try_place_word("CASA", Vector2i(0, 0), Vector2i(1, 0), grid, 10), "place CASA")
	t.check_true(GeneratorScript.try_place_word("SALA", Vector2i(0, 2), Vector2i(1, 0), grid, 10), "place SALA overlapping S")
	t.check_equal(grid[2], "S", "grid[0,2] is S")
	t.check_false(GeneratorScript.try_place_word("CAMA", Vector2i(0, 0), Vector2i(1, 0), grid, 10), "CAMA conflicts")
	t.check_false(GeneratorScript.try_place_word("LARGO", Vector2i(7, 5), Vector2i(1, 0), grid, 10), "LARGO out of bounds")
	t.check_false(GeneratorScript.try_place_word("MALA", Vector2i(0, 0), Vector2i(2, 0), grid, 10), "non unit direction")


func _test_15x15_performance(t: AssertScript) -> void:
	t.begin_test("Generator: 15x15 under 500 ms")
	var maestro: DifficultyConfigScript = DifficultyCatalogScript.load_by_id("maestro")
	var bank: Array[ThemeScript] = WordBankScript.load_all()
	var words: Array[String] = GeneratorScript.prepare_words(bank[0].words, maestro.grid_size)
	t.check_true(words.size() >= maestro.target_words, "bank has enough words")
	var start_usec: int = Time.get_ticks_usec()
	var result: GenerationResultScript = _generator.generate(maestro, words, 42)
	var elapsed_ms: float = float(Time.get_ticks_usec() - start_usec) / 1000.0
	print("[UT-WS] 15x15 with %d words: %d placed in %.1f ms (%d attempt/s)" % [maestro.target_words, result.placed_count, elapsed_ms, result.attempts])
	t.check_true(result.meets_minimum, "15x15 meets minimum")
	t.check_true(elapsed_ms < 500.0, "15x15 under 500 ms (got %.1f ms)" % elapsed_ms)


func _test_metadata_and_reproducibility(t: AssertScript) -> void:
	t.begin_test("Generator: metadata and reproducibility")
	var config: DifficultyConfigScript = DifficultyConfigScript.new()
	config.id = "t"
	config.display_name = "T"
	config.grid_size = 8
	config.target_words = 5
	config.minimum_words = 4
	config.category_count = 1
	config.par_seconds = 60
	config.directions.assign(WordPathScript.ORTHOGONAL_FORWARD)
	var words: Array[String] = ["CASA", "MESA", "PERRO", "GATO", "LUNA"]
	var result: GenerationResultScript = _generator.generate(config, words, 7)
	t.check_equal(result.rows, 8, "rows")
	t.check_equal(result.columns, 8, "columns")
	t.check_true(result.placed_count >= 1, "some placed")
	t.check_true(result.meets_minimum, "meets minimum")
	t.check_true(result.attempts >= 1, "attempts >= 1")
	t.check_true(_generator.last_attempts >= 1, "last attempts >= 1")
	t.check_equal(result.read_path(Vector2i(0, 0), Vector2i(0, 0)), "", "same cell empty path")
	t.check_equal(result.read_path(Vector2i(-1, 0), Vector2i(0, 0)), "", "out of bounds path")
	t.check_equal(result.get_letter(Vector2i(-1, 0)), " ", "out of bounds letter space")
	t.check_equal(result.unplaced_words.size(), result.requested_words.size() - result.placed_count, "unplaced words count")
	var r2: GenerationResultScript = _generator.generate(config, words, 7)
	t.check_equal(r2.placed_count, result.placed_count, "same seed placed count")
	for y: int in range(result.rows):
		for x: int in range(result.columns):
			t.check_equal(r2.get_letter(Vector2i(x, y)), result.get_letter(Vector2i(x, y)), "same seed cell %d,%d" % [x, y])


func _test_empty_and_unplaceable(t: AssertScript) -> void:
	t.begin_test("Generator: empty and unplaceable input")
	var config: DifficultyConfigScript = DifficultyConfigScript.new()
	config.id = "t"
	config.display_name = "T"
	config.grid_size = 5
	config.target_words = 5
	config.minimum_words = 4
	config.category_count = 1
	config.par_seconds = 60
	for dir: Vector2i in WordPathScript.ALL_DIRECTIONS:
		config.directions.append(dir)
	var empty_words: Array[String] = []
	var empty: GenerationResultScript = _generator.generate(config, empty_words, 1)
	t.check_false(empty.meets_minimum, "empty fails minimum")
	t.check_equal(empty.placed_count, 0, "empty placements")
	t.check_equal(empty.rows, 5, "empty rows")
	var null_words: Array[String] = []
	var nullish: GenerationResultScript = _generator.generate(config, null_words, 1)
	t.check_equal(nullish.rows, 5, "nullish rows")
	var unplaceable_words: Array[String] = ["A", "BB", "CCC", "1234", "CASA"]
	var unplaceable: GenerationResultScript = _generator.generate(config, unplaceable_words, 2)
	t.check_true(unplaceable.placed_count <= 1, "only valid word can be placed")
	var none_words: Array[String] = []
	var prepared: Array[String] = GeneratorScript.prepare_words(none_words, 8)
	t.check_equal(prepared.size(), 0, "prepare empty words empty")


func _test_default_directions(t: AssertScript) -> void:
	t.begin_test("Generator: default directions fallback")
	var config: DifficultyConfigScript = DifficultyConfigScript.new()
	config.id = "t"
	config.display_name = "T"
	config.grid_size = 8
	config.target_words = 3
	config.minimum_words = 3
	config.category_count = 1
	config.par_seconds = 60
	var words: Array[String] = ["CASA", "MESA", "GATO"]
	var result: GenerationResultScript = _generator.generate(config, words, 9)
	t.check_true(result.placed_count >= 1, "some placement with default directions")
	for placement: WordPlacementScript in result.placements:
		t.check_true(placement.direction == Vector2i(1, 0) or placement.direction == Vector2i(0, 1), "default direction %s" % str(placement.direction))


func _test_try_place_validation(t: AssertScript) -> void:
	t.begin_test("Generator: TryPlaceWord validates input")
	var grid: Array[String] = GeneratorScript.create_empty_grid(4, 4)
	t.check_false(GeneratorScript.try_place_word("", Vector2i.ZERO, Vector2i(1, 0), grid, 4), "empty word rejected")
	t.check_false(GeneratorScript.try_place_word("CASA", Vector2i.ZERO, Vector2i(2, 0), grid, 4), "non-unit direction rejected")
	t.check_false(GeneratorScript.try_place_word("SOL", Vector2i.ZERO, Vector2i(1, 0), grid, 4), "short word rejected")
	t.check_true(GeneratorScript.try_place_word("CASA", Vector2i.ZERO, Vector2i(1, 0), grid, 4), "valid word placed")


func _read_placement(result: GenerationResultScript, placement: WordPlacementScript) -> String:
	var text: String = ""
	for coord: Vector2i in placement.cells:
		text += result.get_letter(coord)
	return text
