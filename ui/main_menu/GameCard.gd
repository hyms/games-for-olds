extends "res://core/ui/pixel_button.gd"
## Menu card for a minigame; locked cards show padlock + "Próximamente".

const PaletteScript = preload("res://autoloads/Palette.gd")

@export var game_id: String = ""
@export var card_locked: bool = false

@onready var icon_rect: TextureRect = %Icon
@onready var lock_rect: TextureRect = %LockIcon
@onready var preview: Control = %Preview
@onready var action_panel: PanelContainer = %ActionPanel
@onready var title_label: Label = %Title
@onready var hint_label: Label = %Hint


func _ready() -> void:
	button_role = &"card"
	super._ready()
	var icon_tint: Color = PaletteScript.color_of(&"ws_submenu_texto_claro", &"word_search")
	if icon_rect != null:
		icon_rect.modulate = icon_tint
	if lock_rect != null:
		lock_rect.modulate = icon_tint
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
		icon_rect.modulate = PaletteScript.color_of(&"ws_submenu_texto_claro", &"word_search")
	_apply_locked_state()


func _apply_locked_state() -> void:
	disabled = card_locked
	focus_mode = Control.FOCUS_NONE if card_locked else Control.FOCUS_ALL
	if icon_rect != null:
		icon_rect.visible = card_locked
	if lock_rect != null:
		lock_rect.visible = card_locked
	if preview != null:
		preview.visible = not card_locked
	if action_panel != null:
		action_panel.visible = not card_locked
	if hint_label != null:
		hint_label.visible = card_locked
	tooltip_text = "Próximamente" if card_locked else ("Jugar a " + title_label.text if title_label != null else "")
