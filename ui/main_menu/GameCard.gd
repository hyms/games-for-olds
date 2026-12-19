extends "res://core/ui/pixel_button.gd"
## Menu card for a minigame; locked cards show padlock + "Próximamente".

@export var game_id: String = ""
@export var card_locked: bool = false

@onready var icon_rect: TextureRect = %Icon
@onready var lock_rect: TextureRect = %LockIcon
@onready var title_label: Label = %Title
@onready var hint_label: Label = %Hint


func _ready() -> void:
	button_role = &"card"
	super._ready()
	_apply_locked_state()


func configure(id: String, title: String, hint: String, icon_texture: Texture2D, locked: bool = false) -> void:
	game_id = id
	card_locked = locked
	if title_label != null:
		title_label.text = title
	if hint_label != null:
		hint_label.text = "Próximamente" if locked else hint
	if icon_rect != null:
		icon_rect.texture = icon_texture
	_apply_locked_state()


func _apply_locked_state() -> void:
	disabled = card_locked
	focus_mode = Control.FOCUS_NONE if card_locked else Control.FOCUS_ALL
	if lock_rect != null:
		lock_rect.visible = card_locked
	tooltip_text = "Próximamente" if card_locked else ("Jugar a " + title_label.text if title_label != null else "")
