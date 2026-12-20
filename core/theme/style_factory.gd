extends RefCounted
## Pixel-art style factory: builds StyleBoxFlat and the single runtime Theme
## from Palette.gd tokens. No color literals allowed in this file.

const PaletteScript = preload("res://autoloads/Palette.gd")
const RADIUS: int = 0
const BORDER_WIDTH: int = 2
const PRESS_SHIFT: int = 2
const CORNER_DETAIL: int = 2
const MIN_TOUCH: int = 56

static func _c(token: StringName, scope: StringName = &"") -> Color:
	return PaletteScript.color_of(token, scope)

static func _font(path: String) -> Font:
	return load(path) as Font

static func _margins(box: StyleBoxFlat, left: float, top: float, right: float, bottom: float) -> StyleBoxFlat:
	box.content_margin_left = left
	box.content_margin_top = top
	box.content_margin_right = right
	box.content_margin_bottom = bottom
	return box

static func make_box(bg_token: StringName, border_token: StringName, border_width: int = BORDER_WIDTH, radius: int = RADIUS, shadow: bool = true, scope: StringName = &"", shadow_token: StringName = &"sombra") -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = PaletteScript.opaque(_c(bg_token, scope))
	box.border_color = PaletteScript.opaque(_c(border_token, scope))
	box.anti_aliasing = false
	box.corner_detail = CORNER_DETAIL
	box.set_border_width_all(border_width)
	box.set_corner_radius_all(radius)
	if shadow:
		box.shadow_size = 2
		box.shadow_color = PaletteScript.opaque(_c(shadow_token, scope))
		box.shadow_offset = Vector2(2, 2)
	return box

static func plate(scope: StringName = &"word_search") -> StyleBoxFlat:
	return _margins(make_box(&"crema_suave", &"madera_borde", 2, RADIUS, true, scope), 12.0, 4.0, 12.0, 4.0)

static func title_panel(scope: StringName = &"") -> StyleBoxFlat:
	var box: StyleBoxFlat = make_box(&"placa_header", &"borde", 2, RADIUS, false, scope)
	box.border_width_top = 1
	box.shadow_size = 2
	box.shadow_color = PaletteScript.opaque(_c(&"tinta", scope))
	box.shadow_offset = Vector2(2, 2)
	return _margins(box, 16.0, 10.0, 16.0, 10.0)

static func subtitle_panel(scope: StringName = &"") -> StyleBoxFlat:
	var box: StyleBoxFlat = make_box(&"cream_yellow", &"ws_crema_borde", 2, RADIUS, false, scope)
	box.corner_detail = 1
	return _margins(box, 18.0, 2.0, 18.0, 2.0)

static func board_frame() -> StyleBoxFlat:
	return _margins(make_box(&"ws_fondo", &"ws_madera_borde", 3, RADIUS, false), 10.0, 10.0, 10.0, 10.0)

static func word_panel() -> StyleBoxFlat:
	return _margins(make_box(&"ws_crema_suave", &"ws_madera_borde", 3, RADIUS, true), 16.0, 12.0, 16.0, 12.0)

static func modal_card() -> StyleBoxFlat:
	return _margins(make_box(&"placa", &"tinta", 2, RADIUS, true), 18.0, 16.0, 18.0, 16.0)

static func metal_plate(scope: StringName = &"") -> StyleBoxFlat:
	return _margins(make_box(&"placa", &"tinta", 2, RADIUS, true, scope), 12.0, 10.0, 12.0, 10.0)

static func warm_card() -> StyleBoxFlat:
	return _margins(make_box(&"ws_crema_suave", &"ws_madera_borde", 2, RADIUS, true), 14.0, 12.0, 14.0, 12.0)

static func warm_title_plate() -> StyleBoxFlat:
	return _margins(make_box(&"ws_crema", &"ws_madera_borde", 2, RADIUS, true), 12.0, 8.0, 12.0, 8.0)

static func warm_badge() -> StyleBoxFlat:
	return _margins(make_box(&"ws_crema", &"ws_crema_borde", 2, RADIUS, false), 10.0, 4.0, 10.0, 4.0)

static func wood_backdrop() -> StyleBoxFlat:
	return make_box(&"ws_fondo", &"ws_madera_borde", 0, RADIUS, false)

static func modal_backdrop() -> StyleBoxFlat:
	var box: StyleBoxFlat = make_box(&"text_dark", &"borde", 0, 0, false)
	box.bg_color = PaletteScript.with_alpha(_c(&"text_dark"), 0.72)
	return box

