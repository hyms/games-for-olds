extends RefCounted
## Catalog of the ten word bank categories in spec order.

const WordSearchThemeScript = preload("res://resources/themes/WordSearchTheme.gd")

const CATEGORY_PATHS: Array[String] = [
	"res://resources/themes/themes/animales.tres",
	"res://resources/themes/themes/plantas.tres",
	"res://resources/themes/themes/frutas_verduras.tres",
	"res://resources/themes/themes/objetos.tres",
	"res://resources/themes/themes/profesiones.tres",
	"res://resources/themes/themes/paises_ciudades.tres",
	"res://resources/themes/themes/comidas.tres",
	"res://resources/themes/themes/instrumentos.tres",
	"res://resources/themes/themes/herramientas.tres",
	"res://resources/themes/themes/ropa.tres",
]

static var _categories_cache: Array[WordSearchThemeScript] = []
static var _cache_loaded: bool = false


static func load_all() -> Array[WordSearchThemeScript]:
	if _cache_loaded:
		return _categories_cache
	var categories: Array[WordSearchThemeScript] = []
	for path: String in CATEGORY_PATHS:
		if not ResourceLoader.exists(path):
			push_error("[WordBank] falta el recurso %s" % path)
			continue
		var loaded: Resource = ResourceLoader.load(path) as Resource
		var category: WordSearchThemeScript = loaded as WordSearchThemeScript
		if category == null:
			push_error("[WordBank] %s no es una WordSearchTheme" % path)
			continue
		categories.append(category)
	_categories_cache = categories
	_cache_loaded = true
	return _categories_cache


static func load_by_id(category_id: String) -> WordSearchThemeScript:
	for category: WordSearchThemeScript in load_all():
		if category.category_id == category_id:
			return category
	return null


static func ids() -> Array[String]:
	var result: Array[String] = []
	for category: WordSearchThemeScript in load_all():
		result.append(category.category_id)
	return result


static func invalidate_cache() -> void:
	_categories_cache.clear()
	_cache_loaded = false
