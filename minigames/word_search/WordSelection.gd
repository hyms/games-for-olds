extends RefCounted
## Picks thematic categories and normalized unique words for one game.

const UtilsScript = preload("res://core/Utils.gd")
const DifficultyConfigScript = preload("res://minigames/word_search/DifficultyConfig.gd")
const WordSearchThemeScript = preload("res://resources/themes/WordSearchTheme.gd")
const WordSearchGeneratorScript = preload("res://minigames/word_search/WordSearchGenerator.gd")
const ShuffleBagSystemScript = preload("res://minigames/word_search/ShuffleBagSystem.gd")
const WordSelectionResultScript = preload("res://minigames/word_search/WordSelectionResult.gd")

const MAX_BAG_DRAWS: int = 80


static func pick(
	config: DifficultyConfigScript,
	categories: Array[WordSearchThemeScript],
	bag: ShuffleBagSystemScript = null,
	seed_value: int = -1
) -> WordSelectionResultScript:
	var by_id: Dictionary = {}
	var ordered: Array[WordSearchThemeScript] = []
	if categories != null:
		for category: WordSearchThemeScript in categories:
			if category == null or category.category_id.is_empty() or by_id.has(category.category_id):
				continue
			by_id[category.category_id] = category
			ordered.append(category)

	var wanted: int = clampi(config.category_count, 1, maxi(1, by_id.size()))
	var chosen: Array[String] = []

	if bag != null:
		for _draw: int in range(MAX_BAG_DRAWS):
			if chosen.size() >= wanted:
				break
			var id: String = bag.next_group()
			if not id.is_empty() and by_id.has(id) and not chosen.has(id):
				chosen.append(id)

	for category: WordSearchThemeScript in ordered:
		if chosen.size() >= wanted:
			break
		if not chosen.has(category.category_id):
			chosen.append(category.category_id)

	var pool: Array[String] = []
	var seen: Dictionary = {}
	for id: String in chosen:
		var category: WordSearchThemeScript = by_id[id] as WordSearchThemeScript
		var prepared: Array[String] = WordSearchGeneratorScript.prepare_words(category.words, config.grid_size)
		for word: String in prepared:
			if not seen.has(word):
				seen[word] = true
				pool.append(word)

	UtilsScript.shuffle_strings(pool, UtilsScript.create_rng(seed_value))
	var take: int = mini(maxi(1, config.target_words), pool.size())
	var words: Array[String] = []
	for index: int in range(take):
		words.append(pool[index])
	return WordSelectionResultScript.new(words, chosen)