static func _state_box(fill_token: StringName, border_token: StringName, state: StringName, draw_center: bool = true, shadow_token: StringName = &"sombra") -> StyleBoxFlat:
	var border_width: int = 3 if state == &"focus" or state == &"hover" else (1 if state == &"disabled" else BORDER_WIDTH)
	var box: StyleBoxFlat = make_box(fill_token, border_token, border_width, RADIUS, state == &"normal" or state == &"hover", &"word_search", shadow_token)
	box.draw_center = draw_center and state != &"focus"
	var shift: int = PRESS_SHIFT if state == &"pressed" else 0
	box.content_margin_left = 14.0
	box.content_margin_right = 14.0
	box.content_margin_top = float(8 + shift)
	box.content_margin_bottom = float(8 - shift)
	if state == &"hover":
		box.shadow_size = 3
		box.shadow_offset = Vector2(3, 3)
	var cue: StringName = StringName("border_width") if state == &"focus" else StringName("relief_shift") if state == &"hover" else StringName("press_shift") if state == &"pressed" else StringName("flat") if state == &"disabled" else StringName("relief")
	box.set_meta(&"non_color_cue", cue)
	return box

static func _apply_button_role(theme: Theme, type_name: StringName, parent_name: StringName, tokens: Dictionary) -> void:
	theme.set_type_variation(type_name, parent_name)
	var shadow_token: StringName = tokens.get(&"shadow", &"sombra") as StringName
	var states: Array[StringName] = [&"normal", &"hover", &"pressed", &"focus", &"disabled"]
	for state: StringName in states:
		var fill_key: StringName = StringName("fill_" + str(state))
		if state == &"focus":
			fill_key = &"fill_normal"
		var text_key: StringName = StringName("text_" + str(state))
		var fill_token: StringName = tokens[fill_key] as StringName
		var border_token: StringName = tokens[&"border"] as StringName
		if state == &"focus" and tokens.has(&"focus_border"):
			border_token = tokens[&"focus_border"] as StringName
		if state == &"disabled" and tokens.has(&"disabled_border"):
			border_token = tokens[&"disabled_border"] as StringName
		var box: StyleBoxFlat = _state_box(fill_token, border_token, state, true, shadow_token)
		theme.set_stylebox(state, type_name, box)
		if state == &"pressed":
			theme.set_stylebox(&"hover_pressed", type_name, box)
		var text_color: Color = tokens[text_key] as Color
		theme.set_color(_button_color_name(state), type_name, text_color)
		theme.set_color(_button_icon_name(state), type_name, text_color)

static func _button_color_name(state: StringName) -> StringName:
	match state:
		&"hover": return &"font_hover_color"
		&"pressed": return &"font_pressed_color"
		&"focus": return &"font_focus_color"
		&"disabled": return &"font_disabled_color"
		_: return &"font_color"

static func _button_icon_name(state: StringName) -> StringName:
	match state:
		&"hover": return &"icon_hover_color"
		&"pressed": return &"icon_pressed_color"
		&"focus": return &"icon_focus_color"
		&"disabled": return &"icon_disabled_color"
		_: return &"icon_normal_color"

func build_theme(theme_id: String = "classic", scope: String = "") -> Theme:
	var theme: Theme = Theme.new()
	var ui_font: Font = _font("res://assets/fonts/AtkinsonHyperlegible-Regular.ttf")
	var bold_font: Font = _font("res://assets/fonts/AtkinsonHyperlegible-Bold.ttf")
	var display_font: Font = _font("res://assets/fonts/PressStart2P.ttf")
	var hud_font: Font = _font("res://assets/fonts/VCR_OSD_Mono.ttf")
	var cell_font: Font = _font("res://assets/fonts/PixelOperator.ttf")
	if ui_font != null:
		theme.default_font = ui_font
	theme.default_font_size = 20
	var dark: bool = theme_id == "dark_contrast"
	var bg_token: StringName = &"text_dark" if dark else &"fondo"
	var ink: Color = PaletteScript.text_color(_c(bg_token))
	theme.set_color(&"font_color", &"Label", ink)
	theme.set_font(&"font", &"Label", ui_font)
	theme.set_font_size(&"font_size", &"Label", 20)
	theme.set_color(&"default_color", &"RichTextLabel", ink)
	theme.set_stylebox(&"panel", &"PanelContainer", metal_plate())
	_setup_buttons(theme, hud_font)
	_setup_labels(theme, ui_font, bold_font, display_font, hud_font)
	_setup_panels(theme)
	_setup_cells(theme, cell_font)
	return theme

