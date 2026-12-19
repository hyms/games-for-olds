extends RefCounted
## Reference parity vectors for DifficultyConfig and DifficultyCatalog.

const DifficultyCatalogScript = preload("res://minigames/word_search/DifficultyCatalog.gd")
const DifficultyConfigScript = preload("res://minigames/word_search/DifficultyConfig.gd")
const WordPathScript = preload("res://minigames/word_search/WordPath.gd")
const AssertScript = preload("res://tests/unit/TestAssert.gd")


func run(t: AssertScript) -> void:
	_test_catalog_order(t)
	_test_spec_rows(t)
	_test_easy_directions(t)
	_test_chain(t)
	_test_minimum_rule(t)
	_test_validate_errors(t)
	_test_catalog_lookup_and_cache(t)
	_test_labels(t)


func _test_catalog_order(t: AssertScript) -> void:
	t.begin_test("DifficultyCatalog: order")
	var levels: Array[DifficultyConfigScript] = DifficultyCatalogScript.load_all()
	t.check_equal(levels.size(), 4, "four levels")
	if levels.size() == 4:
		t.check_equal(levels[0].id, "facil", "level 0")
		t.check_equal(levels[1].id, "medio", "level 1")
		t.check_equal(levels[2].id, "dificil", "level 2")
		t.check_equal(levels[3].id, "maestro", "level 3")


func _test_spec_rows(t: AssertScript) -> void:
	t.begin_test("DifficultyConfig: spec rows")
	var medium_dirs: Array[Vector2i] = [Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(-1, 1)]
	_check_level(t, DifficultyCatalogScript.load_by_id("facil"), "Fácil", 8, 5, 4, 1, 240, "", WordPathScript.ORTHOGONAL_FORWARD)
	_check_level(t, DifficultyCatalogScript.load_by_id("medio"), "Medio", 10, 8, 7, 1, 420, "facil", medium_dirs)
	_check_level(t, DifficultyCatalogScript.load_by_id("dificil"), "Difícil", 12, 12, 10, 2, 600, "medio", WordPathScript.ALL_DIRECTIONS)
	_check_level(t, DifficultyCatalogScript.load_by_id("maestro"), "Maestro", 15, 20, 16, 4, 720, "dificil", WordPathScript.ALL_DIRECTIONS)


func _check_level(
	t: AssertScript,
	level: DifficultyConfigScript,
	display_name: String,
	grid_size: int,
	target: int,
	minimum: int,
	categories: int,
	par_seconds: int,
	previous: String,
	directions: Array[Vector2i]
) -> void:
	t.check_not_null(level, "level %s exists" % display_name)
	if level == null:
		return
	t.check_equal(level.display_name, display_name, "%s name" % display_name)
	t.check_equal(level.grid_size, grid_size, "%s grid" % display_name)
	t.check_equal(level.target_words, target, "%s target" % display_name)
	t.check_equal(level.minimum_words, minimum, "%s minimum" % display_name)
	t.check_equal(level.category_count, categories, "%s categories" % display_name)
	t.check_equal(level.par_seconds, par_seconds, "%s par" % display_name)
	t.check_equal(level.previous_level_id, previous, "%s previous" % display_name)
	t.check_equal(level.validate().size(), 0, "%s validate" % display_name)
	t.check_equal(level.directions.size(), directions.size(), "%s directions count" % display_name)
	for dir: Vector2i in directions:
		t.check_true(level.allows_direction(dir), "%s allows %s" % [display_name, str(dir)])


func _test_easy_directions(t: AssertScript) -> void:
	t.begin_test("DifficultyConfig: easy directions")
	var easy: DifficultyConfigScript = DifficultyCatalogScript.load_by_id("facil")
	t.check_equal(easy.directions.size(), 2, "two directions")
	t.check_true(easy.allows_direction(Vector2i(1, 0)), "east allowed")
	t.check_true(easy.allows_direction(Vector2i(0, 1)), "south allowed")
	t.check_false(easy.allows_direction(Vector2i(1, 1)), "diag denied")
	t.check_false(easy.allows_direction(Vector2i(-1, 0)), "west denied")
	t.check_false(easy.allows_direction(Vector2i(0, -1)), "north denied")


