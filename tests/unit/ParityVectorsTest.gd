extends RefCounted
## Exact reference reference parity vectors loaded from tests/fixtures/step4_parity.json.

const GeneratorScript = preload("res://minigames/word_search/WordSearchGenerator.gd")
const GenerationResultScript = preload("res://minigames/word_search/GenerationResult.gd")
const WordPlacementScript = preload("res://minigames/word_search/WordPlacement.gd")
const DifficultyCatalogScript = preload("res://minigames/word_search/DifficultyCatalog.gd")
const DifficultyConfigScript = preload("res://minigames/word_search/DifficultyConfig.gd")
const WordPathScript = preload("res://minigames/word_search/WordPath.gd")
const WordBankScript = preload("res://resources/themes/WordBank.gd")
const WordSelectionScript = preload("res://minigames/word_search/WordSelection.gd")
const WordSelectionResultScript = preload("res://minigames/word_search/WordSelectionResult.gd")
const ShuffleBagSystemScript = preload("res://minigames/word_search/ShuffleBagSystem.gd")
const AssertScript = preload("res://tests/unit/TestAssert.gd")
const FIXTURE_PATH: String = "res://tests/fixtures/step4_parity.json"
const SHORT_WORDS: Array[String] = [
	"PERRO", "GATO", "MESA", "SILLA", "LIMA", "VACA", "PATO", "CASA",
	"SOL", "LUNA", "RIO", "MAR", "FLOR", "TREN", "BARCO", "AVION",
	"LIBRO", "CARTA", "PUERTA", "VENTANA",
]


func run(t: AssertScript) -> void:
	var file: FileAccess = FileAccess.open(FIXTURE_PATH, FileAccess.READ)
	t.begin_test("Parity: fixture load")
	t.check_not_null(file, "fixture exists")
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	t.check_true(parsed is Dictionary, "fixture is JSON object")
	if not (parsed is Dictionary):
		return
	var data: Dictionary = parsed as Dictionary
	_test_generator(t, data["generator"] as Array)
	_test_selection(t, data["selection"] as Array)
	_test_shuffle(t, data["shuffle"] as Array)


func _test_generator(t: AssertScript, cases: Array) -> void:
	for case_value: Variant in cases:
		var expected: Dictionary = case_value as Dictionary
		var case_name: String = str(expected["case"])
		t.begin_test("Parity generator: %s" % case_name)
		var config: DifficultyConfigScript = _config_for(case_name)
		var words: Array[String] = _words_for(case_name)
		var generator: GeneratorScript = GeneratorScript.new()
		var result: GenerationResultScript = generator.generate(config, words, _seed_for(case_name))
		t.check_equal(result.attempts, int(expected["attempts"]), "attempts")
		t.check_equal(generator.last_attempts, int(expected["last_attempts"]), "last_attempts")
		t.check_equal(result.placed_count, int(expected["placed_count"]), "placed_count")
		t.check_equal(result.minimum_required, int(expected["minimum_required"]), "minimum_required")
		t.check_equal(result.requested_words, _string_array(expected["requested_words"]), "requested_words")
		_check_placements(t, result, expected["placements"] as Array)
		_check_grid(t, result, expected["rows"] as Array)


func _check_placements(t: AssertScript, result: GenerationResultScript, expected_list: Array) -> void:
	t.check_equal(result.placements.size(), expected_list.size(), "placements count")
	var limit: int = mini(result.placements.size(), expected_list.size())
	for index: int in range(limit):
		var expected: Dictionary = expected_list[index] as Dictionary
		var actual: WordPlacementScript = result.placements[index]
		t.check_equal(actual.word, str(expected["word"]), "placement %d word" % index)
		t.check_vec(actual.start, _vec(expected["start"]), "placement %d start" % index)
		t.check_vec(actual.direction, _vec(expected["direction"]), "placement %d direction" % index)
		var expected_cells: Array[Vector2i] = []
		for cell_value: Variant in expected["cells"] as Array:
			expected_cells.append(_vec(cell_value))
		t.check_equal(actual.cells, expected_cells, "placement %d cells" % index)
		t.check_vec(actual.end, expected_cells[expected_cells.size() - 1], "placement %d end" % index)


func _check_grid(t: AssertScript, result: GenerationResultScript, expected_rows: Array) -> void:
	t.check_equal(result.rows, expected_rows.size(), "rows count")
	for y: int in range(mini(result.rows, expected_rows.size())):
		var row: String = ""
		for x: int in range(result.columns):
			row += result.get_letter(Vector2i(x, y))
		t.check_equal(row, str(expected_rows[y]), "grid row %d" % y)