func _setup_buttons(theme: Theme, hud_font: Font) -> void:
	var dark_ink: Color = _c(&"text_dark")
	var light_ink: Color = _c(&"text_light")
	var ink: Color = _c(&"tinta")
	var secondary: Dictionary = {
		&"fill_normal": &"ws_fondo", &"fill_hover": &"ws_crema_suave", &"fill_pressed": &"ws_crema",
		&"fill_disabled": &"arena", &"border": &"ws_madera_borde",
		&"text_normal": dark_ink, &"text_hover": dark_ink, &"text_pressed": dark_ink,
		&"text_focus": dark_ink, &"text_disabled": dark_ink, &"focus_border": &"text_dark",
	}
	var primary: Dictionary = {
		&"fill_normal": &"ws_acento", &"fill_hover": &"ws_crema", &"fill_pressed": &"ws_crema_suave",
		&"fill_disabled": &"arena", &"border": &"ws_madera_borde",
		&"text_normal": dark_ink, &"text_hover": dark_ink, &"text_pressed": dark_ink,
		&"text_focus": dark_ink, &"text_disabled": dark_ink, &"focus_border": &"text_dark",
	}
	var danger: Dictionary = {
		&"fill_normal": &"ws_tachado", &"fill_hover": &"ws_encontrado_borde", &"fill_pressed": &"ws_tachado",
		&"fill_disabled": &"arena", &"border": &"ws_crema", &"disabled_border": &"tinta",
		&"text_normal": light_ink, &"text_hover": light_ink, &"text_pressed": light_ink,
		&"text_focus": light_ink, &"text_disabled": dark_ink, &"focus_border": &"text_light",
	}
	var card: Dictionary = {
		&"fill_normal": &"ws_crema_suave", &"fill_hover": &"ws_crema", &"fill_pressed": &"ws_crema_borde",
		&"fill_disabled": &"ws_crema_borde", &"border": &"ws_madera_borde",
		&"text_normal": dark_ink, &"text_hover": dark_ink, &"text_pressed": dark_ink,
		&"text_focus": dark_ink, &"text_disabled": dark_ink, &"focus_border": &"tinta",
	}
	var submenu_back: Dictionary = {
		&"fill_normal": &"ws_submenu_boton", &"fill_hover": &"ws_crema_suave", &"fill_pressed": &"ws_crema",
		&"fill_disabled": &"arena", &"border": &"ws_madera_borde", &"disabled_border": &"tinta",
		&"text_normal": dark_ink, &"text_hover": dark_ink, &"text_pressed": dark_ink,
		&"text_focus": dark_ink, &"text_disabled": dark_ink, &"focus_border": &"text_dark",
		&"shadow": &"ws_madera_sombra",
	}
	var submenu_card: Dictionary = {
		&"fill_normal": &"ws_submenu_inactivo", &"fill_hover": &"ws_fondo", &"fill_pressed": &"ws_submenu_inactivo_banda",
		&"fill_disabled": &"arena", &"border": &"ws_madera_sombra", &"disabled_border": &"tinta",
		&"text_normal": dark_ink, &"text_hover": dark_ink, &"text_pressed": dark_ink,
		&"text_focus": light_ink, &"text_disabled": dark_ink, &"focus_border": &"text_light",
		&"shadow": &"ws_madera_sombra",
	}
	var submenu_card_selected: Dictionary = {
		&"fill_normal": &"ws_submenu_activo", &"fill_hover": &"ws_submenu_activo_banda", &"fill_pressed": &"ws_submenu_activo_banda",
		&"fill_disabled": &"arena", &"border": &"ws_madera_sombra", &"disabled_border": &"tinta",
		&"text_normal": dark_ink, &"text_hover": dark_ink, &"text_pressed": dark_ink,
		&"text_focus": dark_ink, &"text_disabled": dark_ink, &"focus_border": &"text_dark",
		&"shadow": &"ws_madera_sombra",
	}
	theme.set_type_variation(&"PixelButton", &"Button")
	_apply_button_role(theme, &"PixelButton", &"Button", secondary)
	_apply_button_role(theme, &"PixelButtonPrimary", &"PixelButton", primary)
	_apply_button_role(theme, &"PixelButtonDanger", &"PixelButton", danger)
	_apply_button_role(theme, &"GameCard", &"PixelButton", card)
	_apply_button_role(theme, &"SubmenuBack", &"PixelButton", submenu_back)
	_apply_button_role(theme, &"DifficultyCard", &"PixelButton", submenu_card)
	_apply_button_role(theme, &"DifficultyCardSelected", &"PixelButton", submenu_card_selected)
	for type_name: StringName in [&"PixelButton", &"PixelButtonPrimary", &"PixelButtonDanger", &"GameCard", &"SubmenuBack", &"DifficultyCard", &"DifficultyCardSelected"]:
		theme.set_font(&"font", type_name, hud_font)
		theme.set_font_size(&"font_size", type_name, 16)
		theme.set_constant(&"outline_size", type_name, 0)

