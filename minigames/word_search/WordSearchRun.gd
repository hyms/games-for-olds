extends RefCounted
## Per-game word search state. Replaces static WordSearchSession state.

const DifficultyConfigScript = preload("res://minigames/word_search/DifficultyConfig.gd")
const DifficultyCatalogScript = preload("res://minigames/word_search/DifficultyCatalog.gd")
const ShuffleBagSystemScript = preload("res://minigames/word_search/ShuffleBagSystem.gd")
const WordBankScript = preload("res://resources/themes/WordBank.gd")
const WordSearchThemeScript = preload("res://resources/themes/WordSearchTheme.gd")
const WordSelectionScript = preload("res://minigames/word_search/WordSelection.gd")
const WordSelectionResultScript = preload("res://minigames/word_search/WordSelectionResult.gd")

var selected_difficulty: DifficultyConfigScript = null
var _bag: ShuffleBagSystemScript = null

var selected_id: String:
	get:
		if selected_difficulty != null:
			return selected_difficulty.id
		return DifficultyCatalogScript.DEFAULT_ID

var bag: ShuffleBagSystemScript:
	get:
		if _bag == null:
			var group_ids: Array[String] = WordBankScript.ids()
			_bag = ShuffleBagSystemScript.new(group_ids)
		return _bag


func select(difficulty: DifficultyConfigScript) -> void:
	selected_difficulty = difficulty


func resolve_difficulty() -> DifficultyConfigScript:
	if selected_difficulty != null:
		return selected_difficulty
	var loaded: DifficultyConfigScript = DifficultyCatalogScript.load_by_id(DifficultyCatalogScript.DEFAULT_ID)
	if loaded == null:
		loaded = DifficultyCatalogScript.first()
	selected_difficulty = loaded
	return selected_difficulty


func reset_bag(seed_value: int = -1) -> void:
	var group_ids: Array[String] = WordBankScript.ids()
	_bag = ShuffleBagSystemScript.new(group_ids, seed_value)


func reset() -> void:
	selected_difficulty = null
	_bag = null


func pick_words(seed_value: int = -1) -> WordSelectionResultScript:
	var config: DifficultyConfigScript = resolve_difficulty()
	var categories: Array[WordSearchThemeScript] = WordBankScript.load_all()
	return WordSelectionScript.pick(config, categories, bag, seed_value)
