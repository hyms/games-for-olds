class_name GameHost
extends Control
## Container for one minigame session: entry, real tree pause, persistence,
## ResultModal victory/defeat flow, retry and clean return to navigation.

const MinigameBaseScript = preload("res://core/minigame_base.gd")
const ResultModalScene: PackedScene = preload("res://scenes/ui/components/ResultModal.tscn")
const WordSearchMainScene: PackedScene = preload("res://minigames/word_search/WordSearchMain.tscn")
const MAIN_MENU_SCENE: String = "res://ui/main_menu/MainMenu.tscn"
const DIFFICULTY_SCENE: String = "res://ui/difficulty_selector/DifficultySelector.tscn"
const MAX_HINTS: int = 3

var minigame: MinigameBaseScript = null
var result_modal: Control = null
var current_config: Dictionary = {}
var is_paused: bool = false
var is_finished: bool = false
var _leaving: bool = false
var _pending_config: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_modal()
	if not _pending_config.is_empty():
		start_with_config(_pending_config)
		_pending_config = {}
	else:
		var scene_manager: Node = get_node_or_null("/root/SceneManager") as Node
		var incoming: Dictionary = {}
		if scene_manager != null and scene_manager.has_method("take_pending_game_config"):
			incoming = scene_manager.call("take_pending_game_config") as Dictionary
		if incoming.is_empty():
			incoming = {"game_id": "word_search", "level_id": "facil", "difficulty_id": "facil", "seed": -1}
		start_with_config(incoming)


func configure(config: Dictionary) -> void:
	_pending_config = config.duplicate(true)
	if is_inside_tree() and minigame == null:
		start_with_config(_pending_config)
		_pending_config = {}


func start_with_config(config: Dictionary) -> void:
	_ensure_modal()
	_leaving = false
	current_config = config.duplicate(true)
	_spawn_minigame()


func _ensure_modal() -> void:
	if result_modal != null and is_instance_valid(result_modal):
		return
	result_modal = ResultModalScene.instantiate() as Control
	if result_modal != null:
		result_modal.name = "ResultModal"
		result_modal.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
		add_child(result_modal)
		if result_modal.has_signal("action_selected"):
			result_modal.connect("action_selected", _on_modal_action)


func _spawn_minigame() -> void:
	_clear_minigame()
	is_paused = false
	is_finished = false
	if result_modal != null:
		result_modal.call("close_modal")
	var game_id: String = str(current_config.get("game_id", "word_search"))
	var packed: PackedScene = _scene_for(game_id)
	if packed == null:
		push_error("[GameHost] minijuego desconocido: %s" % game_id)
		return
	var instance: Node = packed.instantiate()
	minigame = instance as MinigameBaseScript
	if minigame == null:
		instance.queue_free()
		push_error("[GameHost] la escena de %s no extiende MinigameBase" % game_id)
		return
	minigame.process_mode = Node.PROCESS_MODE_PAUSABLE
	minigame.name = "Minigame"
	add_child(minigame)
	minigame.finished.connect(_on_finished)
	minigame.paused_requested.connect(_on_paused_requested)
	if minigame.has_signal("back_requested"):
		minigame.connect("back_requested", _on_back_requested)
	minigame.setup(current_config)
	minigame.start_game()


func _scene_for(game_id: String) -> PackedScene:
	if game_id == "word_search":
		return WordSearchMainScene
	return null


func _on_paused_requested() -> void:
	if is_paused or is_finished or _leaving:
		return
	is_paused = true
	var tree: SceneTree = get_tree()
	if tree != null:
		tree.paused = true
	if minigame != null:
		minigame.set_paused(true)
	_show_pause_modal()


func _show_pause_modal() -> void:
	if result_modal == null:
		return
	result_modal.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	var message: String = "La partida está en pausa."
	if minigame != null and minigame.has_method("get_pause_message"):
		message = str(minigame.call("get_pause_message"))
	var hints_left: int = MAX_HINTS
	if minigame != null and minigame.has_method("get_hints_remaining"):
		hints_left = int(minigame.call("get_hints_remaining"))
	var hint_label: String = "Pista (%d)" % hints_left if hints_left > 0 else "Sin pistas"
	if minigame != null and minigame.has_method("get_hint_label"):
		hint_label = str(minigame.call("get_hint_label"))
	var hint_description: String = (
		"Resalta una palabra pendiente durante 3 segundos. Quedan %d pistas." % hints_left
		if hints_left > 0
		else "No quedan pistas."
	)
	result_modal.call("setup", "pause", {
		"title": "PAUSA",
		"message": message,
		"actions": [
			{"id": "resume", "label": "Continuar", "role": "primary"},
			{
				"id": "hint",
				"label": hint_label,
				"role": "secondary",
				"disabled": hints_left <= 0,
				"accessibility_description": hint_description,
			},
			{"id": "restart", "label": "Reiniciar partida", "role": "secondary"},
			{"id": "exit", "label": "Salir al menú principal", "role": "danger"},
		],
	})


func _resume_pause() -> void:
	if result_modal != null:
		result_modal.call("close_modal")
	if minigame != null:
		minigame.set_paused(false)
	var tree: SceneTree = get_tree()
	if tree != null:
		tree.paused = false
	is_paused = false


func _on_modal_action(action_id: String) -> void:
	if action_id == "resume":
		_resume_pause()
	elif action_id == "hint":
		if is_paused:
			_resume_pause()
		if minigame != null and minigame.has_method("use_hint"):
			minigame.call("use_hint")
	elif action_id == "restart" or action_id == "retry":
		if is_paused:
			_resume_pause()
		_spawn_minigame()
	elif action_id == "exit" or action_id == "continue":
		_exit_to(MAIN_MENU_SCENE)