func _set_label(theme: Theme, type_name: StringName, font: Font, size: int, color: Color, outline: Color, outline_size: int) -> void:
	theme.set_type_variation(type_name, &"Label")
	if font != null:
		theme.set_font(&"font", type_name, font)
	theme.set_font_size(&"font_size", type_name, size)
	theme.set_color(&"font_color", type_name, color)
	theme.set_color(&"font_outline_color", type_name, outline)
	theme.set_constant(&"outline_size", type_name, outline_size)

func _setup_labels(theme: Theme, ui_font: Font, bold_font: Font, display_font: Font, hud_font: Font) -> void:
	var dark_ink: Color = _c(&"text_dark")
	var ink: Color = _c(&"tinta")
	var cream: Color = _c(&"ws_crema")
	var cyan: Color = _c(&"ws_cian_titulo")
	var shadow: Color = _c(&"ws_madera_sombra")
	_set_label(theme, &"ScreenTitle", display_font, 18, dark_ink, shadow, 0)
	_set_label(theme, &"MenuTitle", display_font, 15, dark_ink, shadow, 0)
	_set_label(theme, &"ScreenSubtitle", ui_font, 18, dark_ink, shadow, 0)
	_set_label(theme, &"ScreenHint", ui_font, 16, dark_ink, shadow, 0)
	_set_label(theme, &"CardTitle", bold_font, 18, dark_ink, shadow, 0)
	_set_label(theme, &"CardHint", hud_font, 14, ink, shadow, 0)
	_set_label(theme, &"HudTitle", display_font, 14, dark_ink, shadow, 0)
	_set_label(theme, &"HudSubtitle", hud_font, 14, dark_ink, shadow, 0)
	_set_label(theme, &"HudMetric", hud_font, 16, dark_ink, shadow, 0)
	_set_label(theme, &"ModalTitle", display_font, 16, dark_ink, shadow, 0)
	_set_label(theme, &"ModalMessage", ui_font, 18, dark_ink, shadow, 0)
	_set_label(theme, &"ModalMetric", hud_font, 20, dark_ink, shadow, 0)
	_set_label(theme, &"SettingLabel", bold_font, 18, dark_ink, shadow, 0)
	_set_label(theme, &"StatsValue", hud_font, 16, dark_ink, shadow, 0)
	_set_label(theme, &"BannerLabel", hud_font, 14, dark_ink, shadow, 0)
	_set_label(theme, &"SubmenuTitle", display_font, 20, _c(&"ws_submenu_titulo", &"word_search"), shadow, 0)
	theme.set_color(&"font_shadow_color", &"SubmenuTitle", shadow)
	theme.set_constant(&"shadow_offset_x", &"SubmenuTitle", 2)
	theme.set_constant(&"shadow_offset_y", &"SubmenuTitle", 2)
	_set_label(theme, &"SubmenuSubtitle", hud_font, 14, dark_ink, shadow, 0)
	_set_label(theme, &"DifficultyCardTitle", display_font, 14, dark_ink, shadow, 0)
	_set_label(theme, &"DifficultyBestTime", hud_font, 14, dark_ink, shadow, 0)
	_set_label(theme, &"DifficultyBestTimeIdle", hud_font, 14, _c(&"ws_submenu_banda_texto", &"word_search"), shadow, 0)
	_set_label(theme, &"SubmenuFooter", hud_font, 14, _c(&"ws_submenu_texto_claro", &"word_search"), shadow, 0)

