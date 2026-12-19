extends RefCounted
## Catalog of the four difficulty levels in spec order.

const DifficultyConfigScript = preload("res://minigames/word_search/DifficultyConfig.gd")

const DEFAULT_ID: String = "facil"
const PATHS: Array[String] = [
	"res://resources/difficulties/facil.tres",
	"res://resources/difficulties/medio.tres",
	"res://resources/difficulties/dificil.tres",
	"res://resources/difficulties/maestro.tres",
]

static var _levels_cache: Array[DifficultyConfigScript] = []
static var _cache_loaded: bool = false


static func load_all() -> Array[DifficultyConfigScript]:
	if _cache_loaded:
		return _levels_cache
	var levels: Array[DifficultyConfigScript] = []
	for path: String in PATHS:
		if not ResourceLoader.exists(path):
			push_error("[DifficultyCatalog] falta el recurso %s" % path)
			continue
		var loaded: Resource = ResourceLoader.load(path) as Resource
		var level: DifficultyConfigScript = loaded as DifficultyConfigScript
		if level == null:
			push_error("[DifficultyCatalog] %s no es un DifficultyConfig" % path)
			continue
		levels.append(level)
	_levels_cache = levels
	_cache_loaded = true
	return _levels_cache


static func load_by_id(id: String) -> DifficultyConfigScript:
	if id.strip_edges().is_empty():
		return null
	for level: DifficultyConfigScript in load_all():
		if level.id == id:
			return level
	return null


static func first() -> DifficultyConfigScript:
	var levels: Array[DifficultyConfigScript] = load_all()
	return levels[0] if not levels.is_empty() else null


static func level_number_for(id: String) -> int:
	var levels: Array[DifficultyConfigScript] = load_all()
	for index: int in range(levels.size()):
		if levels[index].id == id:
			return index + 1
	return 1


static func invalidate_cache() -> void:
	_levels_cache.clear()
	_cache_loaded = false
