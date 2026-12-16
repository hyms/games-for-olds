extends RefCounted
## Pixel-art style factory: builds StyleBoxFlat and runtime Theme from Palette tokens.
## No color literals allowed here (only autoloads/Palette.gd owns them).

const PaletteScript = preload("res://autoloads/Palette.gd")

const RADIUS: int = 0
const BORDER_WIDTH: int = 2
const PRESS_SHIFT: int = 2
const CORNER_DETAIL: int = 2

static func _c(token: StringName, scope: StringName = &"") -> Color:
	return PaletteScript.color_of(token, scope)

static func make_box(bg_token: StringName, border_token: StringName, border_width: int = BORDER_WIDTH, radius: int = RADIUS, shadow: bool = true, scope: StringName = &"") -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = PaletteScript.opaque(_c(bg_token, scope))
	box.border_color = PaletteScript.opaque(_c(border_token, scope))
	box.anti_aliasing = false
	box.corner_detail = CORNER_DETAIL
	box.set_border_width_all(border_width)
	box.set_corner_radius_all(radius)
	if shadow:
		box.shadow_size = 2
		box.shadow_color = PaletteScript.opaque(_c(&"sombra", scope))
		box.shadow_offset = Vector2(2, 2)
	return box

static func plate(scope: StringName = &"word_search") -> StyleBoxFlat:
	var box := make_box(&"crema_suave", &"madera_borde", 2, RADIUS, true, scope)
	box.content_margin_left = 12.0
	box.content_margin_right = 12.0
	box.content_margin_top = 4.0
	box.content_margin_bottom = 4.0
	return box

static func word_search_title_panel() -> StyleBoxFlat:
	var box := make_box(&"ws_fondo", &"ws_madera_borde", 2, RADIUS, false)
	box.content_margin_left = 16.0
	box.content_margin_right = 16.0
	box.content_margin_top = 10.0
	box.content_margin_bottom = 10.0
	return box

static func title_panel(scope: StringName = &"") -> StyleBoxFlat:
	var box := make_box(&"placa_header", &"borde", 2, RADIUS, false, scope)
	box.border_width_top = 1
	box.shadow_size = 2
	box.shadow_color = PaletteScript.opaque(_c(&"tinta", scope))
	box.shadow_offset = Vector2(2, 2)
	box.content_margin_left = 16.0
	box.content_margin_right = 16.0
	box.content_margin_top = 10.0
	box.content_margin_bottom = 10.0
	return box

static func subtitle_panel(scope: StringName = &"") -> StyleBoxFlat:
	var box := make_box(&"cream_yellow", &"ws_crema_borde", 2, RADIUS, false, scope)
	box.corner_detail = 1
	box.content_margin_left = 18.0
	box.content_margin_right = 18.0
	box.content_margin_top = 2.0
	box.content_margin_bottom = 2.0
	return box

static func board_frame() -> StyleBoxFlat:
	var box := make_box(&"ws_fondo", &"ws_madera_borde", 3, RADIUS, false)
	box.content_margin_left = 10.0
	box.content_margin_right = 10.0
	box.content_margin_top = 10.0
	box.content_margin_bottom = 10.0
	return box

static func word_panel() -> StyleBoxFlat:
	var box := make_box(&"ws_crema_suave", &"ws_madera_borde", 3, RADIUS, true)
	box.content_margin_left = 16.0
	box.content_margin_right = 16.0
	box.content_margin_top = 12.0
	box.content_margin_bottom = 12.0
	return box

static func modal_backdrop() -> StyleBoxFlat:
	return make_box(&"text_dark", &"borde", 0, 0, false)

static func modal_card() -> StyleBoxFlat:
	var box := make_box(&"placa", &"tinta", 2, RADIUS, true)
	box.content_margin_left = 18.0
	box.content_margin_right = 18.0
	box.content_margin_top = 16.0
	box.content_margin_bottom = 16.0
	return box

static func pill(scope: StringName = &"") -> StyleBoxFlat:
	return make_box(&"arena", &"borde", 2, 999, false, scope)

static func button_state_style(state: StringName, scope: StringName = &"", variant: StringName = &"menu") -> StyleBoxFlat:
	var font_size: int = 20 if variant == &"menu" else 11
	var margin_x: int = 16 if variant == &"menu" else 14
	var margin_y: int = 12
	var radius: int = 4 if variant != &"hud" else 8
	var ws: bool = scope == &"word_search"
	var fill_token: StringName = &"ws_fondo" if ws else &"placa_header"
	if state == &"hover":
		fill_token = &"ws_crema_suave" if ws else &"tinta"
	elif state == &"pressed":
		fill_token = &"ws_madera_borde" if ws else &"ws_tachado"
	elif state == &"disabled":
		fill_token = &"ws_crema" if ws else &"arena"
	elif state == &"focus":
		fill_token = &"placa_header" if not ws else &"ws_fondo"
	var box := make_box(fill_token, &"ws_madera_borde" if ws else &"tinta", BORDER_WIDTH, radius, false, scope)
	box.draw_center = state != &"focus"
	if state == &"focus":
		box.border_width_left = 3
		box.border_width_top = 3
		box.border_width_right = 3
		box.border_width_bottom = 3
	box.content_margin_left = float(margin_x)
	box.content_margin_right = float(margin_x)
	box.content_margin_top = float(margin_y + (PRESS_SHIFT if state == &"pressed" else 0))
	box.content_margin_bottom = float(margin_y - (PRESS_SHIFT if state == &"pressed" else 0))
	if state == &"disabled":
		box.border_width_top = 1
	box.set_meta(&"font_size", font_size)
	box.set_meta(&"non_color_cue", StringName("border_width") if state == &"focus" else StringName("press_shift") if state == &"pressed" else StringName("flat") if state == &"disabled" else StringName("relief"))
	return box

