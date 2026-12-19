extends RefCounted
## UT-WS-07 and Reference parity vectors for WordBank and WordSearchTheme.

const WordBankScript = preload("res://resources/themes/WordBank.gd")
const ThemeScript = preload("res://resources/themes/WordSearchTheme.gd")
const AssertScript = preload("res://tests/unit/TestAssert.gd")

const EXPECTED_IDS: Array[String] = [
	"animales", "plantas", "frutas_verduras", "objetos", "profesiones",
	"paises_ciudades", "comidas", "instrumentos", "herramientas", "ropa",
]
const EXPECTED_NAMES: Array[String] = [
	"Animales y Naturaleza", "Plantas y Flores", "Frutas y Verduras",
	"Cosas del Hogar", "Profesiones y Oficios", "Países y Geografía",
	"Comidas y Postres", "Instrumentos Musicales", "Herramientas y Bricolaje",
	"Ropa y Costura",
]
const LETTERS: String = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"


func run(t: AssertScript) -> void:
	_test_bank_catalog(t)
	_test_categories_valid(t)
	_test_normalize(t)
	_test_theme_validate(t)
	_test_lookup(t)


func _test_bank_catalog(t: AssertScript) -> void:
	t.begin_test("WordBank: ten categories in spec order")
	var categories: Array[ThemeScript] = WordBankScript.load_all()
	t.check_equal(categories.size(), 10, "ten categories")
	var ids: Array[String] = []
	var names: Array[String] = []
	var total: int = 0
	var owners: Dictionary = {}
	for category: ThemeScript in categories:
		ids.append(category.category_id)
		names.append(category.theme_name)
		total += category.words.size()
		for word: String in category.words:
			t.check_false(owners.has(word), "'%s' duplicated across categories" % word)
			owners[word] = category.category_id
	t.check_equal(ids, EXPECTED_IDS, "category ids")
	t.check_equal(names, EXPECTED_NAMES, "category names")
	t.check_true(total >= 600, "total words >= 600 (got %d)" % total)
	t.check_true(owners.size() >= 600, "unique words >= 600")


func _test_categories_valid(t: AssertScript) -> void:
	t.begin_test("WordBank: each category valid with 60+ words")
	for category: ThemeScript in WordBankScript.load_all():
		var errors: Array[String] = category.validate()
		t.check_equal(errors.size(), 0, "%s validate: %s" % [category.category_id, ", ".join(errors)])
		var valid: int = 0
		for word: String in category.words:
			var normalized: String = ThemeScript.normalize_word(word)
			if normalized == word and normalized.length() >= 4 and normalized.length() <= 15:
				valid += 1
		t.check_true(valid >= 60, "%s has >= 60 valid words (got %d)" % [category.category_id, valid])


func _test_normalize(t: AssertScript) -> void:
	t.begin_test("WordSearchTheme: normalize words")
	t.check_equal(ThemeScript.normalize_word("casa"), "CASA", "lowercase")
	t.check_equal(ThemeScript.normalize_word("  mesa  "), "MESA", "trim")
	t.check_equal(ThemeScript.normalize_word("LUNA"), "LUNA", "uppercase")
	t.check_equal(ThemeScript.normalize_word("ESPAÑA"), "ESPANA", "ñ")
	t.check_equal(ThemeScript.normalize_word("pingüino"), "PINGUINO", "dieresis")
	t.check_equal(ThemeScript.normalize_word("jardín"), "JARDIN", "accent")
	t.check_equal(ThemeScript.normalize_word("árbol"), "ARBOL", "leading accent")
	t.check_equal(ThemeScript.normalize_word("niño"), "NINO", "child")
	t.check_equal(ThemeScript.normalize_word("ca-fe!"), "CAFE", "strip punctuation")
	t.check_equal(ThemeScript.normalize_word("1234"), "", "digits only")
	t.check_equal(ThemeScript.normalize_word("m3s4"), "MS", "mixed digits")


func _test_theme_validate(t: AssertScript) -> void:
	t.begin_test("WordSearchTheme: validate")
	var valid: ThemeScript = _make_category(_valid_words(60))
	t.check_equal(valid.validate().size(), 0, "valid category passes")
	var invalid_words: Array[String] = _valid_words(60)
	invalid_words.append(invalid_words[0])
	invalid_words.append("ABC")
	invalid_words.append("MESAÑ")
	var invalid: ThemeScript = _make_category(invalid_words)
	t.check_equal(invalid.validate().size(), 3, "duplicate + short + unnormalized")
	var empty: ThemeScript = _make_category([] as Array[String])
	t.check_true(empty.validate().size() >= 2, "empty category reports minimum and empty filter")
	var broken: ThemeScript = ThemeScript.new()
	broken.category_id = ""
	broken.theme_name = ""
	t.check_true(broken.validate().size() > 0, "missing id and name reported")


func _test_lookup(t: AssertScript) -> void:
	t.begin_test("WordBank: lookup by id")
	var category: ThemeScript = WordBankScript.load_by_id("instrumentos")
	t.check_not_null(category, "instrumentos exists")
	if category != null:
		t.check_equal(category.theme_name, "Instrumentos Musicales", "instrumentos name")
	t.check_null(WordBankScript.load_by_id("no_existe"), "unknown category null")


func _make_category(words: Array[String]) -> ThemeScript:
	var category: ThemeScript = ThemeScript.new()
	category.category_id = "prueba"
	category.theme_name = "Prueba"
	category.words.assign(words)
	return category


func _valid_words(count: int) -> Array[String]:
	var words: Array[String] = []
	for i: int in range(count):
		words.append(LETTERS[i / 26] + LETTERS[i % 26] + "CASA")
	return words
