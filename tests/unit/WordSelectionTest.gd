extends RefCounted
## Reference parity vectors for WordSelection.

const WordSelectionScript = preload("res://minigames/word_search/WordSelection.gd")
const WordSelectionResultScript = preload("res://minigames/word_search/WordSelectionResult.gd")
const DifficultyCatalogScript = preload("res://minigames/word_search/DifficultyCatalog.gd")
const DifficultyConfigScript = preload("res://minigames/word_search/DifficultyConfig.gd")
const ShuffleBagSystemScript = preload("res://minigames/word_search/ShuffleBagSystem.gd")
const WordBankScript = preload("res://resources/themes/WordBank.gd")
const ThemeScript = preload("res://resources/themes/WordSearchTheme.gd")
const AssertScript = preload("res://tests/unit/TestAssert.gd")


func run(t: AssertScript) -> void:
	_test_category_count(t)
	_test_categories_distinct(t)
	_test_words_normalized_unique(t)
	_test_bag_advances(t)
	_test_without_bag(t)


func _pick(config: DifficultyConfigScript, bag: ShuffleBagSystemScript, seed_value: int) -> WordSelectionResultScript:
	return WordSelectionScript.pick(config, WordBankScript.load_all(), bag, seed_value)


func _test_category_count(t: AssertScript) -> void:
	t.begin_test("WordSelection: category count per difficulty")
	var expected: Dictionary = {"facil": 1, "medio": 1, "dificil": 2, "maestro": 4}
	for id: String in ["facil", "medio", "dificil", "maestro"]:
		var config: DifficultyConfigScript = DifficultyCatalogScript.load_by_id(id)
		var bag: ShuffleBagSystemScript = ShuffleBagSystemScript.new(WordBankScript.ids(), 123)
		var result: WordSelectionResultScript = _pick(config, bag, 123)
		t.check_equal(result.category_ids.size(), int(expected[id]), "%s category count" % id)


func _test_categories_distinct(t: AssertScript) -> void:
	t.begin_test("WordSelection: distinct bank categories")
	var bank_ids: Array[String] = WordBankScript.ids()
	for id: String in ["facil", "dificil", "maestro"]:
		var config: DifficultyConfigScript = DifficultyCatalogScript.load_by_id(id)
		var bag: ShuffleBagSystemScript = ShuffleBagSystemScript.new(bank_ids, 99)
		var result: WordSelectionResultScript = _pick(config, bag, 8)
		var seen: Dictionary = {}
		for category_id: String in result.category_ids:
			t.check_true(bank_ids.has(category_id), "%s known category %s" % [id, category_id])
			t.check_false(seen.has(category_id), "%s repeated category %s" % [id, category_id])
			seen[category_id] = true
		t.check_equal(result.category_ids.size(), config.category_count, "%s category count" % id)


func _test_words_normalized_unique(t: AssertScript) -> void:
	t.begin_test("WordSelection: normalized unique target words")
	for config: DifficultyConfigScript in DifficultyCatalogScript.load_all():
		var bag: ShuffleBagSystemScript = ShuffleBagSystemScript.new(WordBankScript.ids(), 1234)
		var result: WordSelectionResultScript = _pick(config, bag, 21)
		t.check_equal(result.words.size(), config.target_words, "%s target words" % config.id)
		var seen: Dictionary = {}
		for word: String in result.words:
			t.check_equal(ThemeScript.normalize_word(word), word, "%s normalized %s" % [config.id, word])
			t.check_false(seen.has(word), "%s repeated word %s" % [config.id, word])
			seen[word] = true
			t.check_true(word.length() >= ThemeScript.MIN_BANK_WORD_LENGTH and word.length() <= config.grid_size, "%s length %s" % [config.id, word])


func _test_bag_advances(t: AssertScript) -> void:
	t.begin_test("WordSelection: bag advances between games")
	var bag: ShuffleBagSystemScript = ShuffleBagSystemScript.new(WordBankScript.ids(), 77)
	var easy: DifficultyConfigScript = DifficultyCatalogScript.load_by_id("facil")
	var before: int = bag.remaining()
	var first: WordSelectionResultScript = _pick(easy, bag, 1)
	var second: WordSelectionResultScript = _pick(easy, bag, 2)
	t.check_equal(first.words.size(), easy.target_words, "first pick count")
	t.check_equal(second.words.size(), easy.target_words, "second pick count")
	t.check_true(bag.remaining() < before, "bag remaining decreased")


func _test_without_bag(t: AssertScript) -> void:
	t.begin_test("WordSelection: no bag uses catalog order")
	var config: DifficultyConfigScript = DifficultyCatalogScript.load_by_id("dificil")
	var result: WordSelectionResultScript = WordSelectionScript.pick(config, WordBankScript.load_all(), null, 5)
	var all_categories: Array[ThemeScript] = WordBankScript.load_all()
	t.check_equal(result.category_ids.size(), 2, "two categories")
	t.check_equal(result.category_ids[0], all_categories[0].category_id, "first catalog category")
	t.check_equal(result.category_ids[1], all_categories[1].category_id, "second catalog category")
