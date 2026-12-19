extends Control
## Settings screen: text size, color theme, audio/music, persisted via SaveManager.

@onready var hud: PanelContainer = %TopHud
@onready var btn_normal: Button = %BtnNormal
@onready var btn_large: Button = %BtnLarge
@onready var btn_xlarge: Button = %BtnXLarge
@onready var btn_theme_classic: Button = %BtnThemeClassic
@onready var btn_theme_dark: Button = %BtnThemeDark
@onready var btn_audio: Button = %BtnAudio
@onready var btn_music: Button = %BtnMusic
@onready var btn_back: Button = %BtnBack
@onready var status_label: Label = %StatusLabel

var _theme_manager: Node = null
var _save_manager: Node = null


func _ready() -> void:
	_theme_manager = get_node_or_null("/root/ThemeManager") as Node
	_save_manager = get_node_or_null("/root/SaveManager") as Node
	if hud != null:
		hud.call("setup", "AJUSTES", "ACCESIBILIDAD")
		hud.call("set_counters_visible", false)
		hud.call("set_pause_visible", false)
		if hud.has_signal("back_pressed"):
			hud.connect("back_pressed", Callable(self, "_on_back_pressed"))
	btn_normal.pressed.connect(_set_text_size.bind("normal"))
	btn_large.pressed.connect(_set_text_size.bind("large"))
	btn_xlarge.pressed.connect(_set_text_size.bind("xlarge"))
	btn_theme_classic.pressed.connect(_set_theme.bind("default"))
	btn_theme_dark.pressed.connect(_set_theme.bind("dark_contrast"))
	btn_audio.pressed.connect(_toggle_audio)
	btn_music.pressed.connect(_toggle_music)
	btn_back.pressed.connect(_on_back_pressed)
	_refresh()


func _settings() -> Dictionary:
	if _save_manager == null:
		return {}
	var value: Variant = _save_manager.get("settings")
	if value is Dictionary:
		return value as Dictionary
	return {}


func _set_text_size(size_id: String) -> void:
	if _theme_manager != null:
		_theme_manager.call("set_text_size", size_id)
	_refresh()
	_flash("Tamaño de texto actualizado.")


func _set_theme(theme_id: String) -> void:
	if _theme_manager != null:
		_theme_manager.call("set_theme", theme_id)
	_refresh()
	_flash("Tema de color actualizado.")


func _toggle_audio() -> void:
	var settings: Dictionary = _settings()
	settings["AudioEnabled"] = not bool(settings.get("AudioEnabled", true))
	_save()
	var audio: Node = get_node_or_null("/root/AudioManager") as Node
	if audio != null:
		audio.call("set_muted", not bool(settings.get("AudioEnabled", true)))
	_refresh()
	_flash("Sonidos actualizados.")


func _toggle_music() -> void:
	var settings: Dictionary = _settings()
	var music_on: bool = not bool(settings.get("MusicEnabled", true))
	settings["MusicEnabled"] = music_on
	_save()
	var audio: Node = get_node_or_null("/root/AudioManager") as Node
	if audio != null:
		audio.call("set_music_enabled", music_on)
	_refresh()
	_flash("Música actualizada.")


func _save() -> void:
	if _save_manager != null:
		_save_manager.call("save_settings")


func _refresh() -> void:
	var settings: Dictionary = _settings()
	var text_size: String = str(settings.get("TextSize", "normal"))
	var theme_id: String = str(settings.get("Theme", "default"))
	var audio_on: bool = bool(settings.get("AudioEnabled", true))
	var music_on: bool = bool(settings.get("MusicEnabled", true))
	_set_selected(btn_normal, text_size == "normal")
	_set_selected(btn_large, text_size == "large")
	_set_selected(btn_xlarge, text_size == "xlarge")
	_set_selected(btn_theme_classic, theme_id != "dark_contrast")
	_set_selected(btn_theme_dark, theme_id == "dark_contrast")
	btn_audio.text = "Sonidos: %s" % ("Sí" if audio_on else "No")
	btn_music.text = "Música: %s" % ("Sí" if music_on else "No")


func _set_selected(button: Button, selected: bool) -> void:
	if button == null:
		return
	if button.has_method("set_role"):
		button.call("set_role", &"primary" if selected else &"PixelButton")


func _flash(message: String) -> void:
	if status_label != null:
		status_label.text = message


func _on_back_pressed() -> void:
	var scene_manager: Node = get_node_or_null("/root/SceneManager") as Node
	if scene_manager != null:
		scene_manager.call("go_to_main_menu")
