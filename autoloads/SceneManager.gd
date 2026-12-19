extends Node
## Autoload: route-based scene navigation with a reusable transition curtain.

signal scene_changed(to_path: String)
signal scene_changing(from_path: String, to_path: String)

const MAIN_MENU_SCENE: String = "res://ui/main_menu/MainMenu.tscn"

var current_scene_path: String = ""
var save: Node = null
var theme: Node = null
var audio: Node = null

var _curtain_layer: CanvasLayer = null
var _curtain: Panel = null
var _transitioning: bool = false
var _pending_game_config: Dictionary = {}


func _ready() -> void:
	var current: Node = get_tree().current_scene
	if current != null and not current.scene_file_path.is_empty():
		current_scene_path = current.scene_file_path
	save = get_node_or_null("/root/SaveManager") as Node
	theme = get_node_or_null("/root/ThemeManager") as Node
	audio = get_node_or_null("/root/AudioManager") as Node
	_build_curtain()
	print("[SceneManager] servicios core listos: SaveManager, ThemeManager, AudioManager")


func _build_curtain() -> void:
	_curtain_layer = CanvasLayer.new()
	_curtain_layer.name = "TransitionLayer"
	_curtain_layer.layer = 128
	add_child(_curtain_layer)
	_curtain = Panel.new()
	_curtain.name = "TransitionCurtain"
	_curtain.theme_type_variation = &"TransitionCurtain"
	_curtain.mouse_filter = Control.MOUSE_FILTER_STOP
	_curtain.visible = false
	_curtain_layer.add_child(_curtain)
	_curtain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _show_curtain() -> void:
	if _curtain == null or not is_instance_valid(_curtain):
		return
	_curtain.visible = true
	_curtain.mouse_filter = Control.MOUSE_FILTER_STOP


func _hide_curtain() -> void:
	if _curtain == null or not is_instance_valid(_curtain):
		return
	_curtain.visible = false
	_curtain.mouse_filter = Control.MOUSE_FILTER_IGNORE


func go_to(path: String) -> void:
	_run_transition(path, false, null)


func go_to_packed(path: String, packed: PackedScene) -> void:
	if packed == null:
		go_to(path)
		return
	_run_transition(path, true, packed)


func _run_transition(path: String, use_packed: bool, packed: PackedScene, allow_same: bool = false) -> void:
	if path.is_empty():
		push_warning("[SceneManager] Ruta vacía. Ignorando cambio de escena.")
		return
	if current_scene_path == path and not allow_same:
		push_warning("[SceneManager] Ya estás en la misma escena: %s" % path)
		return
	if _transitioning:
		push_warning("[SceneManager] Transición en curso. Ignorando: %s" % path)
		return
	_transitioning = true
	var tree: SceneTree = get_tree()
	var from_path: String = current_scene_path
	_show_curtain()
	scene_changing.emit(from_path, path)
	await tree.process_frame
	var error: Error = OK
	if use_packed and packed != null:
		error = tree.change_scene_to_packed(packed)
	else:
		error = tree.change_scene_to_file(path)
	if error != OK:
		push_error("[SceneManager] Error al cargar escena '%s' (code: %d)" % [path, int(error)])
		_hide_curtain()
		_transitioning = false
		return
	await tree.process_frame
	await tree.process_frame
	current_scene_path = path
	_hide_curtain()
	_transitioning = false
	scene_changed.emit(current_scene_path)


func reload_current() -> void:
	if current_scene_path.is_empty():
		return
	_run_transition(current_scene_path, false, null, true)


func go_to_game(path: String, config: Dictionary) -> void:
	_pending_game_config = config.duplicate(true)
	go_to(path)


func take_pending_game_config() -> Dictionary:
	var config: Dictionary = _pending_game_config.duplicate(true)
	_pending_game_config.clear()
	return config


func go_to_main_menu() -> void:
	go_to(MAIN_MENU_SCENE)
