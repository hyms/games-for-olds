extends Control
## Stats screen: per-game cards, reset confirmation through ResultModal.

const GAME_NAMES: Dictionary = {
	"word_search": "Sopa de Letras",
	"tangram": "Tangram / Puzles",
	"blocks": "Lógica de Bloques",
}

@onready var hud: PanelContainer = %TopHud
@onready var stats_list: VBoxContainer = %StatsList
@onready var btn_reset: Button = %BtnReset
@onready var result_modal: Control = %ResultModal


func _ready() -> void:
	if hud != null:
		hud.call("setup", "ESTADÍSTICAS", "TU PROGRESO")
		hud.call("set_counters_visible", false)
		hud.call("set_pause_visible", false)
		hud.connect("back_pressed", Callable(self, "_on_back_pressed"))
	btn_reset.pressed.connect(_on_reset_pressed)
	result_modal.connect("action_selected", Callable(self, "_on_modal_action"))
	refresh_stats()


func refresh_stats() -> void:
	for child: Node in stats_list.get_children():
		stats_list.remove_child(child)
		child.queue_free()
	var save: Node = get_node_or_null("/root/SaveManager") as Node
	for game_id: String in ["word_search", "tangram", "blocks"]:
		var stats: Dictionary = {}
		if save != null:
			stats = save.call("get_stats", game_id) as Dictionary
		stats_list.add_child(_make_card(game_id, stats))


func _make_card(game_id: String, stats: Dictionary) -> PanelContainer:
	var card: PanelContainer = PanelContainer.new()
	card.theme_type_variation = &"WarmCard"
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var box: VBoxContainer = VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var title: Label = Label.new()
	title.theme_type_variation = &"CardTitle"
	title.text = str(GAME_NAMES.get(game_id, game_id))
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(title)
	box.add_child(_line("Nivel actual: %s" % _level_name(str(stats.get("CurrentLevelId", "facil")))))
	box.add_child(_line("Partidas: %d · Victorias: %d" % [int(stats.get("Plays", 0)), int(stats.get("Wins", 0))]))
	box.add_child(_line("Mejor tiempo: %s" % _format_time(stats.get("BestTimeSeconds"))))
	box.add_child(_line("Mejor puntaje: %d" % int(stats.get("BestScore", 0))))
	card.add_child(box)
	return card


func _line(text: String) -> Label:
	var label: Label = Label.new()
	label.theme_type_variation = &"StatsValue"
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label


func _level_name(level_id: String) -> String:
	match level_id:
		"medio": return "Medio"
		"dificil": return "Difícil"
		"maestro": return "Maestro"
		_: return "Fácil"


func _format_time(value: Variant) -> String:
	if value == null:
		return "--:--"
	var total: int = maxi(0, int(round(float(value))))
	return "%02d:%02d" % [total / 60, total % 60]


func _on_reset_pressed() -> void:
	result_modal.call("setup", "pause", {
		"title": "¿REINICIAR?",
		"message": "Se borrarán todas las estadísticas guardadas.",
		"actions": [
			{"id": "confirm_reset", "label": "Sí, reiniciar", "role": "danger"},
			{"id": "cancel", "label": "Cancelar", "role": "primary"},
		],
	})


func _on_modal_action(action_id: String) -> void:
	if action_id == "confirm_reset":
		var save: Node = get_node_or_null("/root/SaveManager") as Node
		if save != null:
			save.call("reset_stats")
		refresh_stats()
	result_modal.call("close_modal")


func _on_back_pressed() -> void:
	var scene_manager: Node = get_node_or_null("/root/SceneManager") as Node
	if scene_manager != null:
		scene_manager.call("go_to_main_menu")
