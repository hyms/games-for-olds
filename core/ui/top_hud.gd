class_name TopHud
extends PanelContainer
## Reusable minigame header: title, subtitle/difficulty, timer, counter, Back/Pause.

signal back_pressed()
signal pause_pressed()

@onready var title_label: Label = %Title
@onready var subtitle_label: Label = %Subtitle
@onready var time_name_label: Label = %TimeName
@onready var time_label: Label = %TimeLabel
@onready var counter_label: Label = %CounterLabel
@onready var back_button: Button = %BtnBack
@onready var pause_button: Button = %BtnPause
@onready var time_box: PanelContainer = %TimeBox

var _counters_visible: bool = true


func _ready() -> void:
	_connect_button(back_button, _on_back_pressed)
	_connect_button(pause_button, _on_pause_pressed)
	if back_button != null:
		if back_button.accessibility_name.is_empty():
			back_button.accessibility_name = "Atrás"
		if back_button.accessibility_description.is_empty():
			back_button.accessibility_description = "Volver a la pantalla anterior"
	if pause_button != null:
		if pause_button.accessibility_name.is_empty():
			pause_button.accessibility_name = "Pausa"
		if pause_button.accessibility_description.is_empty():
			pause_button.accessibility_description = "Pausar la partida"
	var theme_manager: Node = get_node_or_null("/root/ThemeManager") as Node
	if theme_manager != null and theme_manager.has_signal("text_size_changed"):
		var callback: Callable = Callable(self, "_on_text_size_changed")
		if not theme_manager.is_connected("text_size_changed", callback):
			theme_manager.connect("text_size_changed", callback)
	var size_id: String = "normal"
	if theme_manager != null:
		size_id = str(theme_manager.get("current_text_size"))
	_apply_text_size(size_id)


func _on_text_size_changed(size_id: String) -> void:
	_apply_text_size(size_id)


func _apply_text_size(size_id: String) -> void:
	var title_size: int = 16
	var body_size: int = 20
	var label_size: int = 14
	var counter_size: int = 16
	var action_size: int = 16
	match size_id:
		"large":
			title_size = 18
			body_size = 24
			label_size = 16
			counter_size = 19
			action_size = 18
		"xlarge":
			title_size = 20
			body_size = 28
			label_size = 18
			counter_size = 22
			action_size = 20
	if title_label != null:
		title_label.add_theme_font_size_override(&"font_size", title_size)
	if subtitle_label != null:
		subtitle_label.add_theme_font_size_override(&"font_size", body_size)
	if time_name_label != null:
		time_name_label.add_theme_font_size_override(&"font_size", label_size)
	if time_label != null:
		time_label.add_theme_font_size_override(&"font_size", body_size)
	if counter_label != null:
		counter_label.add_theme_font_size_override(&"font_size", counter_size)
	if back_button != null:
		back_button.add_theme_font_size_override(&"font_size", action_size)
	if pause_button != null:
		pause_button.add_theme_font_size_override(&"font_size", action_size)


func _connect_button(button: Button, callback: Callable) -> void:
	if button == null:
		return
	if not button.pressed.is_connected(callback):
		button.pressed.connect(callback)


func setup(title: String, subtitle: String = "", time_text: String = "00:00", counter_text: String = "") -> void:
	set_title(title)
	set_subtitle(subtitle)
	set_time(time_text)
	set_counter(counter_text)


func set_title(value: String) -> void:
	if title_label != null:
		title_label.text = value
		title_label.accessibility_name = value


func set_subtitle(value: String) -> void:
	if subtitle_label != null:
		subtitle_label.text = value
		subtitle_label.visible = not value.is_empty()
		subtitle_label.accessibility_name = "Dificultad y nivel: %s" % value if not value.is_empty() else ""


func set_time(value: String) -> void:
	if time_label != null:
		time_label.text = value
		time_label.accessibility_name = "Tiempo transcurrido: %s" % value


func set_counter(value: String) -> void:
	if counter_label != null:
		counter_label.text = value
		counter_label.visible = _counters_visible and not value.is_empty()
		counter_label.accessibility_name = "Palabras encontradas: %s" % value if not value.is_empty() else "Palabras encontradas"


func set_counters_visible(value: bool) -> void:
	_counters_visible = value
	if time_box != null:
		time_box.visible = value
	if counter_label != null:
		counter_label.visible = value and not counter_label.text.is_empty()


func _on_back_pressed() -> void:
	back_pressed.emit()


func _on_pause_pressed() -> void:
	pause_pressed.emit()


func set_pause_visible(value: bool) -> void:
	if pause_button != null:
		pause_button.visible = value
