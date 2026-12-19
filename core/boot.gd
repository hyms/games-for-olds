extends Control
## Startup screen: threaded preload of MainMenu with progress and transition.

const MAIN_MENU_PATH: String = "res://ui/main_menu/MainMenu.tscn"

@onready var progress_bar: ProgressBar = %ProgressBar
@onready var status_label: Label = %StatusLabel

var _loading: bool = false
var _finished: bool = false


func _ready() -> void:
	_loading = true
	progress_bar.value = 0.0
	status_label.text = "Cargando..."
	var error: Error = ResourceLoader.load_threaded_request(MAIN_MENU_PATH, "PackedScene", false)
	if error != OK:
		_loading = false
		_finished = true
		push_warning("[Boot] no se pudo iniciar la carga diferida; usando ruta directa")
		_finish_with_scene_manager()


func _process(_delta: float) -> void:
	if not _loading or _finished:
		return
	var progress: Array = []
	var status: ResourceLoader.ThreadLoadStatus = ResourceLoader.load_threaded_get_status(MAIN_MENU_PATH, progress)
	if not progress.is_empty():
		progress_bar.value = clampf(float(progress[0]) * 100.0, 0.0, 100.0)
	if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		return
	if status == ResourceLoader.THREAD_LOAD_LOADED:
		_finished = true
		_loading = false
		progress_bar.value = 100.0
		status_label.text = "Listo"
		var packed: PackedScene = ResourceLoader.load_threaded_get(MAIN_MENU_PATH) as PackedScene
		var scene_manager: Node = get_node_or_null("/root/SceneManager") as Node
		if scene_manager != null and packed != null:
			scene_manager.call("go_to_packed", MAIN_MENU_PATH, packed)
		elif packed != null:
			get_tree().change_scene_to_packed(packed)
		return
	_finished = true
	_loading = false
	push_warning("[Boot] carga diferida fallida; usando ruta directa")
	_finish_with_scene_manager()


func _finish_with_scene_manager() -> void:
	var scene_manager: Node = get_node_or_null("/root/SceneManager") as Node
	if scene_manager != null:
		scene_manager.call("go_to", MAIN_MENU_PATH)
	else:
		get_tree().change_scene_to_file(MAIN_MENU_PATH)


func _exit_tree() -> void:
	if _loading and not _finished:
		ResourceLoader.load_threaded_get(MAIN_MENU_PATH)
		_loading = false
		_finished = true
