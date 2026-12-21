class_name PixelButton
extends Button
## Single reusable pixel-art button shared by every screen.

const MIN_TOUCH_SIZE: Vector2 = Vector2(56, 56)

@export var button_role: StringName = &"PixelButton"


func _enter_tree() -> void:
	apply_minimum_size()


func _ready() -> void:
	apply_minimum_size()
	if not is_in_group(&"touchable"):
		add_to_group(&"touchable")
	if not is_in_group(&"ui_focusable"):
		add_to_group(&"ui_focusable")
	set_role(button_role)


func apply_minimum_size() -> void:
	custom_minimum_size = Vector2(
		maxf(custom_minimum_size.x, MIN_TOUCH_SIZE.x),
		maxf(custom_minimum_size.y, MIN_TOUCH_SIZE.y)
	)


func set_role(role: StringName) -> void:
	button_role = role
	if role == &"" or role == &"PixelButton" or role == &"secondary" or role == &"PixelButtonSecondary":
		theme_type_variation = &"PixelButton"
	elif role == &"primary" or role == &"PixelButtonPrimary":
		theme_type_variation = &"PixelButtonPrimary"
	elif role == &"danger" or role == &"PixelButtonDanger":
		theme_type_variation = &"PixelButtonDanger"
	elif role == &"card" or role == &"GameCard":
		theme_type_variation = &"GameCard"
	else:
		theme_type_variation = role


func set_icon_texture(texture: Texture2D, alignment: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> void:
	icon = texture
	expand_icon = false
	icon_alignment = alignment
