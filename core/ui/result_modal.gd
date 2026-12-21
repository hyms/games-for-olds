class_name ResultModal
extends Control
## Reusable modal for pause, victory and defeat states.

signal action_selected(id: String)

const PixelButtonScene: PackedScene = preload("res://scenes/ui/components/PixelButton.tscn")

const MODE_PAUSE: String = "pause"
const MODE_VICTORY: String = "victory"
const MODE_DEFEAT: String = "defeat"

@onready var backdrop: Panel = %Backdrop
@onready var card: PanelContainer = %Card
@onready var title_label: Label = %Title
@onready var message_label: Label = %Message
@onready var metrics_box: VBoxContainer = %MetricsBox
@onready var score_label: Label = %ScoreLabel
@onready var time_label: Label = %TimeLabel
@onready var extra_label: Label = %ExtraLabel
@onready var actions_box: VBoxContainer = %ActionsBox

var current_mode: String = MODE_PAUSE


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED


func setup(mode: String, data: Dictionary = {}) -> void:
	current_mode = mode
	# Keep the modal last among siblings so pointer picking reaches its buttons
	# even when the minigame was added after the modal node.
	var parent_node: Node = get_parent()
	if parent_node != null and get_index() != parent_node.get_child_count() - 1:
		parent_node.move_child(self, parent_node.get_child_count() - 1)
	_clear_actions()
	var defaults: Dictionary = _defaults_for(mode)
	var title_text: String = str(data.get("title", defaults.get("title", "")))
	var message_text: String = str(data.get("message", defaults.get("message", "")))
	title_label.text = title_text
	message_label.text = message_text
	message_label.visible = not message_text.is_empty()
	var show_metrics: bool = mode != MODE_PAUSE
	metrics_box.visible = show_metrics
	if show_metrics:
		score_label.text = "Puntaje: %d" % int(data.get("score", 0))
		score_label.visible = data.has("score") or mode == MODE_VICTORY
		time_label.text = "Tiempo: %s" % str(data.get("time", "00:00"))
		time_label.visible = data.has("time") or mode == MODE_VICTORY
		var extra_text: String = str(data.get("extra", ""))
		extra_label.text = extra_text
		extra_label.visible = not extra_text.is_empty()
	var actions: Array = data.get("actions", defaults.get("actions", [])) as Array
	var first_button: Button = null
	for action_value: Variant in actions:
		if action_value is Dictionary:
			var action: Dictionary = action_value as Dictionary
			var button: Button = _make_action_button(action)
			if first_button == null and not button.disabled:
				first_button = button
	visible = true
	if first_button != null:
		first_button.grab_focus.call_deferred()


func close_modal() -> void:
	visible = false


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel") and current_mode == MODE_PAUSE:
		_on_action_pressed("resume")
		get_viewport().set_input_as_handled()


func _clear_actions() -> void:
	if actions_box == null:
		return
	for child: Node in actions_box.get_children():
		actions_box.remove_child(child)
		child.queue_free()


func _make_action_button(action: Dictionary) -> Button:
	var button: Button = PixelButtonScene.instantiate() as Button
	button.name = "Action_%s" % str(action.get("id", "action"))
	button.text = str(action.get("label", "Continuar"))
	button.custom_minimum_size = Vector2(0, 56)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var role: StringName = StringName(str(action.get("role", "secondary")))
	if button.has_method("set_role"):
		button.call("set_role", role)
	var label_text: String = str(action.get("label", "Continuar"))
	var accessibility_name: String = str(action.get("accessibility_name", label_text))
	button.accessibility_name = accessibility_name
	button.tooltip_text = str(action.get("tooltip", label_text))
	if action.has("accessibility_description"):
		button.accessibility_description = str(action.get("accessibility_description", ""))
	button.disabled = bool(action.get("disabled", false))
	var action_id: String = str(action.get("id", "continue"))
	button.pressed.connect(_on_action_pressed.bind(action_id))
	actions_box.add_child(button)
	return button


func _on_action_pressed(action_id: String) -> void:
	action_selected.emit(action_id)


func _defaults_for(mode: String) -> Dictionary:
	match mode:
		MODE_VICTORY:
			return {
				"title": "¡VICTORIA!",
				"message": "¡Has completado el desafío!",
				"actions": [
					{"id": "continue", "label": "Continuar", "role": "primary"},
					{"id": "retry", "label": "Jugar de nuevo", "role": "secondary"},
					{"id": "exit", "label": "Menú principal", "role": "danger"},
				],
			}
		MODE_DEFEAT:
			return {
				"title": "FIN DE LA PARTIDA",
				"message": "Puedes intentarlo de nuevo cuando quieras.",
				"actions": [
					{"id": "retry", "label": "Reintentar", "role": "primary"},
					{"id": "exit", "label": "Salir al menú principal", "role": "danger"},
				],
			}
		_:
			return {
				"title": "PAUSA",
				"message": "La partida está en pausa.",
				"actions": [
					{"id": "resume", "label": "Continuar", "role": "primary"},
					{"id": "restart", "label": "Reiniciar partida", "role": "secondary"},
					{"id": "exit", "label": "Salir al menú principal", "role": "danger"},
				],
			}