func _test_chain(t: AssertScript) -> void:
	t.begin_test("DifficultyCatalog: chained levels")
	var levels: Array[DifficultyConfigScript] = DifficultyCatalogScript.load_all()
	t.check_equal(levels[0].previous_level_id, "", "first has no previous")
	for i: int in range(1, levels.size()):
		t.check_equal(levels[i].previous_level_id, levels[i - 1].id, "chain %d" % i)


func _test_minimum_rule(t: AssertScript) -> void:
	t.begin_test("DifficultyConfig: 80 percent minimum")
	t.check_equal(DifficultyConfigScript.minimum_for(5, 4), 4, "5/4")
	t.check_equal(DifficultyConfigScript.minimum_for(8, 7), 7, "8/7")
	t.check_equal(DifficultyConfigScript.minimum_for(12, 10), 10, "12/10")
	t.check_equal(DifficultyConfigScript.minimum_for(20, 16), 16, "20/16")
	t.check_equal(DifficultyConfigScript.minimum_for(20, 15), 16, "20/15 raised")
	t.check_equal(DifficultyConfigScript.minimum_for(20, 30), 20, "20/30 capped")
	t.check_equal(DifficultyConfigScript.eighty_percent(20), 16, "eighty percent 20")
	for level: DifficultyConfigScript in DifficultyCatalogScript.load_all():
		t.check_equal(level.effective_minimum, DifficultyConfigScript.minimum_for(level.target_words, level.minimum_words), "%s effective minimum" % level.id)


func _test_validate_errors(t: AssertScript) -> void:
	t.begin_test("DifficultyConfig: validate errors")
	var broken: DifficultyConfigScript = DifficultyConfigScript.new()
	broken.id = ""
	broken.display_name = ""
	broken.grid_size = 99
	broken.target_words = 0
	broken.minimum_words = 0
	broken.category_count = 0
	broken.par_seconds = 0
	broken.directions.clear()
	broken.directions.append(Vector2i(2, 0))
	var errors: Array[String] = broken.validate()
	t.check_true(errors.size() >= 5, "several errors reported (%d)" % errors.size())


func _test_catalog_lookup_and_cache(t: AssertScript) -> void:
	t.begin_test("DifficultyCatalog: lookup and cache")
	DifficultyCatalogScript.invalidate_cache()
	t.check_null(DifficultyCatalogScript.load_by_id(""), "empty id null")
	t.check_null(DifficultyCatalogScript.load_by_id("  "), "spaces id null")
	t.check_null(DifficultyCatalogScript.load_by_id("nope"), "unknown id null")
	var facil: DifficultyConfigScript = DifficultyCatalogScript.load_by_id("facil")
	t.check_not_null(facil, "facil exists")
	if facil != null:
		t.check_equal(facil.id, "facil", "facil id")
	t.check_equal(DifficultyCatalogScript.level_number_for("facil"), 1, "level number facil")
	t.check_equal(DifficultyCatalogScript.level_number_for("medio"), 2, "level number medio")
	t.check_equal(DifficultyCatalogScript.level_number_for("dificil"), 3, "level number dificil")
	t.check_equal(DifficultyCatalogScript.level_number_for("maestro"), 4, "level number maestro")
	t.check_equal(DifficultyCatalogScript.level_number_for("inexistente"), 1, "unknown level number")
	var first: DifficultyConfigScript = DifficultyCatalogScript.first()
	var first2: DifficultyConfigScript = DifficultyCatalogScript.first()
	t.check_not_null(first, "first exists")
	t.check_true(first == first2, "cache returns same instance")
	DifficultyCatalogScript.invalidate_cache()
	var reloaded: DifficultyConfigScript = DifficultyCatalogScript.first()
	t.check_not_null(reloaded, "reloaded first exists")
	if reloaded != null:
		t.check_equal(reloaded.id, "facil", "reloaded id")


func _test_labels(t: AssertScript) -> void:
	t.begin_test("DifficultyConfig: labels")
	var hard: DifficultyConfigScript = DifficultyCatalogScript.load_by_id("dificil")
	t.check_equal(hard.board_label, "12 × 12", "board label")
	t.check_true(hard.summary_label.contains("Difícil"), "summary contains name")
	t.check_true(hard.menu_label.contains("12 × 12"), "menu label board")
	t.check_true(hard.menu_label.contains("12 palabras"), "menu label target")
	t.check_false(hard.allows_direction(Vector2i.ZERO), "zero direction denied")