func _setup_panels(theme: Theme) -> void:
	theme.set_stylebox(&"background", &"ProgressBar", _margins(make_box(&"ws_crema_suave", &"ws_madera_borde", 2, RADIUS, false), 0.0, 0.0, 0.0, 0.0))
	theme.set_stylebox(&"fill", &"ProgressBar", _margins(make_box(&"ws_acento", &"ws_encontrado_borde", 2, RADIUS, false), 0.0, 0.0, 0.0, 0.0))
	theme.set_type_variation(&"BootProgress", &"ProgressBar")
	theme.set_stylebox(&"background", &"BootProgress", make_box(&"ws_crema_suave", &"ws_madera_borde", 2, RADIUS, false))
	theme.set_stylebox(&"fill", &"BootProgress", make_box(&"ws_acento", &"ws_encontrado_borde", 2, RADIUS, false))
	theme.set_type_variation(&"TopHud", &"PanelContainer")
	theme.set_stylebox(&"panel", &"TopHud", title_panel(&"word_search"))
	theme.set_type_variation(&"ResultModal", &"PanelContainer")
	theme.set_stylebox(&"panel", &"ResultModal", modal_card())
	theme.set_type_variation(&"ResultBackdrop", &"Panel")
	theme.set_stylebox(&"panel", &"ResultBackdrop", modal_backdrop())
	theme.set_type_variation(&"WarmCard", &"PanelContainer")
	theme.set_stylebox(&"panel", &"WarmCard", warm_card())
	theme.set_type_variation(&"WarmTitlePlate", &"PanelContainer")
	theme.set_stylebox(&"panel", &"WarmTitlePlate", warm_title_plate())
	theme.set_type_variation(&"WarmBadge", &"PanelContainer")
	theme.set_stylebox(&"panel", &"WarmBadge", warm_badge())
	theme.set_type_variation(&"WoodBackdrop", &"Panel")
	theme.set_stylebox(&"panel", &"WoodBackdrop", wood_backdrop())
	theme.set_type_variation(&"TransitionCurtain", &"Panel")
	theme.set_stylebox(&"panel", &"TransitionCurtain", wood_backdrop())
	theme.set_type_variation(&"MetalPlate", &"PanelContainer")
	theme.set_stylebox(&"panel", &"MetalPlate", metal_plate())
	theme.set_type_variation(&"SubmenuBackdrop", &"Panel")
	theme.set_stylebox(&"panel", &"SubmenuBackdrop", make_box(&"ws_submenu_fondo", &"ws_madera_sombra", 0, RADIUS, false, &"word_search", &"ws_madera_sombra"))
	theme.set_type_variation(&"DifficultyBandSelected", &"PanelContainer")
	theme.set_stylebox(&"panel", &"DifficultyBandSelected", _margins(make_box(&"ws_submenu_activo_banda", &"ws_submenu_activo_banda", 0, RADIUS, false, &"word_search"), 8.0, 2.0, 8.0, 2.0))
	theme.set_type_variation(&"DifficultyBandIdle", &"PanelContainer")
	theme.set_stylebox(&"panel", &"DifficultyBandIdle", _margins(make_box(&"ws_submenu_inactivo_banda", &"ws_submenu_inactivo_banda", 0, RADIUS, false, &"word_search"), 8.0, 2.0, 8.0, 2.0))

func _setup_cells(theme: Theme, cell_font: Font) -> void:
	theme.set_type_variation(&"PixelCell", &"Button")
	if cell_font != null:
		theme.set_font(&"font", &"PixelCell", cell_font)
	theme.set_font_size(&"font_size", &"PixelCell", 18)
	for state: StringName in [&"normal", &"hover", &"pressed", &"focus", &"disabled"]:
		theme.set_stylebox(state, &"PixelCell", cell_state_style(state))
	theme.set_stylebox(&"hover_pressed", &"PixelCell", cell_state_style(&"pressed"))

static func cell_state_style(state: StringName) -> StyleBoxFlat:
	var fill_token: StringName = &"ws_celda"
	var border_token: StringName = &"ws_madera_borde"
	var width: int = BORDER_WIDTH
	match state:
		&"pressed":
			fill_token = &"ws_celda_aviso"
			border_token = &"ws_madera_borde"
		&"selected", &"found":
			fill_token = &"ws_acento"
			border_token = &"ws_encontrado_borde"
		&"hint":
			fill_token = &"pista_acento"
			border_token = &"pista_borde"
			width = 3
		&"hover":
			fill_token = &"ws_crema_suave"
			width = 3
		&"disabled":
			fill_token = &"ws_crema_borde"
			width = 1
	var box: StyleBoxFlat = make_box(fill_token, border_token, width, RADIUS, false, &"word_search")
	box.anti_aliasing = false
	box.corner_detail = 0
	box.set_meta(&"non_color_cue", StringName("thicker_border") if state == &"hint" or state == &"hover" else StringName("relief"))
	return box
