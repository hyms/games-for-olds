extends Control
## Difficulty selector for Sopa de Letras; built with TopHud + PixelButton.

signal difficulty_selected(level_id: String)

const PixelButtonScene: PackedScene = preload("res://scenes/ui/components/PixelButton.tscn")
const GAME_HOST_SCENE: String = "res://scenes/game/GameHost.tscn"
const LEVELS: Array[Dictionary] = [
	{"id": "facil", "name": "Fácil", "detail": "8 × 8 · 5 palabras"},
	{"id": "medio", "name": "Medio", "detail": "10 × 10 · 8 palabras"},
	{"id": "dificil", "name": "Difícil", "detail": "12 × 12 · 12 palabras"},
	{"id": "maestro", "name": "Maestro", "detail": "15 × 15 · 20 palabras"},
]

@onready var hud: PanelContainer = %TopHud
@onready var levels_box: VBoxContainer = %Levels
@onready var status_label: Label = %StatusLabel

var selected_level_id: String = "facil"


func _ready() -> void:
	if hud != null:
		hud.call("setup", "SOPA DE LETRAS", "ELIGE LA DIFICULTAD")
		hud.call("set_counters_visible", false)
		hud.call("set_pause_visible", false)
		hud.back_pressed.connect(_on_back_pressed)
	_build_levels()


func _build_levels() -> void:
	for child: Node in levels_box.get_children():
		levels_box.remove_child(child)
		child.queue_free()
	for level: Dictionary in LEVELS:
		var button: Button = PixelButtonScene.instantiate() as Button
		var level_id: String = str(level.get("id", "facil"))
		button.name = "Btn_%s" % level_id
		button.text = "%s\n%s" % [str(level.get("name", "")), str(level.get("detail", ""))]
		button.custom_minimum_size = Vector2(0, 68)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if button.has_method("set_role"):
			button.call("set_role", &"primary" if level_id == selected_level_id else &"PixelButton")
		button.pressed.connect(_on_level_pressed.bind(level_id))
		levels_box.add_child(button)


func _on_level_pressed(level_id: String) -> void:
	selected_level_id = level_id
	difficulty_selected.emit(level_id)
	_refresh_roles()
	status_label.text = "Dificultad seleccionada: %s" % _level_name(level_id)
	var scene_manager: Node = get_node_or_null("/root/SceneManager") as Node
	if scene_manager != null and scene_manager.has_method("go_to_game"):
		scene_manager.call("go_to_game", GAME_HOST_SCENE, {
			"game_id": "word_search",
			"level_id": level_id,
			"difficulty_id": level_id,
			"seed": -1,
		})


func _level_name(level_id: String) -> String:
	for level: Dictionary in LEVELS:
		if str(level.get("id", "")) == level_id:
			return str(level.get("name", ""))
	return ""


func _refresh_roles() -> void:
	for level: Dictionary in LEVELS:
		var level_id: String = str(level.get("id", ""))
		var button: Button = levels_box.get_node_or_null("Btn_%s" % level_id) as Button
		if button != null and button.has_method("set_role"):
			button.call("set_role", &"primary" if level_id == selected_level_id else &"PixelButton")


func _on_back_pressed() -> void:
	var scene_manager: Node = get_node_or_null("/root/SceneManager") as Node
	if scene_manager != null:
		scene_manager.call("go_to_main_menu")