func _on_back_requested() -> void:
	if _leaving:
		return
	_exit_to(DIFFICULTY_SCENE)


func _on_finished(result: Dictionary) -> void:
	if is_finished or _leaving:
		return
	if not _is_valid_result(result):
		push_error("[GameHost] resultado inválido")
		return
	is_finished = true
	if is_paused:
		_resume_pause()
	var game_id: String = str(result.get("game_id", ""))
	var level_id: String = str(result.get("level_id", ""))
	var won: bool = bool(result.get("won", false))
	var time_seconds: float = float(result.get("time_seconds", 0.0))
	var score: int = int(result.get("score", 0))
	_persist_result(game_id, level_id, won, time_seconds, score)
	_show_result_modal(result, won, time_seconds, score)


func _is_valid_result(result: Dictionary) -> bool:
	if not result.has("game_id") or not result.has("level_id"):
		return false
	if not result.has("won") or not result.has("time_seconds") or not result.has("score"):
		return false
	if str(result.get("game_id", "")).is_empty() or str(result.get("level_id", "")).is_empty():
		return false
	if typeof(result.get("won")) != TYPE_BOOL:
		return false
	var time_value: Variant = result.get("time_seconds")
	if typeof(time_value) != TYPE_FLOAT and typeof(time_value) != TYPE_INT:
		return false
	var score_value: Variant = result.get("score")
	if typeof(score_value) != TYPE_INT and typeof(score_value) != TYPE_FLOAT:
		return false
	return true


func _persist_result(game_id: String, level_id: String, won: bool, time_seconds: float, score: int) -> void:
	var save_manager: Node = get_node_or_null("/root/SaveManager") as Node
	if save_manager == null:
		return
	save_manager.call("register_result", game_id, level_id, won, time_seconds, score)
	if save_manager.has_method("save_to_file"):
		save_manager.call("save_to_file")


func _show_result_modal(result: Dictionary, won: bool, time_seconds: float, score: int) -> void:
	if result_modal == null:
		return
	result_modal.process_mode = Node.PROCESS_MODE_ALWAYS
	var time_text: String = _format_time(int(ceil(maxf(0.0, time_seconds))))
	var extra: String = ""
	var save_manager: Node = get_node_or_null("/root/SaveManager") as Node
	if save_manager != null and save_manager.has_method("get_stats"):
		var stats: Dictionary = save_manager.call("get_stats", str(result.get("game_id", "word_search"))) as Dictionary
		var wins: int = int(stats.get("Wins", 0))
		var current_level: String = str(stats.get("CurrentLevelId", ""))
		extra = "Victorias: %d / 20 · Nivel actual: %s" % [wins, current_level.to_upper()]
	if won:
		result_modal.call("setup", "victory", {
			"title": "FELICIDADES",
			"message": "¡Has completado la sopa de letras!",
			"score": score,
			"time": time_text,
			"extra": extra,
			"actions": [
				{"id": "continue", "label": "Continuar", "role": "primary"},
				{"id": "retry", "label": "Jugar de nuevo", "role": "secondary"},
				{"id": "exit", "label": "Menú principal", "role": "danger"},
			],
		})
	else:
		result_modal.call("setup", "defeat", {
			"title": "FIN DE LA PARTIDA",
			"message": "Puedes intentarlo de nuevo cuando quieras.",
			"score": score,
			"time": time_text,
			"extra": extra,
			"actions": [
				{"id": "retry", "label": "Reintentar", "role": "primary"},
				{"id": "exit", "label": "Salir al menú principal", "role": "danger"},
			],
		})


func _format_time(total_seconds: int) -> String:
	var safe: int = maxi(0, total_seconds)
	return "%02d:%02d" % [safe / 60, safe % 60]


func _exit_to(path: String) -> void:
	if _leaving:
		return
	_leaving = true
	_cleanup_session()
	var tree: SceneTree = get_tree()
	var scene_manager: Node = get_node_or_null("/root/SceneManager") as Node
	if scene_manager != null and scene_manager.has_method("go_to"):
		scene_manager.call("go_to", path)
	elif tree != null:
		tree.call_deferred("change_scene_to_file", path)


func _cleanup_session() -> void:
	var tree: SceneTree = get_tree()
	if tree != null:
		tree.paused = false
	is_paused = false
	if result_modal != null:
		result_modal.call("close_modal")
	_clear_minigame()
	current_config.clear()


func _clear_minigame() -> void:
	if minigame != null and is_instance_valid(minigame):
		if minigame.finished.is_connected(_on_finished):
			minigame.finished.disconnect(_on_finished)
		if minigame.paused_requested.is_connected(_on_paused_requested):
			minigame.paused_requested.disconnect(_on_paused_requested)
		if minigame.has_signal("back_requested") and minigame.is_connected("back_requested", _on_back_requested):
			minigame.disconnect("back_requested", _on_back_requested)
		if minigame.get_parent() != null:
			minigame.get_parent().remove_child(minigame)
		minigame.queue_free()
	minigame = null


func _exit_tree() -> void:
	if is_inside_tree():
		var tree: SceneTree = get_tree()
		if tree != null:
			tree.paused = false
	if result_modal != null and is_instance_valid(result_modal) and result_modal.has_signal("action_selected"):
		if result_modal.is_connected("action_selected", _on_modal_action):
			result_modal.disconnect("action_selected", _on_modal_action)