static func cell_state_style(state: StringName) -> StyleBoxFlat:
	var fill: Color
	var border: Color
	var width: int = BORDER_WIDTH
	match state:
		&"pressed":
			fill = PaletteScript.color_of(&"celda").darkened(0.08)
			border = PaletteScript.color_of(&"arena")
		&"selected", &"found":
			fill = PaletteScript.color_of(&"ws_acento")
			border = PaletteScript.color_of(&"ws_encontrado_borde")
		&"hint":
			fill = PaletteScript.color_of(&"pista_acento")
			border = PaletteScript.color_of(&"pista_borde")
			width = 3
		_:
			fill = PaletteScript.color_of(&"ws_celda")
			border = PaletteScript.color_of(&"ws_madera_borde")
	var box := StyleBoxFlat.new()
	box.bg_color = PaletteScript.opaque(fill)
	box.border_color = PaletteScript.opaque(border)
	box.anti_aliasing = false
	box.corner_detail = 0
	box.draw_center = true
	box.set_border_width_all(width)
	box.set_corner_radius_all(RADIUS)
	box.set_meta(&"raised", not (state in [&"pressed", &"selected", &"found"]))
	box.set_meta(&"non_color_cue", StringName("thicker_border") if state == &"hint" else StringName("relief"))
	return box

func build_theme(theme_id: String = "classic", scope: String = "") -> Theme:
	var theme := Theme.new()
	var font: Font = load("res://assets/fonts/AtkinsonHyperlegible-Regular.ttf") as Font
	if font != null:
		theme.default_font = font
	theme.default_font_size = 20
	var scope_key: StringName = StringName(scope) if scope != "" else &""
	var dark: bool = theme_id == "dark_contrast"
	var bg: Color = _c(&"text_dark") if dark else _c(&"fondo")
	var ink: Color = _c(&"text_light") if dark else _c(&"text_dark")
	theme.set_color(&"font_color", &"Label", ink)
	theme.set_color(&"default_color", &"RichTextLabel", ink)
	theme.set_stylebox(&"panel", &"PanelContainer", plate(scope_key) if scope_key == &"word_search" else make_box(&"placa", &"tinta", BORDER_WIDTH, RADIUS, true, scope_key))
	theme.set_color(&"font_color", &"Label", PaletteScript.text_color(bg))
	theme.set_color(&"default_color", &"RichTextLabel", PaletteScript.text_color(bg))
	theme.set_constant(&"outline_size", &"Label", 0)
	theme.set_font_size(&"font_size", &"Label", 20)
	for state_item: StringName in [&"normal", &"hover", &"pressed", &"focus", &"disabled"]:
		var style_state: StringName = &"normal" if state_item == &"normal" else state_item
		var box: StyleBoxFlat = button_state_style(style_state, scope_key)
		box.set_corner_radius_all(RADIUS)
		if scope_key != &"word_search" and state_item != &"focus":
			box.bg_color = PaletteScript.opaque(_button_fill(state_item, scope_key))
			box.border_color = PaletteScript.opaque(PaletteScript.border_color(box.bg_color))
		theme.set_stylebox(state_item, &"Button", box)
		theme.set_stylebox(state_item, &"BigButton", box)
		var text_token: Color = PaletteScript.text_color(box.bg_color) if state_item != &"focus" else PaletteScript.text_color(_c(&"placa_header"))
		theme.set_color(_button_color_name(state_item), &"Button", text_token)
		theme.set_color(_button_color_name(state_item), &"BigButton", text_token)
	return theme

static func _button_fill(state: StringName, scope: StringName) -> Color:
	if scope == &"word_search":
		match state:
			&"hover": return _c(&"ws_crema_suave")
			&"pressed": return _c(&"ws_madera_borde").darkened(0.2)
			&"disabled": return _c(&"ws_crema")
			_: return _c(&"ws_fondo")
	match state:
		&"hover": return _c(&"tinta")
		&"pressed": return _c(&"ws_acento").darkened(0.3)
		&"disabled": return _c(&"arena")
		_: return _c(&"placa_header")

static func _button_color_name(state: StringName) -> StringName:
	match state:
		&"hover": return &"font_hover_color"
		&"pressed": return &"font_pressed_color"
		&"focus": return &"font_focus_color"
		&"disabled": return &"font_disabled_color"
		_: return &"font_color"
