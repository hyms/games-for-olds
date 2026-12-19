extends Node
## Autoload: runtime themes, color data and text size accessibility.

signal text_size_changed(size_id: String)
signal theme_changed(theme_id: String)

const StyleFactoryScript = preload("res://core/theme/style_factory.gd")
const PaletteScript = preload("res://autoloads/Palette.gd")

const SIZE_NORMAL: String = "normal"
const SIZE_LARGE: String = "large"
const SIZE_XLARGE: String = "xlarge"
const FONT_NORMAL: int = 20
const FONT_LARGE: int = 24
const FONT_XLARGE: int = 28

var current_theme: String = "default"
var current_text_size: String = SIZE_NORMAL
var current_theme_data: Dictionary = {}
var _runtime_theme: Theme = null

var current_font_size: int:
	get:
		match current_text_size:
			SIZE_LARGE:
				return FONT_LARGE
			SIZE_XLARGE:
				return FONT_XLARGE
			_:
				return FONT_NORMAL


func _ready() -> void:
	var save: Node = get_node_or_null("/root/SaveManager") as Node
	if save != null:
		var settings_value: Variant = save.get("settings")
		if settings_value is Dictionary:
			var saved_settings: Dictionary = settings_value as Dictionary
			current_theme = str(saved_settings.get("Theme", "default"))
			current_text_size = str(saved_settings.get("TextSize", SIZE_NORMAL))
	current_theme_data = get_theme_data(current_theme)
	apply_runtime_theme(current_theme, "")


func build_theme(theme_id: String = "classic", scope: String = "") -> Theme:
	var factory: RefCounted = StyleFactoryScript.new()
	var result: Variant = factory.call("build_theme", theme_id, scope)
	if result is Theme:
		return result as Theme
	return Theme.new()


func apply_runtime_theme(theme_id: String, scope: String = "") -> void:
	if not is_inside_tree():
		return
	var runtime_theme: Theme = build_theme(theme_id, scope)
	if runtime_theme != null:
		_runtime_theme = runtime_theme
		get_tree().root.theme = runtime_theme


func get_theme_data(theme_id: String) -> Dictionary:
	var resolved_id: String = "classic" if theme_id == "default" or theme_id == "classic" else theme_id
	var dark: bool = resolved_id == "dark_contrast"
	var background: Color = PaletteScript.color_of(&"text_dark") if dark else PaletteScript.color_of(&"fondo")
	var header: Color = PaletteScript.color_of(&"madera_borde", &"word_search") if dark else PaletteScript.color_of(&"placa_header")
	return {
		"theme_id": resolved_id,
		"background_color": background,
		"header_banner_color": header,
		"subheader_banner_color": PaletteScript.color_of(&"tinta"),
		"cell_idle_background_color": PaletteScript.color_of(&"celda", &"word_search"),
		"cell_idle_border_color": PaletteScript.color_of(&"fondo", &"word_search"),
		"cell_idle_text_color": PaletteScript.color_of(&"text_dark"),
		"cell_found_background_color": PaletteScript.color_of(&"acento", &"word_search"),
		"cell_found_text_color": PaletteScript.color_of(&"text_dark"),
		"footer_text_color": PaletteScript.color_of(&"text_dark"),
		"footer_strikethrough_color": PaletteScript.color_of(&"tachado", &"word_search"),
		"celebration_red": PaletteScript.color_of(&"celebration_red"),
		"ws_fondo": PaletteScript.color_of(&"ws_fondo"),
		"ws_madera_borde": PaletteScript.color_of(&"ws_madera_borde"),
		"ws_crema": PaletteScript.color_of(&"ws_crema"),
		"ws_crema_borde": PaletteScript.color_of(&"ws_crema_borde"),
		"ws_crema_suave": PaletteScript.color_of(&"ws_crema_suave"),
		"ws_celda": PaletteScript.color_of(&"ws_celda"),
		"ws_acento": PaletteScript.color_of(&"ws_acento"),
		"ws_encontrado_borde": PaletteScript.color_of(&"ws_encontrado_borde"),
		"ws_celda_aviso": PaletteScript.color_of(&"ws_celda_aviso"),
		"ws_cian_titulo": PaletteScript.color_of(&"ws_cian_titulo"),
		"ws_madera_sombra": PaletteScript.color_of(&"ws_madera_sombra"),
		"ws_tachado": PaletteScript.color_of(&"ws_tachado"),
	}


func set_theme(theme_id: String) -> void:
	if theme_id.is_empty():
		return
	current_theme = theme_id
	current_theme_data = get_theme_data(theme_id)
	apply_runtime_theme(current_theme, "")
	var save: Node = get_node_or_null("/root/SaveManager") as Node
	if save != null:
		var settings_value: Variant = save.get("settings")
		if settings_value is Dictionary:
			var saved_settings: Dictionary = settings_value as Dictionary
			saved_settings["Theme"] = theme_id
			save.call("save_settings")
	theme_changed.emit(current_theme)


func set_text_size(size_id: String) -> void:
	if size_id != SIZE_NORMAL and size_id != SIZE_LARGE and size_id != SIZE_XLARGE:
		return
	current_text_size = size_id
	var save: Node = get_node_or_null("/root/SaveManager") as Node
	if save != null:
		var settings_value: Variant = save.get("settings")
		if settings_value is Dictionary:
			var saved_settings: Dictionary = settings_value as Dictionary
			saved_settings["TextSize"] = size_id
			save.call("save_settings")
	text_size_changed.emit(current_text_size)


func _exit_tree() -> void:
	if is_inside_tree() and get_tree().root.theme == _runtime_theme:
		get_tree().root.theme = null
	_runtime_theme = null
