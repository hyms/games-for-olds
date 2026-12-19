extends Node
## Autoload: route-based scene navigation and shared service lookup.

signal scene_changed(to_path: String)
signal scene_changing(from_path: String, to_path: String)

const MAIN_MENU_SCENE: String = "res://ui/main_menu/MainMenu.tscn"

var current_scene_path: String = ""
var save: Node = null
var theme: Node = null
var audio: Node = null


func _ready() -> void:
	var current: Node = get_tree().current_scene
	if current != null and not current.scene_file_path.is_empty():
		current_scene_path = current.scene_file_path
	save = get_node_or_null("/root/SaveManager") as Node
	theme = get_node_or_null("/root/ThemeManager") as Node
	audio = get_node_or_null("/root/AudioManager") as Node
	print("[SceneManager] servicios core listos: SaveManager, ThemeManager, AudioManager")


func go_to(path: String) -> void:
	if path.is_empty():
		push_warning("[SceneManager] Ruta vacía. Ignorando cambio de escena.")
		return
	if current_scene_path == path:
		push_warning("[SceneManager] Ya estás en la misma escena: %s" % path)
		return
	var tree: SceneTree = get_tree()
	scene_changing.emit(current_scene_path, path)
	await tree.process_frame
	var error: Error = tree.change_scene_to_file(path)
	if error != OK:
		push_error("[SceneManager] Error al cargar escena '%s' (code: %d)" % [path, int(error)])
		return
	current_scene_path = path
	scene_changed.emit(current_scene_path)


func reload_current() -> void:
	if current_scene_path.is_empty():
		return
	go_to(current_scene_path)


func go_to_main_menu() -> void:
	go_to(MAIN_MENU_SCENE)