func _config_for(case_name: String) -> DifficultyConfigScript:
	if case_name.begins_with("facil"):
		return DifficultyCatalogScript.load_by_id("facil")
	if case_name.begins_with("medio"):
		return DifficultyCatalogScript.load_by_id("medio")
	if case_name.begins_with("dificil"):
		return DifficultyCatalogScript.load_by_id("dificil")
	if case_name.begins_with("maestro"):
		return DifficultyCatalogScript.load_by_id("maestro")
	var config: DifficultyConfigScript = DifficultyConfigScript.new()
	config.id = "parity"
	config.display_name = "Parity"
	config.category_count = 1
	for dir: Vector2i in WordPathScript.ALL_DIRECTIONS:
		config.directions.append(dir)
	if case_name.begins_with("custom18"):
		config.grid_size = 15
		config.target_words = 20
		config.minimum_words = 16
		config.par_seconds = 720
	elif case_name.begins_with("tiny"):
		config.grid_size = 5
		config.target_words = 20
		config.minimum_words = 16
		config.par_seconds = 60
	else:
		config.grid_size = 8
		config.target_words = 5
		config.minimum_words = 4
		config.par_seconds = 60
		config.directions.assign(WordPathScript.ORTHOGONAL_FORWARD)
	return config


func _words_for(case_name: String) -> Array[String]:
	if case_name == "custom18_13":
		var eighteen: Array[String] = []
		for i: int in range(18):
			eighteen.append("PALABRA" + String.chr(65 + i))
		return eighteen
	if case_name == "maestro_bank_42":
		var bank: Array = WordBankScript.load_all()
		var first: Resource = bank[0] as Resource
		var words_value: Variant = first.get("words")
		var raw: Array[String] = _string_array(words_value)
		return GeneratorScript.prepare_words(raw, 15)
	if case_name == "small_7":
		var small: Array[String] = ["CASA", "MESA", "PERRO", "GATO", "LUNA"]
		return small
	var copy: Array[String] = []
	copy.assign(SHORT_WORDS)
	return copy


func _seed_for(case_name: String) -> int:
	var parts: PackedStringArray = case_name.split("_")
	return int(parts[parts.size() - 1])


func _test_selection(t: AssertScript, cases: Array) -> void:
	for case_value: Variant in cases:
		var expected: Dictionary = case_value as Dictionary
		var case_name: String = str(expected["case"])
		t.begin_test("Parity selection: %s" % case_name)
		var config_id: String = case_name.split("_")[0]
		var config: DifficultyConfigScript = DifficultyCatalogScript.load_by_id(config_id)
		var bag: ShuffleBagSystemScript = null
		if not case_name.contains("_nobag_"):
			var bag_part: PackedStringArray = case_name.split("_bag")
			var after_bag: PackedStringArray = (bag_part[1] as String).split("_")
			var bag_seed: int = int(after_bag[0])
			bag = ShuffleBagSystemScript.new(WordBankScript.ids(), bag_seed)
		var word_seed: int = int(case_name.split("_seed")[1])
		var result: WordSelectionResultScript = WordSelectionScript.pick(config, WordBankScript.load_all(), bag, word_seed)
		t.check_equal(_string_array(result.category_ids), _string_array(expected["category_ids"]), "category_ids")
		t.check_equal(_string_array(result.words), _string_array(expected["words"]), "words")


func _test_shuffle(t: AssertScript, cases: Array) -> void:
	for case_value: Variant in cases:
		var expected: Dictionary = case_value as Dictionary
		var case_name: String = str(expected["case"])
		t.begin_test("Parity shuffle: %s" % case_name)
		if case_name == "state_99":
			var state_bag: ShuffleBagSystemScript = ShuffleBagSystemScript.new(WordBankScript.ids(), 99)
			for _i: int in range(7):
				state_bag.next_group()
			t.check_equal(state_bag.remaining(), int(expected["remaining"]), "remaining before")
			t.check_equal(state_bag.refill_count, int(expected["refill_count"]), "refill before")
			var raw: RefCounted = ShuffleBagSystemScript.from_dictionary(state_bag.to_dictionary())
			var restored: ShuffleBagSystemScript = raw as ShuffleBagSystemScript
			t.check_not_null(restored, "restored exists")
			if restored != null:
				t.check_equal(restored.remaining(), int(expected["restored_remaining"]), "restored remaining")
				t.check_equal(restored.refill_count, int(expected["restored_refill_count"]), "restored refill")
				var actual_cont: Array[String] = []
				var restored_cont: Array[String] = []
				for _i: int in range(10):
					actual_cont.append(state_bag.next_group())
					restored_cont.append(restored.next_group())
				t.check_equal(actual_cont, _string_array(expected["continuation"]), "continuation")
				t.check_equal(restored_cont, _string_array(expected["restored_continuation"]), "restored continuation")
			continue
		var seed_value: int = int(case_name.split("_")[1])
		var bag: ShuffleBagSystemScript = ShuffleBagSystemScript.new(WordBankScript.ids(), seed_value)
		var sequence: Array[String] = []
		for _i: int in range((expected["sequence"] as Array).size()):
			sequence.append(bag.next_group())
		t.check_equal(sequence, _string_array(expected["sequence"]), "sequence")
		t.check_equal(bag.refill_count, int(expected["refill_count"]), "refill_count")
		t.check_equal(bag.remaining(), int(expected["remaining"]), "remaining")


func _vec(value: Variant) -> Vector2i:
	var coords: Array = value as Array
	return Vector2i(int(coords[0]), int(coords[1]))


func _string_array(value: Variant) -> Array[String]:
	var result: Array[String] = []
	if value is Array:
		for item: Variant in value as Array:
			result.append(str(item))
	return result
