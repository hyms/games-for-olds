class_name TopHud
extends PanelContainer
## Reusable minigame header: title, subtitle/difficulty, timer, counter, Back/Pause.

signal back_pressed()
signal pause_pressed()

@onready var title_label: Label = %Title
@onready var subtitle_label: Label = %Subtitle
@onready var time_label: Label = %TimeLabel
@onready var counter_label: Label = %CounterLabel
@onready var back_button: Button = %BtnBack
@onready var pause_button: Button = %BtnPause
@onready var time_box: PanelContainer = %TimeBox


func _ready() -> void:
	_connect_button(back_button, _on_back_pressed)
	_connect_button(pause_button, _on_pause_pressed)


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


func set_subtitle(value: String) -> void:
	if subtitle_label != null:
		subtitle_label.text = value
		subtitle_label.visible = not value.is_empty()


func set_time(value: String) -> void:
	if time_label != null:
		time_label.text = value


func set_counter(value: String) -> void:
	if counter_label != null:
		counter_label.text = value
		counter_label.visible = not value.is_empty()


func set_counters_visible(value: bool) -> void:
	if time_box != null:
		time_box.visible = value


func _on_back_pressed() -> void:
	back_pressed.emit()


func _on_pause_pressed() -> void:
	pause_pressed.emit()


func set_pause_visible(value: bool) -> void:
	if pause_button != null:
		pause_button.visible = value
