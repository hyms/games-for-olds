extends RefCounted
## Per-game WordSearchRun state and zero cross-run static state.

const WordSearchRunScript = preload("res://minigames/word_search/WordSearchRun.gd")
const DifficultyCatalogScript = preload("res://minigames/word_search/DifficultyCatalog.gd")
const DifficultyConfigScript = preload("res://minigames/word_search/DifficultyConfig.gd")
const ShuffleBagSystemScript = preload("res://minigames/word_search/ShuffleBagSystem.gd")
const WordSelectionResultScript = preload("res://minigames/word_search/WordSelectionResult.gd")
const AssertScript = preload("res://tests/unit/TestAssert.gd")


func run(t: AssertScript) -> void:
	t.begin_test("WordSearchRun: default difficulty and shared bag instance")
	var run: WordSearchRunScript = WordSearchRunScript.new()
	t.check_equal(run.selected_id, "facil", "default selected id")
	t.check_null(run.selected_difficulty, "no explicit difficulty yet")
	var resolved: DifficultyConfigScript = run.resolve_difficulty()
	t.check_not_null(resolved, "resolved difficulty")
	if resolved != null:
		t.check_equal(resolved.id, "facil", "resolved id is facil")
	t.check_not_null(run.selected_difficulty, "selection cached on run")
	t.check_true(run.bag == run.bag, "bag property returns same instance")

	t.begin_test("WordSearchRun: select, reset bag and reset")
	var medium: DifficultyConfigScript = DifficultyCatalogScript.load_by_id("medio")
	run.select(medium)
	t.check_equal(run.selected_id, "medio", "selected medio")
	t.check_true(run.resolve_difficulty() == medium, "resolve keeps selection")
	run.reset_bag(123)
	t.check_equal(run.bag.remaining(), 20, "bag reset has 20 draws")
	t.check_equal(run.bag.refill_count, 1, "bag reset filled once")
	run.reset()
	t.check_null(run.selected_difficulty, "reset clears difficulty")
	t.check_equal(run.selected_id, "facil", "reset returns default id")
	t.check_equal(run.bag.remaining(), 20, "reset creates fresh bag")


	t.begin_test("WordSearchRun: independent bags per run")
	var first: WordSearchRunScript = WordSearchRunScript.new()
	var second: WordSearchRunScript = WordSearchRunScript.new()
	t.check_false(first.bag == second.bag, "each run owns its bag")
	var first_group: String = first.bag.next_group()
	t.check_false(first_group.is_empty(), "first run draws a group")
	t.check_equal(first.bag.remaining(), 19, "first bag advanced")
	t.check_equal(second.bag.remaining(), 20, "second bag untouched")
	var hard: DifficultyConfigScript = DifficultyCatalogScript.load_by_id("dificil")
	first.select(hard)
	t.check_equal(first.selected_id, "dificil", "first run selected dificil")
	t.check_equal(second.selected_id, "facil", "second run still default")

	t.begin_test("WordSearchRun: pick_words uses run bag and seed")
	first.reset_bag(55)
	var picked_a: WordSelectionResultScript = first.pick_words(9)
	var picked_b: WordSelectionResultScript = first.pick_words(10)
	t.check_equal(picked_a.words.size(), hard.target_words, "first pick target count")
	t.check_equal(picked_b.words.size(), hard.target_words, "second pick target count")
	t.check_true(first.bag.remaining() < 20, "run bag advanced by picks")
	t.check_equal(second.bag.remaining(), 20, "other run bag still untouched")
